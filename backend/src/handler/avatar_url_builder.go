package handler

import "strings"

const defaultAvatarURLBase = "https://example.jp"

type AvatarURLBuilder interface {
	Build(path string) string
}

type avatarURLBuilder struct {
	baseURL string
}

func NewAvatarURLBuilder(baseURL string) AvatarURLBuilder {
	trimmedBaseURL := strings.TrimRight(strings.TrimSpace(baseURL), "/")
	if trimmedBaseURL == "" {
		trimmedBaseURL = defaultAvatarURLBase
	}

	return &avatarURLBuilder{baseURL: trimmedBaseURL}
}

func (b *avatarURLBuilder) Build(path string) string {
	trimmedPath := strings.TrimSpace(path)
	if strings.HasPrefix(trimmedPath, "/") {
		return b.baseURL + trimmedPath
	}
	return b.baseURL + "/" + trimmedPath
}
