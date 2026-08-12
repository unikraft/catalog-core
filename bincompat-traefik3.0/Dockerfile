FROM --platform=linux/amd64 golang:1.22.12-alpine3.21 AS builder

WORKDIR /traefik-src

RUN apk add --no-cache git gcc musl-dev nodejs npm yarn ca-certificates

RUN git clone --depth 1 -b v3.0.0 https://github.com/traefik/traefik.git .

RUN cd webui && yarn config set ignore-engines true && npm install && npm run build

RUN go build -buildmode=pie -tags netgo \
    -ldflags '-s -w -linkmode external -extldflags -static-pie -X github.com/traefik/traefik/v3/pkg/version.Version=v3.0.0' \
    -o /traefik-binary ./cmd/traefik

FROM --platform=linux/amd64 scratch

COPY --from=builder /traefik-binary /usr/local/bin/traefik

COPY config.yml /etc/traefik/config.yml

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
