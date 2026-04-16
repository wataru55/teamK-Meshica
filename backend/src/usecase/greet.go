package usecase

type GreetUseCase interface {
	Execute(name string) string
}

type greetUseCase struct{}

func NewGreetUseCase() GreetUseCase {
	return &greetUseCase{}
}

func (u *greetUseCase) Execute(name string) string {
	if name == "" {
		name = "World"
	}
	return "Hello, " + name + "!"
}
