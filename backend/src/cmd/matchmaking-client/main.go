package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"net/http"
	"time"

	"connectrpc.com/connect"
	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
)

func main() {
	baseURL := flag.String("base-url", "http://localhost:8080", "Connect API base URL")
	timeout := flag.Duration("timeout", 90*time.Second, "overall request timeout")
	flag.Parse()

	ctx, cancel := context.WithTimeout(context.Background(), *timeout)
	defer cancel()

	client := matchmakingv1connect.NewMatchmakingServiceClient(http.DefaultClient, *baseURL)

	stream, err := client.StartMatchmaking(
		ctx,
		connect.NewRequest(&matchmakingv1.StartMatchmakingRequest{}),
	)
	if err != nil {
		log.Fatalf("start matchmaking: %v", err)
	}

	log.Printf("waiting for StartMatchmaking stream response from %s", *baseURL)

	for stream.Receive() {
		res := stream.Msg()
		fmt.Printf("group_id=%s\n", res.GetGroupId())
	}

	if err := stream.Err(); err != nil {
		log.Fatalf("stream error: %v", err)
	}

	log.Println("stream closed")
}
