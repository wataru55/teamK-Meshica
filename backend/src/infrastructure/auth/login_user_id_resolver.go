package auth

import "net/http"

type StubLoginUserIDResolver struct {
	loginUserID string
}

func NewStubLoginUserIDResolver(loginUserID string) *StubLoginUserIDResolver {
	return &StubLoginUserIDResolver{
		loginUserID: loginUserID,
	}
}

func (r *StubLoginUserIDResolver) Resolve(_ http.Header) (string, error) {
	return r.loginUserID, nil
}
