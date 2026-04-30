package usecase

import (
	"context"
	"crypto/rand"
	"fmt"
	"strings"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	"github.com/google/uuid"
)

const (
	defaultBuddyInviteCodeTTL = 10 * time.Minute
)

type GetMyBuddyInviteCodeOutput struct {
	Code      string
	ExpiresAt time.Time
}

type GetMyBuddyInviteCodeUseCase interface {
	Execute(ctx context.Context, ownerUserID buddymodel.UserID) (*GetMyBuddyInviteCodeOutput, error)
}

type CreateBuddyByInviteCodeInput struct {
	Code     string
	MyUserID buddymodel.UserID
	BuddyID  buddymodel.BuddyID
}

type CreateBuddyByInviteCodeUseCase interface {
	Execute(ctx context.Context, input CreateBuddyByInviteCodeInput) (*buddymodel.Buddy, error)
}

type buddyInviteCodeGenerator interface {
	Generate() (string, error)
}

type getMyBuddyInviteCodeUseCase struct {
	repository    buddyrepository.BuddyInviteRepository
	codeGenerator buddyInviteCodeGenerator
	now           func() time.Time
	ttl           time.Duration
}

func NewGetMyBuddyInviteCodeUseCase(
	repository buddyrepository.BuddyInviteRepository,
) GetMyBuddyInviteCodeUseCase {
	return &getMyBuddyInviteCodeUseCase{
		repository:    repository,
		codeGenerator: secureBuddyInviteCodeGenerator{},
		now:           time.Now,
		ttl:           defaultBuddyInviteCodeTTL,
	}
}

func (u *getMyBuddyInviteCodeUseCase) Execute(ctx context.Context, ownerUserID buddymodel.UserID) (*GetMyBuddyInviteCodeOutput, error) {
	reusableInvite, err := u.repository.FindReusableByOwnerUserID(ctx, ownerUserID)
	if err != nil {
		return nil, err
	}
	if reusableInvite != nil {
		return &GetMyBuddyInviteCodeOutput{
			Code:      reusableInvite.Code(),
			ExpiresAt: reusableInvite.ExpiresAt(),
		}, nil
	}

	code, err := u.codeGenerator.Generate()
	if err != nil {
		return nil, err
	}

	expiresAt := u.now().Add(u.ttl)
	invite := buddymodel.NewBuddyInvite(
		buddymodel.NewBuddyInviteID(uuid.NewString()),
		code,
		ownerUserID,
		expiresAt,
		nil,
	)

	if err := u.repository.Create(ctx, invite); err != nil {
		return nil, err
	}

	return &GetMyBuddyInviteCodeOutput{
		Code:      code,
		ExpiresAt: expiresAt,
	}, nil
}

type createBuddyByInviteCodeUseCase struct {
	inviteRepository   buddyrepository.BuddyInviteRepository
	createBuddyUseCase CreateBuddyUseCase
	now                func() time.Time
}

func NewCreateBuddyByInviteCodeUseCase(
	inviteRepository buddyrepository.BuddyInviteRepository,
	createBuddyUseCase CreateBuddyUseCase,
) CreateBuddyByInviteCodeUseCase {
	return &createBuddyByInviteCodeUseCase{
		inviteRepository:   inviteRepository,
		createBuddyUseCase: createBuddyUseCase,
		now:                time.Now,
	}
}

func (u *createBuddyByInviteCodeUseCase) Execute(ctx context.Context, input CreateBuddyByInviteCodeInput) (*buddymodel.Buddy, error) {
	code, err := normalizeBuddyInviteCode(input.Code)
	if err != nil {
		return nil, err
	}

	invite, err := u.inviteRepository.FindByCode(ctx, code)
	if err != nil {
		return nil, err
	}
	if invite == nil {
		return nil, ErrInvalidBuddyInviteCode
	}
	if invite.IsConsumed() {
		return nil, ErrConsumedBuddyInviteCode
	}
	if invite.IsExpired(u.now()) {
		return nil, ErrExpiredBuddyInviteCode
	}
	if invite.OwnerUserID() == input.MyUserID {
		return nil, ErrSelfBuddyInviteCode
	}

	buddy, err := u.createBuddyUseCase.Execute(ctx, CreateBuddyInput{
		BuddyID:     input.BuddyID,
		MyUserID:    input.MyUserID,
		BuddyUserID: invite.OwnerUserID(),
	})
	if err != nil {
		return nil, err
	}

	if err := u.inviteRepository.Consume(ctx, invite.ID()); err != nil {
		return nil, err
	}

	return buddy, nil
}

type secureBuddyInviteCodeGenerator struct{}

func (secureBuddyInviteCodeGenerator) Generate() (string, error) {
	var b [3]byte
	if _, err := rand.Read(b[:]); err != nil {
		return "", err
	}
	return fmt.Sprintf("%02X%02X%02X", b[0], b[1], b[2]), nil
}

func normalizeBuddyInviteCode(code string) (string, error) {
	normalized := strings.ToUpper(strings.TrimSpace(code))
	if normalized == "" {
		return "", ErrBuddyInviteCodeRequired
	}
	if len(normalized) != 6 {
		return "", ErrInvalidBuddyInviteCode
	}
	for _, r := range normalized {
		if (r < '0' || r > '9') && (r < 'A' || r > 'F') {
			return "", ErrInvalidBuddyInviteCode
		}
	}
	return normalized, nil
}
