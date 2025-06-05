# Build stage
FROM golang:1.24 AS builder

# Set necessary environment variables
ENV CGO_ENABLED=1
ENV GOOS=linux
ENV GOARCH=amd64
ARG SONIC_VERSION=v2.0.6

WORKDIR /tmp

RUN set -eux; \
    apt-get update && \
    apt-get install -y \
        ca-certificates \
        curl \
        wget \
        git \
        build-essential \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch ${SONIC_VERSION} https://github.com/0xsoniclabs/sonic.git && \
    cd sonic && \
    make

# Final stage

FROM ubuntu:22.04

WORKDIR /root/.sonic

# Install runtime dependencies, including glibc
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl jq && rm -rf /var/lib/apt/lists/*

# Copy binaries from builder stage
COPY --from=builder /tmp/sonic/build/ /usr/local/bin

# Expose Sonic's default ports (change if necessary)
EXPOSE 18545/tcp 18546/tcp 5050/tcp 5050/udp

ENTRYPOINT ["sonicd"]