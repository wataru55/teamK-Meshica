# syntax=docker/dockerfile:1

FROM golang:1.26-alpine AS builder
WORKDIR /app

COPY backend/ ./

RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /bin/api ./src/cmd/api
RUN CGO_ENABLED=0 GOOS=linux go build -o /bin/match-worker ./src/cmd/match-worker
RUN CGO_ENABLED=0 GOOS=linux GOBIN=/bin go install github.com/rubenv/sql-migrate/sql-migrate@v1.8.1

FROM alpine:3.22 AS final

RUN apk add --no-cache ca-certificates && \
    addgroup -S appgroup && \
    adduser -S -G appgroup -u 10001 appuser

WORKDIR /app

COPY --from=builder /bin/api /bin/
COPY --from=builder /bin/match-worker /bin/
COPY --from=builder /bin/sql-migrate /bin/
COPY --chown=appuser:appgroup backend/migrations /app/migrations

EXPOSE 50051
EXPOSE 8080

USER appuser

ENTRYPOINT ["/bin/api"]
