package route

import (
	"os"
	"time"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1/authv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1/hellov1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1/interactionv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler"
	authinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth"
	buddyinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/buddy"
	communityinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/community"
	interactioninfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/interaction"
	matchmakinginfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/matchmaking"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/jmoiron/sqlx"
	"github.com/labstack/echo/v4"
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
	var userRepository communityrepository.UserRepository = communityinfra.NewPostgresUserRepository(db)
	getUserProfileUseCase := usecase.NewGetUserProfileUseCase(userProfileQueryRepository, userRepository)
	var organizationRepository communityrepository.OrganizationRepository = communityinfra.NewPostgresOrganizationRepository(db)
	updateMyProfileUseCase := usecase.NewUpdateMyProfileUseCase(userRepository, organizationRepository)
	var loginUserIDResolver handler.LoginUserIDResolver
	jwtVerifier, err := authinfra.NewJWTVerifier(
		os.Getenv("BEARER_TOKEN_HS256_SECRET"),
		os.Getenv("BEARER_TOKEN_ISSUER"),
		os.Getenv("BEARER_TOKEN_AUDIENCE"),
	)
	if err != nil {
		loginUserIDResolver = authinfra.NewStubLoginUserIDResolver("77777777-7777-7777-7777-777777777777")
	} else {
		loginUserIDResolver = jwtVerifier
	}
	userHandler := handler.NewUserHandler(getUserProfileUseCase, updateMyProfileUseCase, loginUserIDResolver, avatarURLBuilder)
	userPath, userConnectHandler := communityv1connect.NewUserServiceHandler(userHandler)
	e.Any(userPath+"*", echo.WrapHandler(userConnectHandler))

	// Tag Service
	var tagRepository communityrepository.TagRepository = communityinfra.NewPostgresTagRepository(db)
	listTagsUseCase := usecase.NewListTagsUseCase(tagRepository)
	tagHandler := handler.NewTagHandler(listTagsUseCase, loginUserIDResolver)
	tagPath, tagConnectHandler := communityv1connect.NewTagServiceHandler(tagHandler)
	e.Any(tagPath+"*", echo.WrapHandler(tagConnectHandler))

	// Matchmaking Service
	matchmakingRepository := matchmakinginfra.NewPostgresMatchmakingRepository(db)
	getMyMatchmakingStatusUseCase := usecase.NewGetMyMatchmakingStatusUseCase(matchmakingRepository)
	getWaitingUserCountUseCase := usecase.NewGetWaitingUserCountUseCase(matchmakingRepository)
	startMatchmakingUseCase := usecase.NewStartMatchmakingUseCase(matchmakingRepository)
	startMatchmakingV2UseCase := usecase.NewStartMatchmakingV2UseCase(matchmakingRepository)
	cancelMatchmakingUseCase := usecase.NewCancelMatchmakingUseCase(matchmakingRepository)
	buddyRepository := buddyinfra.NewPostgresBuddyRepository(db)
	createBuddyUseCase := usecase.NewCreateBuddyUseCase(buddyRepository, userRepository, matchmakingRepository)
	deleteMyBuddyUseCase := usecase.NewDeleteMyBuddyUseCase(buddyRepository, matchmakingRepository)
	getMyBuddyUseCase := usecase.NewGetMyBuddyUseCase(buddyRepository)
	matchmakingHandler := handler.NewMatchmakingHandler(
		getMyMatchmakingStatusUseCase,
		getWaitingUserCountUseCase,
		startMatchmakingUseCase,
		startMatchmakingV2UseCase,
		cancelMatchmakingUseCase,
		createBuddyUseCase,
		deleteMyBuddyUseCase,
		getMyBuddyUseCase,
		loginUserIDResolver,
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
		loginUserIDResolver,
		avatarURLBuilder,
	)
	interactionPath, interactionConnectHandler := interactionv1connect.NewInteractionServiceHandler(interactionHandler)
	e.Any(interactionPath+"*", echo.WrapHandler(interactionConnectHandler))

}
