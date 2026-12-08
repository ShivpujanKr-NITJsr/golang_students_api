FROM golang:1.24.5-bookworm AS builder

WORKDIR /src

RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev \
    && rm -rf /var/lib/apt/lists/*

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=1 GOOS=linux go build \
    -o /out/students-api ./cmd/students-api

FROM debian:bookworm-slim

WORKDIR /app

COPY --from=builder /out/students-api /app/students-api
COPY config/docker.yaml /app/config/docker.yaml

RUN mkdir -p /app/storage

ENV CONFIG_PATH=/app/config/docker.yaml

EXPOSE 8002

CMD ["/app/students-api"]
