package usecase

import (
	"context"

	communitymodel "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/model"
	communityrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/community/repository"
)

type ListTagsInput struct {
	Category *communitymodel.TagCategory
}

type ListTagsOutput struct {
	Tags []*communitymodel.Tag
}

type ListTagsUseCase interface {
	Execute(ctx context.Context, input ListTagsInput) (*ListTagsOutput, error)
}

type listTagsUseCase struct {
	tagRepository communityrepository.TagRepository
}

func NewListTagsUseCase(tagRepository communityrepository.TagRepository) ListTagsUseCase {
	return &listTagsUseCase{
		tagRepository: tagRepository,
	}
}

func (u *listTagsUseCase) Execute(ctx context.Context, input ListTagsInput) (*ListTagsOutput, error) {
	tags, err := u.tagRepository.FindActive(ctx, input.Category)
	if err != nil {
		return nil, err
	}

	if tags == nil {
		tags = []*communitymodel.Tag{}
	}

	return &ListTagsOutput{Tags: tags}, nil
}
