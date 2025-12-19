FROM golang:1.23-alpine AS builder

# Install build dependencies
RUN apk add --no-cache git make

# Install jsonnet-bundler (jb)
RUN go install github.com/jsonnet-bundler/jsonnet-bundler/cmd/jb@latest

# Install Grizzly
RUN go install github.com/grafana/grizzly/cmd/grr@latest

# Final stage
FROM alpine:3.19

# Install runtime dependencies
RUN apk add --no-cache \
    ca-certificates \
    git \
    jsonnet \
    jq \
    make

# Copy Go binaries from builder
COPY --from=builder /go/bin/jb /usr/local/bin/jb
COPY --from=builder /go/bin/grr /usr/local/bin/grr

# Create working directory
WORKDIR /workspace

# Create output directory
RUN mkdir -p /workspace/output

# Set default command
CMD ["make", "help"]
