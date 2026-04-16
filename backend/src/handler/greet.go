package handler

import (
	"context"

	"connectrpc.com/connect"
	hellov1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/hello/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/src/usecase"
)

type GreetHandler struct {
	greetUseCase usecase.GreetUseCase
}

func NewGreetHandler(greetUseCase usecase.GreetUseCase) *GreetHandler {
	return &GreetHandler{
		greetUseCase: greetUseCase,
	}
}

func (s *GreetHandler) SayHello(
	ctx context.Context,
	req *connect.Request[hellov1.SayHelloRequest],
) (*connect.Response[hellov1.SayHelloResponse], error) {
	greeting := s.greetUseCase.Execute(req.Msg.Name)

	res := connect.NewResponse(&hellov1.SayHelloResponse{
		Message: greeting,
	})

	return res, nil
}
