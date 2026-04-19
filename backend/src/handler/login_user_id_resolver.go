package handler

import "net/http"

type LoginUserIDResolver interface {
	Resolve(header http.Header) (string, error)
}
