package route

import (
	"context"
	"os"
	"strings"
	"time"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/admin/v1/adminv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1/authv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1/hellov1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1/interactionv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	admininfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/admin"
	authinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth"
	buddyinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/buddy"
	communityinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/community"
	interactioninfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/interaction"
	matchmakinginfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/matchmaking"
	storageinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/storage"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/jmoiron/sqlx"
	"github.com/labstack/echo/v4"
)

const (
	authProviderEnvKey  = "AUTH_API_AUTH_PROVIDER"
	authProviderStub    = "stub"
	authProviderCognito = "cognito"
)

func RegisterRoutes(e *echo.Echo, db *sqlx.DB) {
	avatarURLBuilder := handler.NewAvatarURLBuilder(os.Getenv("AVATAR_URL_BASE"))

	// Auth Service
	loginMethodResolver, err := authinfra.LoadLoginMethodResolverFromEnv()
	if err != nil {
		panic(err)
	}
	startLoginUseCase := usecase.NewStartLoginUseCase(
		loginMethodResolver,
		authinfra.NewCognitoAuthorizationURLBuilder(authinfra.LoadCognitoAuthorizationConfigFromEnv()),
	)
	syncIdentityRepository := communityinfra.NewSyncIdentityRepository(db)
	syncIdentityUseCase := usecase.NewSyncIdentityUseCase(
		authinfra.NewCognitoSyncIdentityVerifierFromEnv(),
		syncIdentityRepository,
		syncIdentityRepository,
	)
	identityHandler := handler.NewIdentityHandler(startLoginUseCase, syncIdentityUseCase)
	identityPath, identityConnectHandler := authv1connect.NewIdentityServiceHandler(identityHandler)
	e.Any(identityPath+"*", echo.WrapHandler(identityConnectHandler))

	// Greet Service
	greetUseCase := usecase.NewGreetUseCase()
	greetHandler := handler.NewGreetHandler(greetUseCase)
	greetPath, greetConnectHandler := hellov1connect.NewHelloServiceHandler(greetHandler)
	e.Any(greetPath+"*", echo.WrapHandler(greetConnectHandler))

	// User Service
	userProfileQueryRepository := communityinfra.NewPostgresUserProfileQueryRepository(db)
	postgresUserRepository := communityinfra.NewPostgresUserRepository(db)
	userIDLookupRepository := communityinfra.NewPostgresUserIDLookupRepository(db)
	userIDResolver := communityinfra.NewUserIDResolver(userIDLookupRepository)
	var userRepository communityrepository.UserRepository = postgresUserRepository
	getUserProfileUseCase := usecase.NewGetUserProfileUseCase(userProfileQueryRepository, userRepository)
	var organizationRepository communityrepository.OrganizationRepository = communityinfra.NewPostgresOrganizationRepository(db)
	updateMyProfileUseCase := usecase.NewUpdateMyProfileUseCase(userRepository, organizationRepository)
	avatarObjectStorage, err := storageinfra.NewS3AvatarObjectStorageFromEnv(context.Background())
	if err != nil {
		panic(err)
	}
	createMyAvatarUploadUseCase := usecase.NewCreateMyAvatarUploadUseCase(avatarObjectStorage)
	finalizeMyAvatarUploadUseCase := usecase.NewFinalizeMyAvatarUploadUseCase(
		avatarObjectStorage,
		userRepository,
		organizationRepository,
	)
	var authenticatedUserResolver authhandler.AuthenticatedUserResolver
	switch strings.TrimSpace(strings.ToLower(os.Getenv(authProviderEnvKey))) {
	case authProviderStub:
		authenticatedUserResolver, err = authinfra.NewStubAuthenticatedUserResolver("77777777-7777-7777-7777-777777777777")
		if err != nil {
			panic(err)
		}
	case authProviderCognito:
		cognitoTokenVerifier, err := authinfra.NewCognitoTokenVerifierFromEnv()
		if err != nil {
			panic(err)
		}
		authenticatedUserResolver = authinfra.NewAuthenticatedUserResolver(
			cognitoTokenVerifier,
			authinfra.NewVerifiedTokenUserResolver(
				authinfra.NewCognitoSubjectIDExtractor(),
				userIDResolver,
			),
		)
	default:
		panic("AUTH_API_AUTH_PROVIDER must be one of: cognito, stub")
	}
	userHandler := handler.NewUserHandler(
		getUserProfileUseCase,
		updateMyProfileUseCase,
		createMyAvatarUploadUseCase,
		finalizeMyAvatarUploadUseCase,
		authenticatedUserResolver,
		avatarURLBuilder,
	)
	userPath, userConnectHandler := communityv1connect.NewUserServiceHandler(userHandler)
	e.Any(userPath+"*", echo.WrapHandler(userConnectHandler))

	// Admin Service
	adminUserRepository := admininfra.NewPostgresUserRepository(db)
	adminUserProfileQueryRepository := admininfra.NewPostgresUserProfileQueryRepository(db)
	listUsersUseCase := usecase.NewListUsersUseCase(adminUserRepository, adminUserProfileQueryRepository)
	searchUsersUseCase := usecase.NewSearchUsersUseCase(adminUserRepository, adminUserProfileQueryRepository)
	updateUserActivationUseCase := usecase.NewUpdateUserActivationUseCase(adminUserRepository)
	adminHandler := handler.NewAdminHandler(
		listUsersUseCase,
		searchUsersUseCase,
		updateUserActivationUseCase,
		authenticatedUserResolver,
	)
	adminPath, adminConnectHandler := adminv1connect.NewAdminServiceHandler(adminHandler)
	e.Any(adminPath+"*", echo.WrapHandler(adminConnectHandler))

	// Matchmaking Service
	matchmakingRepository := matchmakinginfra.NewPostgresMatchmakingRepository(db)
	getMyMatchmakingStatusUseCase := usecase.NewGetMyMatchmakingStatusUseCase(matchmakingRepository)
	getWaitingUserCountUseCase := usecase.NewGetWaitingUserCountUseCase(matchmakingRepository)
	startMatchmakingUseCase := usecase.NewStartMatchmakingUseCase(matchmakingRepository)
	startMatchmakingV2UseCase := usecase.NewStartMatchmakingV2UseCase(matchmakingRepository)
	cancelMatchmakingUseCase := usecase.NewCancelMatchmakingUseCase(matchmakingRepository)
	buddyRepository := buddyinfra.NewPostgresBuddyRepository(db)
	createBuddyUseCase := usecase.NewCreateBuddyUseCase(buddyRepository, userRepository, matchmakingRepository)
	buddyInviteRepository := buddyinfra.NewPostgresBuddyInviteRepository(db)
	getMyBuddyInviteCodeUseCase := usecase.NewGetMyBuddyInviteCodeUseCase(buddyInviteRepository)
	createBuddyByInviteCodeUseCase := usecase.NewCreateBuddyByInviteCodeUseCase(
		buddyInviteRepository,
		createBuddyUseCase,
	)
	deleteMyBuddyUseCase := usecase.NewDeleteMyBuddyUseCase(buddyRepository, matchmakingRepository)
	getMyBuddyUseCase := usecase.NewGetMyBuddyUseCase(buddyRepository)
	matchmakingHandler := handler.NewMatchmakingHandler(
		getMyMatchmakingStatusUseCase,
		getWaitingUserCountUseCase,
		startMatchmakingUseCase,
		startMatchmakingV2UseCase,
		cancelMatchmakingUseCase,
		getMyBuddyInviteCodeUseCase,
		createBuddyByInviteCodeUseCase,
		deleteMyBuddyUseCase,
		getMyBuddyUseCase,
		authenticatedUserResolver,
	)
	matchmakingPath, matchmakingConnectHandler := matchmakingv1connect.NewMatchmakingServiceHandler(matchmakingHandler)
	e.Any(matchmakingPath+"*", echo.WrapHandler(matchmakingConnectHandler))

	// Interaction Service
	partyRepository := interactioninfra.NewPostgresPartyRepository(db)
	listPartiesQueryRepository := interactioninfra.NewPostgresListPartiesQueryRepository(db)
	listPartiesUseCase := usecase.NewListPartiesUseCase(listPartiesQueryRepository)
	listPartyMessagesQueryRepository := interactioninfra.NewPostgresListPartyMessagesQueryRepository(db)
	listPartyMessagesService, err := interactionservice.NewListPartyMessagesService(
		partyRepository,
		listPartyMessagesQueryRepository,
	)
	if err != nil {
		panic(err)
	}
	listPartyMessagesUseCase, err := usecase.NewListPartyMessagesUseCase(listPartyMessagesService)
	if err != nil {
		panic(err)
	}
	listPartyParticipantsQueryRepository := interactioninfra.NewPostgresListPartyParticipantsQueryRepository(db)
	listPartyParticipantsService, err := interactionservice.NewListPartyParticipantsService(
		partyRepository,
		listPartyParticipantsQueryRepository,
	)
	if err != nil {
		panic(err)
	}
	listPartyParticipantsUseCase, err := usecase.NewListPartyParticipantsUseCase(listPartyParticipantsService)
	if err != nil {
		panic(err)
	}
	messageRepository := interactioninfra.NewPostgresMessageRepository(db)
	sendMessageService, err := interactionservice.NewSendMessageService(partyRepository)
	if err != nil {
		panic(err)
	}
	sendPartyMessageUseCase, err := usecase.NewSendPartyMessageUseCase(
		sendMessageService,
		messageRepository,
		interactioninfra.NewMessageIDGenerator(),
	)
	if err != nil {
		panic(err)
	}
	subscribeMyMessageEventsUseCase, err := usecase.NewSubscribeMyMessageEventsUseCase(
		listPartiesUseCase,
		2*time.Second,
	)
	if err != nil {
		panic(err)
	}
	interactionHandler := handler.NewInteractionHandler(
		listPartiesUseCase,
		listPartyMessagesUseCase,
		listPartyParticipantsUseCase,
		sendPartyMessageUseCase,
		subscribeMyMessageEventsUseCase,
		authenticatedUserResolver,
		avatarURLBuilder,
	)
	interactionPath, interactionConnectHandler := interactionv1connect.NewInteractionServiceHandler(interactionHandler)
	e.Any(interactionPath+"*", echo.WrapHandler(interactionConnectHandler))

}
