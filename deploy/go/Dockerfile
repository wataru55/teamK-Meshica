# syntax=docker/dockerfile:1

FROM golang:1.26-alpine AS builder
WORKDIR /app

COPY backend/ ./

RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /bin/api ./src/cmd

FROM alpine:3.22 AS final

RUN apk add --no-cache ca-certificates && \
    addgroup -S appgroup && \
    adduser -S -G appgroup -u 10001 appuser

COPY --from=builder /bin/api /bin/

EXPOSE 50051
EXPOSE 8080

USER appuser

ENTRYPOINT ["/bin/api"]
