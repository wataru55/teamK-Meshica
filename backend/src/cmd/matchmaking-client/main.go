package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	"connectrpc.com/connect"
	matchmakingv1 "github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1"
	"github.com/CARookiesTraining2026/fresh26-team-k/backend/gen/public/matchmaking/v1/matchmakingv1connect"
	"google.golang.org/protobuf/encoding/protojson"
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
		printConnectError("start matchmaking", err)
		os.Exit(1)
	}

	log.Printf("waiting for StartMatchmaking stream response from %s", *baseURL)

	for stream.Receive() {
		res := stream.Msg()
		body, err := protojson.MarshalOptions{
			Multiline: true,
			Indent:    "  ",
		}.Marshal(res)
		if err != nil {
			fmt.Fprintf(os.Stderr, "marshal response: %v\n", err)
			os.Exit(1)
		}
		fmt.Printf("response.body=\n%s\n", body)
	}

	if err := stream.Err(); err != nil {
		printConnectError("stream error", err)
		os.Exit(1)
	}

	log.Println("stream closed")
}

func printConnectError(prefix string, err error) {
	fmt.Fprintf(os.Stderr, "%s: %v\n", prefix, err)

	var connectErr *connect.Error
	if !errors.As(err, &connectErr) {
		return
	}

	fmt.Fprintf(os.Stderr, "connect.code=%s\n", connectErr.Code())
	fmt.Fprintf(os.Stderr, "connect.message=%s\n", connectErr.Message())

	if meta := connectErr.Meta(); len(meta) > 0 {
		fmt.Fprintln(os.Stderr, "connect.meta:")
		for key, values := range meta {
			for _, value := range values {
				fmt.Fprintf(os.Stderr, "  %s: %s\n", key, value)
			}
		}
	}

	details := connectErr.Details()
	if len(details) == 0 {
		return
	}

	fmt.Fprintln(os.Stderr, "connect.details:")
	for _, detail := range details {
		msg, detailErr := detail.Value()
		if detailErr != nil {
			fmt.Fprintf(os.Stderr, "  decode_error=%v\n", detailErr)
			continue
		}

		body, marshalErr := protojson.MarshalOptions{
			Multiline: true,
			Indent:    "    ",
		}.Marshal(msg)
		if marshalErr != nil {
			fmt.Fprintf(os.Stderr, "  type=%s marshal_error=%v\n", detail.Type(), marshalErr)
			continue
		}

		fmt.Fprintf(os.Stderr, "  type=%s\n%s\n", detail.Type(), body)
	}
}
