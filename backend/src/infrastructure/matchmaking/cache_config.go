package matchmaking

import (
	"context"
	"crypto/tls"
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/redis/go-redis/v9"
)

const (
	matchmakingCacheProviderEnvKey  = "MATCHMAKING_CACHE_PROVIDER"
	matchmakingCacheAddrEnvKey      = "MATCHMAKING_CACHE_ADDR"
	matchmakingCacheTLSEnvKey       = "MATCHMAKING_CACHE_TLS"
	matchmakingCacheKeyPrefixEnvKey = "MATCHMAKING_CACHE_KEY_PREFIX"
	matchmakingCacheTTLStatusEnvKey = "MATCHMAKING_CACHE_TTL_STATUS"
	matchmakingCacheTTLPartyEnvKey  = "MATCHMAKING_CACHE_TTL_PARTY"

	matchmakingCacheProviderNone  = "none"
	matchmakingCacheProviderRedis = "redis"

	defaultMatchmakingCacheKeyPrefix  = "meshica"
	defaultMatchmakingStatusTTL       = 45 * time.Second
	defaultMatchmakingPartyTTL        = 15 * time.Minute
	defaultMatchmakingWaitingWatchTTL = 1500 * time.Millisecond
)

type MatchmakingCacheConfig struct {
	Provider        string
	Addr            string
	TLS             bool
	KeyPrefix       string
	StatusTTL       time.Duration
	PartyTTL        time.Duration
	WaitingWatchTTL time.Duration
}

func LoadMatchmakingCacheConfigFromEnv() (MatchmakingCacheConfig, error) {
	provider := strings.TrimSpace(strings.ToLower(os.Getenv(matchmakingCacheProviderEnvKey)))
	if provider == "" {
		provider = matchmakingCacheProviderNone
	}

	cfg := MatchmakingCacheConfig{
		Provider:        provider,
		Addr:            strings.TrimSpace(os.Getenv(matchmakingCacheAddrEnvKey)),
		KeyPrefix:       strings.TrimSpace(os.Getenv(matchmakingCacheKeyPrefixEnvKey)),
		StatusTTL:       defaultMatchmakingStatusTTL,
		PartyTTL:        defaultMatchmakingPartyTTL,
		WaitingWatchTTL: defaultMatchmakingWaitingWatchTTL,
	}
	if cfg.KeyPrefix == "" {
		cfg.KeyPrefix = defaultMatchmakingCacheKeyPrefix
	}

	tlsEnabled, err := parseOptionalBoolEnv(matchmakingCacheTLSEnvKey)
	if err != nil {
		return MatchmakingCacheConfig{}, err
	}
	cfg.TLS = tlsEnabled

	if raw := strings.TrimSpace(os.Getenv(matchmakingCacheTTLStatusEnvKey)); raw != "" {
		ttl, err := time.ParseDuration(raw)
		if err != nil {
			return MatchmakingCacheConfig{}, fmt.Errorf("parse %s: %w", matchmakingCacheTTLStatusEnvKey, err)
		}
		cfg.StatusTTL = ttl
	}
	if raw := strings.TrimSpace(os.Getenv(matchmakingCacheTTLPartyEnvKey)); raw != "" {
		ttl, err := time.ParseDuration(raw)
		if err != nil {
			return MatchmakingCacheConfig{}, fmt.Errorf("parse %s: %w", matchmakingCacheTTLPartyEnvKey, err)
		}
		cfg.PartyTTL = ttl
	}

	switch cfg.Provider {
	case matchmakingCacheProviderNone:
		return cfg, nil
	case matchmakingCacheProviderRedis:
		if cfg.Addr == "" {
			return MatchmakingCacheConfig{}, fmt.Errorf("%s is required when %s=redis", matchmakingCacheAddrEnvKey, matchmakingCacheProviderEnvKey)
		}
		return cfg, nil
	default:
		return MatchmakingCacheConfig{}, fmt.Errorf("%s must be one of: none, redis", matchmakingCacheProviderEnvKey)
	}
}

func NewMatchmakingCacheFromEnv(_ context.Context) (*MatchmakingCache, error) {
	cfg, err := LoadMatchmakingCacheConfigFromEnv()
	if err != nil {
		return nil, err
	}
	if cfg.Provider == matchmakingCacheProviderNone {
		return nil, nil
	}

	options := &redis.Options{Addr: cfg.Addr}
	if cfg.TLS {
		options.TLSConfig = &tls.Config{MinVersion: tls.VersionTLS12}
	}

	client := redis.NewClient(options)
	return NewMatchmakingCache(client, cfg), nil
}

func parseOptionalBoolEnv(key string) (bool, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return false, nil
	}
	value, err := strconv.ParseBool(raw)
	if err != nil {
		return false, fmt.Errorf("parse %s: %w", key, err)
	}
	return value, nil
}
