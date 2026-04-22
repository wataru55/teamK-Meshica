package route

import (
	"os"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1/hellov1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler"
	authinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth"
	communityinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/community"
	matchmakinginfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/matchmaking"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
	"github.com/jmoiron/sqlx"
	"github.com/labstack/echo/v4"
)

func RegisterRoutes(e *echo.Echo, db *sqlx.DB) {

	// Greet Service
	greetUseCase := usecase.NewGreetUseCase()
	greetHandler := handler.NewGreetHandler(greetUseCase)
	greetPath, greetConnectHandler := hellov1connect.NewHelloServiceHandler(greetHandler)
	e.Any(greetPath+"*", echo.WrapHandler(greetConnectHandler))

	// User Service
	userProfileQueryRepository := communityinfra.NewPostgresUserProfileQueryRepository(db)
	getUserProfileUseCase := usecase.NewGetUserProfileUseCase(userProfileQueryRepository)
	var userRepository communityrepository.UserRepository
	var organizationRepository communityrepository.OrganizationRepository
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
	userHandler := handler.NewUserHandler(getUserProfileUseCase, updateMyProfileUseCase, loginUserIDResolver)
	userPath, userConnectHandler := communityv1connect.NewUserServiceHandler(userHandler)
	e.Any(userPath+"*", echo.WrapHandler(userConnectHandler))

	// Matchmaking Service
	matchmakingRepository := matchmakinginfra.NewPostgresMatchmakingRepository(db)
	getMyMatchmakingStatusUseCase := usecase.NewGetMyMatchmakingStatusUseCase(matchmakingRepository)
	getWaitingUserCountUseCase := usecase.NewGetWaitingUserCountUseCase(matchmakingRepository)
	startMatchmakingUseCase := usecase.NewStartMatchmakingUseCase(matchmakingRepository)
	cancelMatchmakingUseCase := usecase.NewCancelMatchmakingUseCase(matchmakingRepository)
	matchmakingHandler := handler.NewMatchmakingHandler(
		getMyMatchmakingStatusUseCase,
		getWaitingUserCountUseCase,
		startMatchmakingUseCase,
		cancelMatchmakingUseCase,
		loginUserIDResolver,
	)
	matchmakingPath, matchmakingConnectHandler := matchmakingv1connect.NewMatchmakingServiceHandler(matchmakingHandler)
	e.Any(matchmakingPath+"*", echo.WrapHandler(matchmakingConnectHandler))

}
