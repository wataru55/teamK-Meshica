package route

import (
	"os"

	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/community/v1/communityv1connect"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1/hellov1connect"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler"
	authinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/auth"
	communityinfra "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/community"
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
		loginUserIDResolver = authinfra.NewStubLoginUserIDResolver("user-1")
	} else {
		loginUserIDResolver = jwtVerifier
	}
	userHandler := handler.NewUserHandler(getUserProfileUseCase, updateMyProfileUseCase, loginUserIDResolver)
	userPath, userConnectHandler := communityv1connect.NewUserServiceHandler(userHandler)
	e.Any(userPath+"*", echo.WrapHandler(userConnectHandler))

}
