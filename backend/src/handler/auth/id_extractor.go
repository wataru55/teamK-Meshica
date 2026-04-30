package authhandler

type IDExtractor interface {
	ExtractID(token VerifiedToken) (string, error)
}
