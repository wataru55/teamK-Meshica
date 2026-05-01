package usecase

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"testing"
	"time"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
)

func TestRunMatchmakingWorkerUseCaseExecuteBatchProcessesBuddyCandidatesByOrganization(t *testing.T) {
	t.Parallel()

	repository := &runMatchmakingWorkerStubRepository{
		waitingCandidateBatches: []matchmakingrepository.OrganizationWaitingCandidates{
			{
				OrganizationID: "org-a",
				Candidates: matchmakingrepository.WaitingCandidates{
					UserIDs: []string{"a-1", "a-2", "a-3"},
				},
			},
			{
				OrganizationID: "org-b",
				Candidates: matchmakingrepository.WaitingCandidates{
					UserIDs: []string{"b-1", "b-2", "b-3"},
				},
			},
		},
		applyErrors: []error{
			errors.New("org-a apply failed"),
			nil,
		},
	}
	algorithm := &runMatchmakingWorkerStubAlgorithm{
		buddyResponses: []runMatchmakingWorkerBuddyResponse{
			{
				parties: []matchmakingrepository.MatchedParty{{UserIDs: []string{"a-1", "a-2", "a-3"}}},
			},
			{
				parties: []matchmakingrepository.MatchedParty{{UserIDs: []string{"b-1", "b-2", "b-3"}}},
			},
		},
	}
	useCase := NewRunMatchmakingWorkerUseCase(
		repository,
		algorithm,
		3,
		true,
		260421,
		time.Second,
		slog.New(slog.NewTextHandler(io.Discard, nil)),
	)

	err := useCase.executeBatch(context.Background())
	if err == nil {
		t.Fatal("expected error from failed organization batch")
	}
	if got, want := len(algorithm.buddyRequests), 2; got != want {
		t.Fatalf("expected %d algorithm requests, got %d", want, got)
	}
	assertStringSliceUseCase(t, algorithm.buddyRequests[0].userIDs, []string{"a-1", "a-2", "a-3"})
	assertStringSliceUseCase(t, algorithm.buddyRequests[1].userIDs, []string{"b-1", "b-2", "b-3"})
	if got, want := len(repository.appliedParties), 2; got != want {
		t.Fatalf("expected %d apply attempts, got %d", want, got)
	}
	assertStringSliceUseCase(t, repository.appliedParties[1][0].UserIDs, []string{"b-1", "b-2", "b-3"})
	if !repository.released {
		t.Fatal("expected advisory lock to be released")
	}
}

type runMatchmakingWorkerStubRepository struct {
	waitingCandidateBatches []matchmakingrepository.OrganizationWaitingCandidates
	applyErrors             []error
	appliedParties          [][]matchmakingrepository.MatchedParty
	released                bool
}

func (r *runMatchmakingWorkerStubRepository) TryAdvisoryLock(context.Context, int64) (bool, error) {
	return true, nil
}

func (r *runMatchmakingWorkerStubRepository) ReleaseAdvisoryLock(context.Context, int64) error {
	r.released = true
	return nil
}

func (r *runMatchmakingWorkerStubRepository) FindWaitingUserIDs(context.Context) ([]string, error) {
	return nil, nil
}

func (r *runMatchmakingWorkerStubRepository) FindWaitingCandidates(context.Context) ([]matchmakingrepository.OrganizationWaitingCandidates, error) {
	return r.waitingCandidateBatches, nil
}

func (r *runMatchmakingWorkerStubRepository) ApplyMatchResult(
	_ context.Context,
	parties []matchmakingrepository.MatchedParty,
	_ []string,
) error {
	r.appliedParties = append(r.appliedParties, parties)
	if len(r.applyErrors) == 0 {
		return nil
	}
	err := r.applyErrors[0]
	r.applyErrors = r.applyErrors[1:]
	return err
}

type runMatchmakingWorkerBuddyRequest struct {
	userIDs     []string
	buddyGroups []matchmakingrepository.BuddyGroup
}

type runMatchmakingWorkerBuddyResponse struct {
	parties           []matchmakingrepository.MatchedParty
	unmatchedUserIDs  []string
	unmatchedBuddyIDs []string
	err               error
}

type runMatchmakingWorkerStubAlgorithm struct {
	buddyRequests  []runMatchmakingWorkerBuddyRequest
	buddyResponses []runMatchmakingWorkerBuddyResponse
}

func (a *runMatchmakingWorkerStubAlgorithm) CreateMatches(
	context.Context,
	[]string,
) ([]matchmakingrepository.MatchedParty, []string, error) {
	return nil, nil, nil
}

func (a *runMatchmakingWorkerStubAlgorithm) CreateMatchesWithBuddyGroups(
	_ context.Context,
	userIDs []string,
	buddyGroups []matchmakingrepository.BuddyGroup,
) ([]matchmakingrepository.MatchedParty, []string, []string, error) {
	a.buddyRequests = append(a.buddyRequests, runMatchmakingWorkerBuddyRequest{
		userIDs:     append([]string(nil), userIDs...),
		buddyGroups: append([]matchmakingrepository.BuddyGroup(nil), buddyGroups...),
	})
	if len(a.buddyResponses) == 0 {
		return nil, nil, nil, nil
	}
	response := a.buddyResponses[0]
	a.buddyResponses = a.buddyResponses[1:]
	return response.parties, response.unmatchedUserIDs, response.unmatchedBuddyIDs, response.err
}

func assertStringSliceUseCase(t *testing.T, got []string, want []string) {
	t.Helper()

	if len(got) != len(want) {
		t.Fatalf("expected strings %#v, got %#v", want, got)
	}
	for i, value := range want {
		if got[i] != value {
			t.Fatalf("expected strings %#v, got %#v", want, got)
		}
	}
}
