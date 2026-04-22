# syntax=docker/dockerfile:1

FROM golang:1.26-alpine

WORKDIR /app

RUN apk add --no-cache bash git build-base postgresql-client
RUN go install github.com/air-verse/air@latest

COPY backend/go.mod ./
RUN go mod download

COPY backend/.air.toml ./
COPY backend/.air.worker.toml ./
COPY backend/src ./src
COPY backend/gen ./gen

EXPOSE 50051
EXPOSE 8080

CMD ["air", "-c", ".air.toml"]
