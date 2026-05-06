package route

import (
	"context"
	"errors"
	"log/slog"
	"os"
	"strings"
	"time"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/admin/v1/adminv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/auth/v1/authv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1/hellov1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/interaction/v1/interactionv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
	buddyrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/buddy/repository"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	interactionmodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/model"
	interactionservice "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/interaction/service"
	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler"
	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
	admininfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/admin"
	authinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth"
	buddyinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/buddy"
	communityinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/community"
	interactioninfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/interaction"
	matchmakinginfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/matchmaking"
	mlinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/ml"
	storageinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/storage"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/jmoiron/sqlx"
	"github.com/labstack/echo/v4"
)

const (
	authProviderEnvKey                    = "AUTH_API_AUTH_PROVIDER"
	authProviderStub                      = "stub"
	authProviderCognito                   = "cognito"
	destinationRecommenderProviderEnvKey  = "DESTINATION_RECOMMENDER_PROVIDER"
	destinationRecommenderProviderGRPC    = "grpc"
	destinationRecommenderProviderStub    = "stub"
	destinationRecommenderProviderMock    = "mock"
	destinationRecommenderEndpointEnvKey  = "DESTINATION_RECOMMENDER_ENDPOINT"
	defaultDestinationRecommenderEndpoint = "destination-recommender:50052"
	topicGeneratorProviderEnvKey          = "TOPIC_GENERATOR_PROVIDER"
	topicGeneratorProviderGRPC            = "grpc"
	topicGeneratorProviderStub            = "stub"
	topicGeneratorProviderMock            = "mock"
	topicGeneratorEndpointEnvKey          = "TOPIC_GENERATOR_ENDPOINT"
	defaultTopicGeneratorEndpoint         = "topic-generator:50053"
	destinationRecommendationBotUserID    = "00000000-0000-0000-0000-0000000000b0"
	topicRecommendationBotUserID          = "00000000-0000-0000-0000-0000000000b1"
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
		authenticatedUserResolver = authinfra.NewStubAuthenticatedUserResolver()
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
	postgresMatchmakingRepository := matchmakinginfra.NewPostgresMatchmakingRepository(db)
	var matchmakingRepository matchmakingrepository.MatchmakingRepository = postgresMatchmakingRepository
	var matchmakingStatusSnapshotRepository matchmakingrepository.MyMatchmakingStatusSnapshotRepository = postgresMatchmakingRepository
	var startMatchmakingV2Repository usecase.StartMatchmakingV2Repository = postgresMatchmakingRepository
	var startMatchmakingV2WatchRepository matchmakingrepository.StartMatchmakingV2WatchQueryRepository = postgresMatchmakingRepository
	var cachedMatchmakingRepository *matchmakinginfra.CachedMatchmakingRepository
	matchmakingCache, err := matchmakinginfra.NewMatchmakingCacheFromEnv(context.Background())
	if err != nil {
		panic(err)
	}
	if matchmakingCache != nil {
		cachedMatchmakingRepository = matchmakinginfra.NewCachedMatchmakingRepository(postgresMatchmakingRepository, matchmakingCache)
		matchmakingRepository = cachedMatchmakingRepository
		matchmakingStatusSnapshotRepository = cachedMatchmakingRepository
		startMatchmakingV2Repository = cachedMatchmakingRepository
		startMatchmakingV2WatchRepository = cachedMatchmakingRepository
	}
	getMyMatchmakingStatusUseCase := usecase.NewGetMyMatchmakingStatusUseCase(matchmakingRepository)
	getMyMatchmakingStatusSnapshotUseCase := usecase.NewGetMyMatchmakingStatusSnapshotUseCase(matchmakingStatusSnapshotRepository)
	getWaitingUserCountUseCase := usecase.NewGetWaitingUserCountUseCase(matchmakingRepository)
	startMatchmakingUseCase := usecase.NewStartMatchmakingUseCase(matchmakingRepository)
	cancelMatchmakingUseCase := usecase.NewCancelMatchmakingUseCase(matchmakingRepository)
	var buddyRepository buddyrepository.BuddyRepository = buddyinfra.NewPostgresBuddyRepository(db)
	if cachedMatchmakingRepository != nil {
		buddyRepository = buddyinfra.NewCachedStatusBuddyRepository(buddyRepository, cachedMatchmakingRepository)
	}
	createBuddyUseCase := usecase.NewCreateBuddyUseCase(buddyRepository, userRepository, matchmakingRepository)
	buddyInviteRepository := buddyinfra.NewPostgresBuddyInviteRepository(db)
	buddyLocationRepository := buddyinfra.NewPostgresBuddyLocationRepository(db)
	startMatchmakingV2UseCase := usecase.NewStartMatchmakingV2UseCase(
		startMatchmakingV2Repository,
		startMatchmakingV2WatchRepository,
		buddyLocationRepository,
	)
	var buddyStatusFailureRepository buddyrepository.BuddyStatusFailureRepository = buddyinfra.NewPostgresBuddyStatusFailureRepository(db)
	if cachedMatchmakingRepository != nil {
		buddyStatusFailureRepository = buddyinfra.NewCachedStatusBuddyStatusFailureRepository(
			buddyStatusFailureRepository,
			cachedMatchmakingRepository,
		)
	}
	getMyBuddyInviteCodeUseCase := usecase.NewGetMyBuddyInviteCodeUseCase(buddyInviteRepository, buddyLocationRepository)
	createBuddyByInviteCodeUseCase := usecase.NewCreateBuddyByInviteCodeUseCase(
		buddyInviteRepository,
		buddyLocationRepository,
		buddyStatusFailureRepository,
		createBuddyUseCase,
	)
	deleteMyBuddyUseCase := usecase.NewDeleteMyBuddyUseCase(buddyRepository, matchmakingRepository)
	buddyStatusFailureUseCase := usecase.NewBuddyStatusFailureUseCase(buddyStatusFailureRepository)
	matchmakingHandler := handler.NewMatchmakingHandler(
		getMyMatchmakingStatusUseCase,
		getWaitingUserCountUseCase,
		startMatchmakingUseCase,
		startMatchmakingV2UseCase,
		cancelMatchmakingUseCase,
		getMyBuddyInviteCodeUseCase,
		createBuddyByInviteCodeUseCase,
		deleteMyBuddyUseCase,
		buddyStatusFailureUseCase,
		getMyMatchmakingStatusSnapshotUseCase,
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
	listPartyParticipantsUseCase, err := usecase.NewListPartyParticipantsUseCase(partyRepository)
	if err != nil {
		panic(err)
	}
	messageRepository := interactioninfra.NewPostgresMessageRepository(db)
	sendPartyMessageUseCase, err := usecase.NewSendPartyMessageUseCase(
		partyRepository,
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
		interactionmodel.NewBotID(destinationRecommendationBotUserID),
		interactionmodel.NewBotID(topicRecommendationBotUserID),
	)
	interactionPath, interactionConnectHandler := interactionv1connect.NewInteractionServiceHandler(interactionHandler)
	e.Any(interactionPath+"*", echo.WrapHandler(interactionConnectHandler))

	destinationRecommender, err := newDestinationRecommenderFromEnv()
	if err != nil {
		panic(err)
	}
	destinationRecommendationNotifier, err := usecase.NewDestinationRecommendationBotNotifier(
		interactioninfra.NewDestinationRecommendationBotMessageSender(
			messageRepository,
			interactioninfra.NewMessageIDGenerator(),
		),
		interactionmodel.NewBot(
			interactionmodel.NewBotID(destinationRecommendationBotUserID),
			mustBotUserName("目的地レコメンド Bot"),
		),
	)
	if err != nil {
		panic(err)
	}
	requestDestinationRecommendationUseCase, err := usecase.NewRequestDestinationRecommendationUseCase(
		partyRepository,
		interactionmodel.NewRecommendationRateLimitPolicy(60_000),
		interactioninfra.NewPostgresPartyDestinationRecommendationRepository(db),
		interactioninfra.NewDestinationRecommendationRequestIDGenerator(),
		destinationRecommender,
		destinationRecommendationNotifier,
	)
	if err != nil {
		panic(err)
	}
	destinationRecommendationHandler := handler.NewDestinationRecommendationHandler(
		requestDestinationRecommendationUseCase,
		authenticatedUserResolver,
	)
	destinationRecommendationPath, destinationRecommendationConnectHandler := interactionv1connect.NewDestinationRecommendationServiceHandler(destinationRecommendationHandler)
	e.Any(destinationRecommendationPath+"*", echo.WrapHandler(destinationRecommendationConnectHandler))

	topicGenerator, err := newTopicGeneratorFromEnv()
	if err != nil {
		panic(err)
	}
	topicRecommendationNotifier, err := interactioninfra.NewTopicRecommendationBotNotifier(
		messageRepository,
		interactioninfra.NewMessageIDGenerator(),
		interactionmodel.NewBot(
			interactionmodel.NewBotID(topicRecommendationBotUserID),
			mustBotUserName("トピックレコメンド Bot"),
		),
	)
	if err != nil {
		panic(err)
	}
	requestTopicRecommendationUseCase, err := usecase.NewRequestTopicRecommendationUseCase(
		partyRepository,
		interactionmodel.NewRecommendationRateLimitPolicy(60_000),
		interactioninfra.NewPostgresPartyTopicRecommendationRepository(db),
		interactioninfra.NewTopicRecommendationRequestIDGenerator(),
		topicGenerator,
		topicRecommendationNotifier,
	)
	if err != nil {
		panic(err)
	}
	topicRecommendationHandler := handler.NewTopicRecommendationHandler(
		requestTopicRecommendationUseCase,
		authenticatedUserResolver,
	)
	topicRecommendationPath, topicRecommendationConnectHandler := interactionv1connect.NewTopicRecommendationServiceHandler(topicRecommendationHandler)
	e.Any(topicRecommendationPath+"*", echo.WrapHandler(topicRecommendationConnectHandler))
}

func newDestinationRecommenderFromEnv() (usecase.DestinationRecommender, error) {
	provider := strings.TrimSpace(strings.ToLower(os.Getenv(destinationRecommenderProviderEnvKey)))
	switch provider {
	case "", destinationRecommenderProviderGRPC:
		endpoint := strings.TrimSpace(os.Getenv(destinationRecommenderEndpointEnvKey))
		if endpoint == "" {
			endpoint = defaultDestinationRecommenderEndpoint
		}
		slog.Info(
			"configuring destination recommender",
			"component", "route",
			"provider", destinationRecommenderProviderGRPC,
			"endpoint", endpoint,
		)
		return mlinfra.NewGRPCDestinationRecommender(endpoint)
	case destinationRecommenderProviderStub, destinationRecommenderProviderMock:
		slog.Info(
			"configuring destination recommender",
			"component", "route",
			"provider", provider,
		)
		return mlinfra.NewMockDestinationRecommender(), nil
	default:
		slog.Error(
			"invalid destination recommender provider",
			"component", "route",
			"provider", provider,
		)
		return nil, errors.New("DESTINATION_RECOMMENDER_PROVIDER must be one of: grpc, stub")
	}
}

func newTopicGeneratorFromEnv() (usecase.TopicGenerator, error) {
	provider := strings.TrimSpace(strings.ToLower(os.Getenv(topicGeneratorProviderEnvKey)))
	switch provider {
	case "", topicGeneratorProviderGRPC:
		endpoint := strings.TrimSpace(os.Getenv(topicGeneratorEndpointEnvKey))
		if endpoint == "" {
			endpoint = defaultTopicGeneratorEndpoint
		}
		slog.Info(
			"configuring topic generator",
			"component", "route",
			"provider", topicGeneratorProviderGRPC,
			"endpoint", endpoint,
		)
		return mlinfra.NewGRPCTopicGenerator(endpoint)
	case topicGeneratorProviderStub, topicGeneratorProviderMock:
		slog.Info(
			"configuring topic generator",
			"component", "route",
			"provider", provider,
		)
		return mlinfra.NewMockTopicGenerator(), nil
	default:
		slog.Error(
			"invalid topic generator provider",
			"component", "route",
			"provider", provider,
		)
		return nil, errors.New("TOPIC_GENERATOR_PROVIDER must be one of: grpc, stub")
	}
}

func mustBotUserName(value string) interactionmodel.UserName {
	name, err := interactionmodel.NewUserName(value)
	if err != nil {
		panic(err)
	}
	return name
}
