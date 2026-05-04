package main

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"log"
	"math"
	"net/http"
	"os"
	"sort"
	"strings"
	"sync"
	"time"

	"connectrpc.com/connect"
	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
)

type config struct {
	baseURL       string
	usersFile     string
	scenario      string
	runID         string
	users         int
	statusStreams int
	startUsers    int
	rampUp        time.Duration
	duration      time.Duration
	latitude      float64
	longitude     float64
}

type userToken struct {
	UserID        string `json:"user_id"`
	Authorization string `json:"authorization"`
}

type startResult struct {
	UserID          string        `json:"user_id"`
	StartedAt       time.Time     `json:"started_at"`
	FirstResponseAt *time.Time    `json:"first_response_at,omitempty"`
	ClosedAt        time.Time     `json:"closed_at"`
	PartyID         string        `json:"party_id,omitempty"`
	MessageCount    int           `json:"message_count"`
	Duration        time.Duration `json:"-"`
	FirstResponse   time.Duration `json:"-"`
	Error           string        `json:"error,omitempty"`
	ConnectCode     string        `json:"connect_code,omitempty"`
}

type statusStreamResult struct {
	UserID       string        `json:"user_id"`
	OpenedAt     time.Time     `json:"opened_at"`
	ClosedAt     time.Time     `json:"closed_at"`
	MessageCount int           `json:"message_count"`
	Duration     time.Duration `json:"-"`
	Error        string        `json:"error,omitempty"`
	ConnectCode  string        `json:"connect_code,omitempty"`
}

type summary struct {
	RunID           string                 `json:"run_id"`
	Scenario        string                 `json:"scenario"`
	BaseURL         string                 `json:"base_url"`
	Users           int                    `json:"users"`
	StatusStreams   int                    `json:"status_streams"`
	StartUsers      int                    `json:"start_users"`
	RampUpSeconds   float64                `json:"ramp_up_seconds"`
	DurationSeconds float64                `json:"duration_seconds"`
	StartedAt       time.Time              `json:"started_at"`
	FinishedAt      time.Time              `json:"finished_at"`
	StartV2         startSummary           `json:"start_v2"`
	StatusStream    statusStreamSummary    `json:"status_stream"`
	Errors          map[string]int         `json:"errors,omitempty"`
	Config          map[string]interface{} `json:"config"`
}

type startSummary struct {
	Count           int        `json:"count"`
	Success         int        `json:"success"`
	Errors          int        `json:"errors"`
	PartyIDCount    int        `json:"party_id_count"`
	MessageCount    int        `json:"message_count"`
	FirstResponseMS percentile `json:"first_response_ms"`
	TotalMS         percentile `json:"total_ms"`
}

type statusStreamSummary struct {
	Opened       int        `json:"opened"`
	Success      int        `json:"success"`
	Errors       int        `json:"errors"`
	MessageCount int        `json:"message_count"`
	TotalMS      percentile `json:"total_ms"`
}

type percentile struct {
	P50 float64 `json:"p50"`
	P90 float64 `json:"p90"`
	P95 float64 `json:"p95"`
	P99 float64 `json:"p99"`
}

func main() {
	cfg := parseFlags()
	users, err := loadUsers(cfg.usersFile)
	if err != nil {
		log.Fatalf("load users: %v", err)
	}
	if err := validateConfig(cfg, len(users)); err != nil {
		log.Fatal(err)
	}
	if cfg.users == 0 {
		cfg.users = len(users)
	}

	users = users[:cfg.users]
	httpClient := newHTTPClient(cfg)
	client := matchmakingv1connect.NewMatchmakingServiceClient(httpClient, cfg.baseURL)

	startedAt := time.Now()
	ctx, cancel := context.WithTimeout(context.Background(), cfg.duration)
	defer cancel()

	var wg sync.WaitGroup
	startResults := make(chan startResult, cfg.startUsers)
	statusResults := make(chan statusStreamResult, cfg.statusStreams)

	for _, user := range users[:cfg.statusStreams] {
		wg.Add(1)
		go func(user userToken) {
			defer wg.Done()
			statusResults <- runStatusStream(ctx, client, cfg, user)
		}(user)
	}

	for i, user := range users[:cfg.startUsers] {
		wg.Add(1)
		delay := rampDelay(i, cfg.startUsers, cfg.rampUp)
		go func(user userToken, delay time.Duration) {
			defer wg.Done()
			timer := time.NewTimer(delay)
			defer timer.Stop()
			select {
			case <-ctx.Done():
				startResults <- startResult{
					UserID:      user.UserID,
					StartedAt:   time.Now(),
					ClosedAt:    time.Now(),
					Error:       ctx.Err().Error(),
					ConnectCode: connect.CodeCanceled.String(),
				}
			case <-timer.C:
				startResults <- runStartV2(ctx, client, cfg, user)
			}
		}(user, delay)
	}

	wg.Wait()
	close(startResults)
	close(statusResults)

	s := buildSummary(cfg, startedAt, time.Now(), startResults, statusResults)
	if err := json.NewEncoder(os.Stdout).Encode(s); err != nil {
		log.Fatalf("encode summary: %v", err)
	}
}

