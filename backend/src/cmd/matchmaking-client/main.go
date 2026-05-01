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
	"google.golang.org/protobuf/proto"
)

func main() {
	baseURL := flag.String("base-url", "http://localhost:8080", "Connect API base URL")
	bearerToken := flag.String("bearer-token", "", "Bearer token to set in Authorization header")
	timeout := flag.Duration("timeout", 0, "overall request timeout; 0 disables timeout")
	rpc := flag.String("rpc", "subscribe-waiting-user-count", "RPC to call: get-status | start | start-v2 | cancel | subscribe-my-matchmaking-status | subscribe-waiting-user-count")
	latitude := flag.Float64("latitude", 0, "latitude for RPCs that accept location")
	longitude := flag.Float64("longitude", 0, "longitude for RPCs that accept location")
	flag.Parse()

	ctx, cancel := newRequestContext(*timeout)
	defer cancel()

	client := matchmakingv1connect.NewMatchmakingServiceClient(http.DefaultClient, *baseURL)

	switch *rpc {
	case "get-status":
		req := connect.NewRequest(&matchmakingv1.GetMyMatchmakingStatusRequest{})
		setBearerToken(req, *bearerToken)
		res, err := client.GetMyMatchmakingStatus(
			ctx,
			req,
		)
		if err != nil {
			printConnectError("get matchmaking status", err)
			os.Exit(1)
		}
		printProtoMessage("response.body", res.Msg)
	case "start":
		req := connect.NewRequest(&matchmakingv1.StartMatchmakingRequest{})
		setBearerToken(req, *bearerToken)
		stream, err := client.StartMatchmaking(
			ctx,
			req,
		)
		if err != nil {
			printConnectError("start matchmaking", err)
			os.Exit(1)
		}
		log.Printf("waiting for StartMatchmaking stream response from %s", *baseURL)
		for stream.Receive() {
			printProtoMessage("response.body", stream.Msg())
		}
		if err := stream.Err(); err != nil {
			printConnectError("stream error", err)
			os.Exit(1)
		}
		log.Println("stream closed")
	case "start-v2":
		req := connect.NewRequest(&matchmakingv1.StartMatchmakingV2Request{
			Latitude:  *latitude,
			Longitude: *longitude,
		})
		setBearerToken(req, *bearerToken)
		stream, err := client.StartMatchmakingV2(
			ctx,
			req,
		)
		if err != nil {
			printConnectError("start matchmaking v2", err)
			os.Exit(1)
		}
		log.Printf("waiting for StartMatchmakingV2 stream response from %s", *baseURL)
		for stream.Receive() {
			printProtoMessage("response.body", stream.Msg())
		}
		if err := stream.Err(); err != nil {
			printConnectError("stream error", err)
			os.Exit(1)
		}
		log.Println("stream closed")
	case "cancel":
		req := connect.NewRequest(&matchmakingv1.CancelMatchmakingRequest{})
		setBearerToken(req, *bearerToken)
		res, err := client.CancelMatchmaking(
			ctx,
			req,
		)
		if err != nil {
			printConnectError("cancel matchmaking", err)
			os.Exit(1)
		}
		printProtoMessage("response.body", res.Msg)
	case "subscribe-my-matchmaking-status":
		req := connect.NewRequest(&matchmakingv1.SubscribeMyMatchmakingStatusRequest{})
		setBearerToken(req, *bearerToken)
		stream, err := client.SubscribeMyMatchmakingStatus(
			ctx,
			req,
		)
		if err != nil {
			printConnectError("subscribe my matchmaking status", err)
			os.Exit(1)
		}
		log.Printf("waiting for SubscribeMyMatchmakingStatus stream response from %s", *baseURL)
		for stream.Receive() {
			printProtoMessage("response.body", stream.Msg())
		}
		if err := stream.Err(); err != nil {
			printConnectError("stream error", err)
			os.Exit(1)
		}
		log.Println("stream closed")
	case "subscribe-waiting-user-count":
		req := connect.NewRequest(&matchmakingv1.SubscribeWaitingUserCountRequest{})
		setBearerToken(req, *bearerToken)
		stream, err := client.SubscribeWaitingUserCount(
			ctx,
			req,
		)
		if err != nil {
			printConnectError("subscribe waiting user count", err)
			os.Exit(1)
		}
		log.Printf("waiting for SubscribeWaitingUserCount stream response from %s", *baseURL)
		for stream.Receive() {
			printProtoMessage("response.body", stream.Msg())
		}
		if err := stream.Err(); err != nil {
			printConnectError("stream error", err)
			os.Exit(1)
		}
		log.Println("stream closed")
	default:
		fmt.Fprintf(os.Stderr, "unsupported rpc: %s\n", *rpc)
		os.Exit(2)
	}
}

func setBearerToken[T any](req *connect.Request[T], token string) {
	if token == "" {
		return
	}
	req.Header().Set("Authorization", "Bearer "+token)
}

func newRequestContext(timeout time.Duration) (context.Context, context.CancelFunc) {
	if timeout <= 0 {
		return context.WithCancel(context.Background())
	}

	return context.WithTimeout(context.Background(), timeout)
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

func printProtoMessage(prefix string, msg proto.Message) {
	body, err := protojson.MarshalOptions{
		Multiline: true,
		Indent:    "  ",
	}.Marshal(msg)
	if err != nil {
		fmt.Fprintf(os.Stderr, "marshal response: %v\n", err)
		os.Exit(1)
	}
	fmt.Printf("%s=\n%s\n", prefix, body)
}
