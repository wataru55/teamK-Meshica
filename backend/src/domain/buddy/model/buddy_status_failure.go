package model

type BuddyStatusFailure struct {
	userID        UserID
	relatedUserID *UserID
}

func NewBuddyStatusFailure(userID UserID, relatedUserID *UserID) *BuddyStatusFailure {
	return &BuddyStatusFailure{
		userID:        userID,
		relatedUserID: relatedUserID,
	}
}

func (f *BuddyStatusFailure) UserID() UserID {
	return f.userID
}

func (f *BuddyStatusFailure) RelatedUserID() *UserID {
	return f.relatedUserID
}
