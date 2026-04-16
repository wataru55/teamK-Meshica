# syntax=docker/dockerfile:1

FROM golang:1.26-alpine AS builder
WORKDIR /app

COPY backend/ ./

RUN go mod download
RUN CGO_ENABLED=0 GOOS=linux go build -o /bin/api ./src/cmd

FROM golang:1.26-alpine AS final

COPY --from=builder /bin/api /bin/

EXPOSE 50051
EXPOSE 8080

ENTRYPOINT ["/bin/api"]
