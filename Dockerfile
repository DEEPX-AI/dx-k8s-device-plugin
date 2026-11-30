# syntax=docker/dockerfile:1
# Multi-arch build. The binary is static (CGO off); dxcli and libdxrt are NOT
# baked in — they are mounted from the host at runtime (see deploy manifest), so
# the plugin always matches the node's installed driver/runtime version.
FROM --platform=$BUILDPLATFORM golang:1.22 AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
RUN go install github.com/google/go-licenses@v1.6.0
COPY . .
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -ldflags='-w -s' -o /out/dx-device-plugin ./cmd/dx-device-plugin
# License texts and NOTICE files of the Go modules linked into the binary.
# `check` fails the build when a dependency brings in a license outside the
# allow-list, so THIRD_PARTY_NOTICES.md gets reviewed before that ships.
# go-licenses skips the standard library, so Go's own LICENSE is copied by hand.
RUN export GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    && go-licenses check ./cmd/dx-device-plugin \
        --ignore github.com/DEEPX-AI/dx-k8s-device-plugin \
        --allowed_licenses=Apache-2.0,BSD-2-Clause,BSD-3-Clause,MIT \
    && go-licenses save ./cmd/dx-device-plugin \
        --ignore github.com/DEEPX-AI/dx-k8s-device-plugin \
        --save_path=/out/third_party \
    && install -D -m 0644 "$(go env GOROOT)/LICENSE" /out/third_party/go/LICENSE

# Not distroless: the plugin shells out to the host's dynamically linked dxcli
# for metadata/health, so it needs libc/libstdc++ present. The dxcli binary +
# libdxrt/libonnxruntime are mounted from the host at runtime.
#
# The base glibc must be >= the one the host's dxcli was built against, or every
# card reports Unhealthy. DXRT v3.4.2 needs GLIBC_2.38 / GLIBCXX_3.4.32, which
# debian:bookworm-slim (2.36) lacks; ubuntu:24.04 ships 2.39.
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /out/dx-device-plugin /usr/bin/dx-device-plugin
COPY --from=build /out/third_party /usr/share/doc/dx-device-plugin/third_party
COPY LICENSE NOTICE THIRD_PARTY_NOTICES.md /usr/share/doc/dx-device-plugin/
ENTRYPOINT ["/usr/bin/dx-device-plugin"]
