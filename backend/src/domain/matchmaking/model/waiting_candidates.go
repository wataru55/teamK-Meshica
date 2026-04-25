package model

type WaitingUserCandidate struct {
	UserID  string
	BuddyID *string
}

type BuddyGroup struct {
	BuddyID string
	UserIDs []string
}

type WaitingCandidates struct {
	UserIDs     []string
	BuddyGroups []BuddyGroup
}

func (c WaitingCandidates) ParticipantCount() int {
	count := len(c.UserIDs)
	for _, group := range c.BuddyGroups {
		count += len(group.UserIDs)
	}
	return count
}

func NewWaitingSingleUserCandidate(userID string) WaitingUserCandidate {
	return WaitingUserCandidate{UserID: userID}
}

func NewWaitingBuddyUserCandidate(userID string, buddyID string) WaitingUserCandidate {
	return WaitingUserCandidate{
		UserID:  userID,
		BuddyID: &buddyID,
	}
}

func NewWaitingCandidates(rows []WaitingUserCandidate) WaitingCandidates {
	candidates := WaitingCandidates{}
	buddyUsersByID := make(map[string][]string)
	buddyOrder := []string{}
	for _, row := range rows {
		if row.BuddyID == nil {
			candidates.UserIDs = append(candidates.UserIDs, row.UserID)
			continue
		}

		buddyID := *row.BuddyID
		if _, ok := buddyUsersByID[buddyID]; !ok {
			buddyOrder = append(buddyOrder, buddyID)
		}
		buddyUsersByID[buddyID] = append(buddyUsersByID[buddyID], row.UserID)
	}

	for _, buddyID := range buddyOrder {
		candidates.BuddyGroups = append(candidates.BuddyGroups, BuddyGroup{
			BuddyID: buddyID,
			UserIDs: append([]string(nil), buddyUsersByID[buddyID]...),
		})
	}

	return candidates
}
