package model

type WaitingUserCandidate struct {
	UserID  string
	BuddyID *string
}

type OrganizationWaitingUserCandidate struct {
	OrganizationID string
	UserID         string
	BuddyID        *string
}

type BuddyGroup struct {
	BuddyID string
	UserIDs []string
}

type WaitingCandidates struct {
	UserIDs     []string
	BuddyGroups []BuddyGroup
}

type OrganizationWaitingCandidates struct {
	OrganizationID string
	Candidates     WaitingCandidates
}

func (c WaitingCandidates) ParticipantCount() int {
	count := len(c.UserIDs)
	for _, group := range c.BuddyGroups {
		count += len(group.UserIDs)
	}
	return count
}

func (c OrganizationWaitingCandidates) ParticipantCount() int {
	return c.Candidates.ParticipantCount()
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

func NewOrganizationWaitingSingleUserCandidate(organizationID string, userID string) OrganizationWaitingUserCandidate {
	return OrganizationWaitingUserCandidate{
		OrganizationID: organizationID,
		UserID:         userID,
	}
}

func NewOrganizationWaitingBuddyUserCandidate(
	organizationID string,
	userID string,
	buddyID string,
) OrganizationWaitingUserCandidate {
	return OrganizationWaitingUserCandidate{
		OrganizationID: organizationID,
		UserID:         userID,
		BuddyID:        &buddyID,
	}
}

func NewOrganizationWaitingCandidates(rows []OrganizationWaitingUserCandidate) []OrganizationWaitingCandidates {
	batchesByOrganizationID := make(map[string]*WaitingCandidates)
	organizationOrder := []string{}

	buddyUsersByID := make(map[string][]string)
	buddyOrganizationsByID := make(map[string]map[string]struct{})
	buddyOrder := []string{}

	ensureBatch := func(organizationID string) *WaitingCandidates {
		if batch, ok := batchesByOrganizationID[organizationID]; ok {
			return batch
		}

		batchesByOrganizationID[organizationID] = &WaitingCandidates{}
		organizationOrder = append(organizationOrder, organizationID)
		return batchesByOrganizationID[organizationID]
	}

	for _, row := range rows {
		if row.BuddyID == nil {
			batch := ensureBatch(row.OrganizationID)
			batch.UserIDs = append(batch.UserIDs, row.UserID)
			continue
		}

		buddyID := *row.BuddyID
		if _, ok := buddyUsersByID[buddyID]; !ok {
			buddyOrder = append(buddyOrder, buddyID)
			buddyOrganizationsByID[buddyID] = make(map[string]struct{})
		}
		buddyUsersByID[buddyID] = append(buddyUsersByID[buddyID], row.UserID)
		buddyOrganizationsByID[buddyID][row.OrganizationID] = struct{}{}
	}

	for _, buddyID := range buddyOrder {
		organizations := buddyOrganizationsByID[buddyID]
		if len(organizations) != 1 {
			continue
		}

		var organizationID string
		for id := range organizations {
			organizationID = id
		}

		batch := ensureBatch(organizationID)
		batch.BuddyGroups = append(batch.BuddyGroups, BuddyGroup{
			BuddyID: buddyID,
			UserIDs: append([]string(nil), buddyUsersByID[buddyID]...),
		})
	}

	batches := make([]OrganizationWaitingCandidates, 0, len(organizationOrder))
	for _, organizationID := range organizationOrder {
		batches = append(batches, OrganizationWaitingCandidates{
			OrganizationID: organizationID,
			Candidates:     *batchesByOrganizationID[organizationID],
		})
	}

	return batches
}
