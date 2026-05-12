package usecase

import (
	"context"
	"crypto/rand"
	"fmt"
	"math"
	"strings"
	"time"

	buddymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/model"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	"github.com/google/uuid"
	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"
)

const (
	defaultBuddyInviteCodeTTL = 10 * time.Minute
	buddyDistanceLimitMeters  = 2000
)

var buddyInviteTracer = otel.Tracer("backend/src/usecase/buddy_invite")

type GetMyBuddyInviteCodeInput struct {
	OwnerUserID buddymodel.UserID
	Latitude    float64
	Longitude   float64
}

type GetMyBuddyInviteCodeOutput struct {
	Code      string
	ExpiresAt time.Time
}

type GetMyBuddyInviteCodeUseCase interface {
	Execute(ctx context.Context, input GetMyBuddyInviteCodeInput) (*GetMyBuddyInviteCodeOutput, error)
}

type CreateBuddyByInviteCodeInput struct {
	Code      string
	MyUserID  buddymodel.UserID
	BuddyID   buddymodel.BuddyID
	Latitude  float64
	Longitude float64
}

type CreateBuddyByInviteCodeUseCase interface {
	Execute(ctx context.Context, input CreateBuddyByInviteCodeInput) (*buddymodel.Buddy, error)
}

type buddyInviteCodeGenerator interface {
	Generate() (string, error)
}

type getMyBuddyInviteCodeUseCase struct {
	repository    buddyrepository.BuddyInviteRepository
	locationRepo  buddyrepository.BuddyLocationRepository
	codeGenerator buddyInviteCodeGenerator
	now           func() time.Time
	ttl           time.Duration
}

func NewGetMyBuddyInviteCodeUseCase(
	repository buddyrepository.BuddyInviteRepository,
	locationRepo buddyrepository.BuddyLocationRepository,
) GetMyBuddyInviteCodeUseCase {
	return &getMyBuddyInviteCodeUseCase{
		repository:    repository,
		locationRepo:  locationRepo,
		codeGenerator: secureBuddyInviteCodeGenerator{},
		now:           time.Now,
		ttl:           defaultBuddyInviteCodeTTL,
	}
}

func (u *getMyBuddyInviteCodeUseCase) Execute(ctx context.Context, input GetMyBuddyInviteCodeInput) (*GetMyBuddyInviteCodeOutput, error) {
	ctx, span := buddyInviteTracer.Start(ctx, "GetMyBuddyInviteCodeUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.login_user_id", input.OwnerUserID.Value()),
		attribute.Bool("meshica.has_location", input.Latitude != 0 || input.Longitude != 0),
	)

	if err := validateLocation(input.Latitude, input.Longitude); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	if err := u.locationRepo.UpdateUserLocation(ctx, input.OwnerUserID, input.Latitude, input.Longitude); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Bool("meshica.location_updated", true))

	reusableInvite, err := u.repository.FindReusableByOwnerUserID(ctx, input.OwnerUserID)
	if err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	if reusableInvite != nil {
		span.SetAttributes(attribute.Bool("meshica.reused_invite", true))
		return &GetMyBuddyInviteCodeOutput{
			Code:      reusableInvite.Code(),
			ExpiresAt: reusableInvite.ExpiresAt(),
		}, nil
	}

	code, err := u.codeGenerator.Generate()
	if err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}

	expiresAt := u.now().Add(u.ttl)
	invite := buddymodel.NewBuddyInvite(
		buddymodel.NewBuddyInviteID(uuid.NewString()),
		code,
		input.OwnerUserID,
		expiresAt,
		nil,
	)

	if err := u.repository.Create(ctx, invite); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Bool("meshica.reused_invite", false))

	return &GetMyBuddyInviteCodeOutput{
		Code:      code,
		ExpiresAt: expiresAt,
	}, nil
}

type createBuddyByInviteCodeUseCase struct {
	inviteRepository   buddyrepository.BuddyInviteRepository
	locationRepository buddyrepository.BuddyLocationRepository
	failureRepository  buddyrepository.BuddyStatusFailureRepository
	createBuddyUseCase CreateBuddyUseCase
	now                func() time.Time
}

