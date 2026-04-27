package authhandler

import (
	"context"
	"net/http"
)

// VerifiedToken is an opaque verified auth artifact.
// Concrete implementations can narrow this later without changing handler APIs.
type VerifiedToken = any

type TokenVerifier interface {
	Verify(ctx context.Context, header http.Header) (VerifiedToken, error)
}
