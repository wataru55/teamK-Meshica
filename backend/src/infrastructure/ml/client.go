package ml

import (
	"context"
	"strings"

	matchmakingrepository "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/domain/matchmaking/repository"
	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/src/infrastructure/internal/gen/matchmaking/v1"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
)

type Client struct {
	conn   *grpc.ClientConn
	client matchmakingv1.MatchmakingServiceClient
}

func NewGRPCMatchmakingAlgorithmRepository(endpoint string) (*Client, error) {
	conn, err := grpc.NewClient(normalizeEndpoint(endpoint), grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		return nil, err
	}

	return &Client{
		conn:   conn,
		client: matchmakingv1.NewMatchmakingServiceClient(conn),
	}, nil
}

func (c *Client) Close() error {
	return c.conn.Close()
}

func (c *Client) CreateMatches(ctx context.Context, userIDs []string) ([]matchmakingrepository.MatchedParty, []string, error) {
	resp, err := c.client.CreateMatches(ctx, &matchmakingv1.CreateMatchesRequest{UserIds: userIDs})
	if err != nil {
		return nil, nil, err
	}

	parties := make([]matchmakingrepository.MatchedParty, 0, len(resp.GetParties()))
	for _, party := range resp.GetParties() {
		parties = append(parties, matchmakingrepository.MatchedParty{
			UserIDs: append([]string(nil), party.GetUserIds()...),
		})
	}

	return parties, append([]string(nil), resp.GetUnmatchedUserIds()...), nil
}

func normalizeEndpoint(endpoint string) string {
	if strings.Contains(endpoint, ":///") {
		return endpoint
	}

	return "dns:///" + endpoint
}
