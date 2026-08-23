FROM --platform=linux/amd64 golang:1.26@sha256:5f240956f965ebed294243ca174e775f8357e25d3a7bce8923d69c0909b08f7f AS build

WORKDIR /src

RUN apt-get update && apt-get install -y --no-install-recommends musl-tools && \
    rm -rf /var/lib/apt/lists/*

ARG VERSION=2.13.4
RUN git clone --depth 1 --branch v${VERSION} \
    https://github.com/mccutchen/go-httpbin.git .

RUN --mount=type=cache,target=/root/.cache/go-build \
    mkdir -p /src/dist && \
    CGO_ENABLED=1 CC=musl-gcc go build \
      -buildmode=pie \
      -ldflags='-linkmode external -extldflags "-static-pie"' \
      -o /src/dist/go-httpbin ./cmd/go-httpbin