func parseFlags() config {
	var cfg config
	flag.StringVar(&cfg.baseURL, "base-url", "http://localhost:8080", "Connect API base URL")
	flag.StringVar(&cfg.usersFile, "users-file", "", "JSON file containing load test users")
	flag.StringVar(&cfg.scenario, "scenario", "smoke", "scenario name: smoke | baseline | high-peak")
	flag.StringVar(&cfg.runID, "run-id", "", "run id added to request headers and summary")
	flag.IntVar(&cfg.users, "users", 0, "number of users to load from users-file; 0 uses all users")
	flag.IntVar(&cfg.statusStreams, "status-streams", 0, "number of SubscribeMyMatchmakingStatus streams to keep open")
	flag.IntVar(&cfg.startUsers, "start-users", 0, "number of users that call StartMatchmakingV2")
	flag.DurationVar(&cfg.rampUp, "ramp-up", 30*time.Second, "time window to spread StartMatchmakingV2 calls")
	flag.DurationVar(&cfg.duration, "duration", 2*time.Minute, "overall run duration")
	flag.Float64Var(&cfg.latitude, "latitude", 35.681236, "latitude for StartMatchmakingV2")
	flag.Float64Var(&cfg.longitude, "longitude", 139.767125, "longitude for StartMatchmakingV2")
	flag.Parse()

	if cfg.runID == "" {
		cfg.runID = fmt.Sprintf("loadtest-%s-%s", time.Now().UTC().Format("20060102-150405"), cfg.scenario)
	}
	return cfg
}

func loadUsers(path string) ([]userToken, error) {
	if path == "" {
		return nil, errors.New("--users-file is required")
	}
	body, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	var users []userToken
	if err := json.Unmarshal(body, &users); err != nil {
		return nil, err
	}
	for i := range users {
		users[i].UserID = strings.TrimSpace(users[i].UserID)
		users[i].Authorization = normalizeAuthorization(users[i])
		if users[i].UserID == "" {
			return nil, fmt.Errorf("users[%d].user_id is empty", i)
		}
		if users[i].Authorization == "" {
			return nil, fmt.Errorf("users[%d].authorization is empty", i)
		}
	}
	return users, nil
}

func validateConfig(cfg config, loadedUsers int) error {
	if cfg.duration <= 0 {
		return errors.New("--duration must be greater than zero")
	}
	if cfg.rampUp < 0 {
		return errors.New("--ramp-up must be zero or greater")
	}
	if cfg.users < 0 || cfg.statusStreams < 0 || cfg.startUsers < 0 {
		return errors.New("--users, --status-streams, and --start-users must be zero or greater")
	}
	users := cfg.users
	if users == 0 {
		users = loadedUsers
	}
	if users == 0 {
		return errors.New("users-file has no users")
	}
	if users > loadedUsers {
		return fmt.Errorf("--users=%d exceeds users-file size %d", users, loadedUsers)
	}
	if cfg.statusStreams > users {
		return fmt.Errorf("--status-streams=%d exceeds --users=%d", cfg.statusStreams, users)
	}
	if cfg.startUsers > users {
		return fmt.Errorf("--start-users=%d exceeds --users=%d", cfg.startUsers, users)
	}
	return nil
}

func newHTTPClient(cfg config) *http.Client {
	maxConns := max(100, (cfg.statusStreams+cfg.startUsers)*2)
	return &http.Client{
		Transport: &http.Transport{
			MaxIdleConns:        maxConns,
			MaxIdleConnsPerHost: maxConns,
			MaxConnsPerHost:     maxConns,
			IdleConnTimeout:     90 * time.Second,
		},
	}
}

