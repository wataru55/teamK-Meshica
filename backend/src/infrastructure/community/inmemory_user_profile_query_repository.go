package community

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
)

type InMemoryUserProfileQueryRepository struct {
	profiles map[string]*communitymodel.UserProfile
}

func NewInMemoryUserProfileQueryRepository() *InMemoryUserProfileQueryRepository {
	return &InMemoryUserProfileQueryRepository{
		profiles: map[string]*communitymodel.UserProfile{
			"user-1": newUserProfile(
				"user-1",
				"org-1",
				"Meshica Taro",
				"taro@example.com",
				"/avatars/user-1.png",
				"新卒エンジニアです。よろしくお願いします。",
				"新卒研修",
			),
			"user-2": newUserProfile(
				"user-2",
				"org-2",
				"Meshica Hanako",
				"hanako@example.com",
				"/avatars/user-2.png",
				"部署横断でつながりたいです。",
				"メディア事業部",
			),
		},
	}
}

func (r *InMemoryUserProfileQueryRepository) FindByUserID(_ context.Context, userID communitymodel.UserID) (*communitymodel.UserProfile, error) {
	profile, ok := r.profiles[userID.Value()]
	if !ok {
		return nil, communitymodel.ErrUserProfileNotFound
	}

	return profile, nil
}

func newUserProfile(
	userID string,
	organizationID string,
	name string,
	email string,
	avatarPath string,
	bio string,
	organizationName string,
) *communitymodel.UserProfile {
	userName, err := communitymodel.NewUserName(name)
	if err != nil {
		panic(err)
	}

	userEmail, err := communitymodel.NewEmail(email)
	if err != nil {
		panic(err)
	}

	orgName, err := communitymodel.NewOrganizationName(organizationName)
	if err != nil {
		panic(err)
	}

	var userAvatarPath *communitymodel.AvatarPath
	if avatarPath != "" {
		value, err := communitymodel.NewAvatarPath(avatarPath)
		if err != nil {
			panic(err)
		}
		userAvatarPath = &value
	}

	var userBio *communitymodel.UserBio
	if bio != "" {
		value, err := communitymodel.NewUserBio(bio)
		if err != nil {
			panic(err)
		}
		userBio = &value
	}

	domainUserID, err := communitymodel.NewUserID(userID)
	if err != nil {
		panic(err)
	}

	return &communitymodel.UserProfile{
		User: communitymodel.NewUser(
			domainUserID,
			communitymodel.NewOrganizationID(organizationID),
			userName,
			userEmail,
			userAvatarPath,
			communitymodel.NewActiveStatus(true),
			userBio,
		),
		Organization: communitymodel.NewOrganization(
			communitymodel.NewOrganizationID(organizationID),
			orgName,
		),
	}
}
