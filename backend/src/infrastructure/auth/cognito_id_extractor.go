package auth

import (
	"errors"
	"strings"

	authhandler "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/handler/auth"
)

type CognitoSubjectIDExtractor struct{}

func NewCognitoSubjectIDExtractor() *CognitoSubjectIDExtractor {
	return &CognitoSubjectIDExtractor{}
}

func (e *CognitoSubjectIDExtractor) ExtractID(token authhandler.VerifiedToken) (string, error) {
	verifiedToken, ok := token.(cognitoVerifiedToken)
	if !ok {
		return "", errors.New("verified token type mismatch")
	}
	if verifiedToken.claims == nil {
		return "", errors.New("verified token claims are required")
	}

	return strings.TrimSpace(verifiedToken.claims.Subject), nil
}