func normalizeAuthorization(user userToken) string {
	value := strings.TrimSpace(user.Authorization)
	if value == "" {
		value = user.UserID
	}
	if strings.HasPrefix(strings.ToLower(value), "bearer ") {
		return value
	}
	return "Bearer " + value
}

func rampDelay(index int, total int, rampUp time.Duration) time.Duration {
	if total <= 1 || rampUp <= 0 {
		return 0
	}
	return time.Duration(index) * rampUp / time.Duration(total-1)
}

func runStartV2(
	ctx context.Context,
	client matchmakingv1connect.MatchmakingServiceClient,
	cfg config,
	user userToken,
) startResult {
	startedAt := time.Now()
	req := connect.NewRequest(&matchmakingv1.StartMatchmakingV2Request{
		Latitude:  cfg.latitude,
		Longitude: cfg.longitude,
	})
	setHeaders(req, cfg, user)

	stream, err := client.StartMatchmakingV2(ctx, req)
	if err != nil {
		closedAt := time.Now()
		return startResult{
			UserID:      user.UserID,
			StartedAt:   startedAt,
			ClosedAt:    closedAt,
			Duration:    closedAt.Sub(startedAt),
			Error:       err.Error(),
			ConnectCode: connectCode(err),
		}
	}

	var firstResponseAt *time.Time
	var firstResponseDuration time.Duration
	var partyID string
	messageCount := 0
	for stream.Receive() {
		now := time.Now()
		if firstResponseAt == nil {
			firstResponseAt = &now
			firstResponseDuration = now.Sub(startedAt)
		}
		messageCount++
		if stream.Msg().GetPartyId() != "" {
			partyID = stream.Msg().GetPartyId()
		}
	}

	closedAt := time.Now()
	result := startResult{
		UserID:          user.UserID,
		StartedAt:       startedAt,
		FirstResponseAt: firstResponseAt,
		ClosedAt:        closedAt,
		PartyID:         partyID,
		MessageCount:    messageCount,
		Duration:        closedAt.Sub(startedAt),
		FirstResponse:   firstResponseDuration,
	}
	if err := stream.Err(); err != nil {
		result.Error = err.Error()
		result.ConnectCode = connectCode(err)
	}
	return result
}

func runStatusStream(
	ctx context.Context,
	client matchmakingv1connect.MatchmakingServiceClient,
	cfg config,
	user userToken,
) statusStreamResult {
	openedAt := time.Now()
	req := connect.NewRequest(&matchmakingv1.SubscribeMyMatchmakingStatusRequest{})
	setHeaders(req, cfg, user)

	stream, err := client.SubscribeMyMatchmakingStatus(ctx, req)
	if err != nil {
		closedAt := time.Now()
		return statusStreamResult{
			UserID:      user.UserID,
			OpenedAt:    openedAt,
			ClosedAt:    closedAt,
			Duration:    closedAt.Sub(openedAt),
			Error:       err.Error(),
			ConnectCode: connectCode(err),
		}
	}

	messageCount := 0
	for stream.Receive() {
		messageCount++
	}

	closedAt := time.Now()
	result := statusStreamResult{
		UserID:       user.UserID,
		OpenedAt:     openedAt,
		ClosedAt:     closedAt,
		MessageCount: messageCount,
		Duration:     closedAt.Sub(openedAt),
	}
	if err := stream.Err(); err != nil && !isExpectedContextClose(ctx, err) {
		result.Error = err.Error()
		result.ConnectCode = connectCode(err)
	}
	return result
}

func setHeaders[T any](req *connect.Request[T], cfg config, user userToken) {
	req.Header().Set("Authorization", user.Authorization)
	req.Header().Set("X-Loadtest-Run-Id", cfg.runID)
	req.Header().Set("X-Loadtest-Scenario", cfg.scenario)
	req.Header().Set("X-Loadtest-User-Id", user.UserID)
}

func connectCode(err error) string {
	var connectErr *connect.Error
	if errors.As(err, &connectErr) {
		return connectErr.Code().String()
	}
	if errors.Is(err, context.Canceled) {
		return connect.CodeCanceled.String()
	}
	if errors.Is(err, context.DeadlineExceeded) {
		return connect.CodeDeadlineExceeded.String()
	}
	return ""
}