func NewCreateBuddyByInviteCodeUseCase(
	inviteRepository buddyrepository.BuddyInviteRepository,
	locationRepository buddyrepository.BuddyLocationRepository,
	failureRepository buddyrepository.BuddyStatusFailureRepository,
	createBuddyUseCase CreateBuddyUseCase,
) CreateBuddyByInviteCodeUseCase {
	return &createBuddyByInviteCodeUseCase{
		inviteRepository:   inviteRepository,
		locationRepository: locationRepository,
		failureRepository:  failureRepository,
		createBuddyUseCase: createBuddyUseCase,
		now:                time.Now,
	}
}

func (u *createBuddyByInviteCodeUseCase) Execute(ctx context.Context, input CreateBuddyByInviteCodeInput) (*buddymodel.Buddy, error) {
	ctx, span := buddyInviteTracer.Start(ctx, "CreateBuddyByInviteCodeUseCase.Execute")
	defer span.End()
	span.SetAttributes(
		attribute.String("meshica.login_user_id", input.MyUserID.Value()),
		attribute.String("meshica.buddy_id", input.BuddyID.Value()),
		attribute.Bool("meshica.has_invite_code", strings.TrimSpace(input.Code) != ""),
		attribute.Bool("meshica.has_location", input.Latitude != 0 || input.Longitude != 0),
	)

	if err := validateLocation(input.Latitude, input.Longitude); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	if err := u.locationRepository.UpdateUserLocation(ctx, input.MyUserID, input.Latitude, input.Longitude); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	span.SetAttributes(attribute.Bool("meshica.location_updated", true))

	code, err := normalizeBuddyInviteCode(input.Code)
	if err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}

	invite, err := u.inviteRepository.FindByCode(ctx, code)
	if err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	if invite == nil {
		recordBuddyInviteUseCaseError(span, ErrInvalidBuddyInviteCode)
		return nil, ErrInvalidBuddyInviteCode
	}
	span.SetAttributes(attribute.String("meshica.buddy_owner_user_id", invite.OwnerUserID().Value()))
	if invite.IsConsumed() {
		recordBuddyInviteUseCaseError(span, ErrConsumedBuddyInviteCode)
		return nil, ErrConsumedBuddyInviteCode
	}
	if invite.IsExpired(u.now()) {
		recordBuddyInviteUseCaseError(span, ErrExpiredBuddyInviteCode)
		return nil, ErrExpiredBuddyInviteCode
	}
	if invite.OwnerUserID() == input.MyUserID {
		recordBuddyInviteUseCaseError(span, ErrSelfBuddyInviteCode)
		return nil, ErrSelfBuddyInviteCode
	}

	withinDistance, err := u.locationRepository.IsBuddyDistanceSatisfied(ctx, invite.OwnerUserID(), input.MyUserID, buddyDistanceLimitMeters)
	if err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}
	if withinDistance == nil {
		recordBuddyInviteUseCaseError(span, ErrBuddyLocationRequired)
		return nil, ErrBuddyLocationRequired
	}
	span.SetAttributes(attribute.Bool("meshica.buddy_distance_satisfied", *withinDistance))
	if !*withinDistance {
		relatedUserID := input.MyUserID
		failure := buddymodel.NewBuddyStatusFailure(
			invite.OwnerUserID(),
			&relatedUserID,
		)
		if err := u.failureRepository.Upsert(ctx, failure); err != nil {
			recordBuddyInviteUseCaseError(span, err)
			return nil, err
		}
		recordBuddyInviteUseCaseError(span, ErrBuddyLocationTooFar)
		return nil, ErrBuddyLocationTooFar
	}
	if err := u.failureRepository.ClearByUserID(ctx, invite.OwnerUserID()); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}

	buddy, err := u.createBuddyUseCase.Execute(ctx, CreateBuddyInput{
		BuddyID:     input.BuddyID,
		MyUserID:    input.MyUserID,
		BuddyUserID: invite.OwnerUserID(),
	})
	if err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}

	if err := u.inviteRepository.Consume(ctx, invite.ID()); err != nil {
		recordBuddyInviteUseCaseError(span, err)
		return nil, err
	}

	return buddy, nil
}

func recordBuddyInviteUseCaseError(span trace.Span, err error) {
	span.RecordError(err)
	span.SetStatus(codes.Error, err.Error())
}

func validateLocation(latitude float64, longitude float64) error {
	if math.IsNaN(latitude) || math.IsInf(latitude, 0) || latitude < -90 || latitude > 90 {
		return ErrInvalidUserLocation
	}
	if math.IsNaN(longitude) || math.IsInf(longitude, 0) || longitude < -180 || longitude > 180 {
		return ErrInvalidUserLocation
	}
	return nil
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