func isExpectedContextClose(ctx context.Context, err error) bool {
	if err == nil || ctx.Err() == nil {
		return false
	}
	if errors.Is(err, context.Canceled) || errors.Is(err, context.DeadlineExceeded) {
		return true
	}
	var connectErr *connect.Error
	if errors.As(err, &connectErr) {
		return connectErr.Code() == connect.CodeCanceled || connectErr.Code() == connect.CodeDeadlineExceeded
	}
	return false
}

func buildSummary(
	cfg config,
	startedAt time.Time,
	finishedAt time.Time,
	startResults <-chan startResult,
	statusResults <-chan statusStreamResult,
) summary {
	errorsByKey := map[string]int{}
	var starts []startResult
	for result := range startResults {
		starts = append(starts, result)
		if result.Error != "" {
			errorsByKey["start_v2:"+errorKey(result.ConnectCode, result.Error)]++
		}
	}

	var streams []statusStreamResult
	for result := range statusResults {
		streams = append(streams, result)
		if result.Error != "" {
			errorsByKey["status_stream:"+errorKey(result.ConnectCode, result.Error)]++
		}
	}

	s := summary{
		RunID:           cfg.runID,
		Scenario:        cfg.scenario,
		BaseURL:         cfg.baseURL,
		Users:           cfg.users,
		StatusStreams:   cfg.statusStreams,
		StartUsers:      cfg.startUsers,
		RampUpSeconds:   cfg.rampUp.Seconds(),
		DurationSeconds: cfg.duration.Seconds(),
		StartedAt:       startedAt,
		FinishedAt:      finishedAt,
		StartV2:         summarizeStarts(starts),
		StatusStream:    summarizeStatusStreams(streams),
		Config: map[string]interface{}{
			"latitude":  cfg.latitude,
			"longitude": cfg.longitude,
		},
	}
	if len(errorsByKey) > 0 {
		s.Errors = errorsByKey
	}
	return s
}

func summarizeStarts(results []startResult) startSummary {
	s := startSummary{Count: len(results)}
	var firstResponseMS []float64
	var totalMS []float64
	for _, result := range results {
		if result.Error != "" {
			s.Errors++
			continue
		}
		s.Success++
		s.MessageCount += result.MessageCount
		totalMS = append(totalMS, durationMS(result.Duration))
		if result.PartyID != "" {
			s.PartyIDCount++
		}
		if result.FirstResponseAt != nil {
			firstResponseMS = append(firstResponseMS, durationMS(result.FirstResponse))
		}
	}
	s.FirstResponseMS = calculatePercentiles(firstResponseMS)
	s.TotalMS = calculatePercentiles(totalMS)
	return s
}

func summarizeStatusStreams(results []statusStreamResult) statusStreamSummary {
	s := statusStreamSummary{Opened: len(results)}
	var totalMS []float64
	for _, result := range results {
		if result.Error != "" {
			s.Errors++
			continue
		}
		s.Success++
		s.MessageCount += result.MessageCount
		totalMS = append(totalMS, durationMS(result.Duration))
	}
	s.TotalMS = calculatePercentiles(totalMS)
	return s
}

func durationMS(duration time.Duration) float64 {
	return float64(duration.Microseconds()) / 1000
}

func calculatePercentiles(values []float64) percentile {
	if len(values) == 0 {
		return percentile{}
	}
	sort.Float64s(values)
	return percentile{
		P50: percentileAt(values, 0.50),
		P90: percentileAt(values, 0.90),
		P95: percentileAt(values, 0.95),
		P99: percentileAt(values, 0.99),
	}
}

func percentileAt(values []float64, p float64) float64 {
	if len(values) == 0 {
		return 0
	}
	if len(values) == 1 {
		return values[0]
	}
	rank := p * float64(len(values)-1)
	lower := int(math.Floor(rank))
	upper := int(math.Ceil(rank))
	if lower == upper {
		return values[lower]
	}
	weight := rank - float64(lower)
	return values[lower]*(1-weight) + values[upper]*weight
}

func errorKey(code string, message string) string {
	if code != "" {
		return code
	}
	if message == "" {
		return "unknown"
	}
	if len(message) > 80 {
		return message[:80]
	}
	return message
}
