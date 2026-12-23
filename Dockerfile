ARG UPSTREAM_IMAGE=eceasy/cli-proxy-api:v8.1.36@sha256:cc04dd9b0833ab67d6648d460adf6d8d8258aba7f13f86bf28df6e20bfa81417
FROM golang:1.26-bookworm AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY cmd ./cmd
COPY internal ./internal
COPY web ./web
ARG TARGETOS=linux
ARG TARGETARCH
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build -trimpath -ldflags="-s -w" -o /out/unraid-wrapper ./cmd/unraid-wrapper

FROM ${UPSTREAM_IMAGE}
COPY --from=build /out/unraid-wrapper /usr/local/bin/unraid-wrapper
COPY LICENSE /usr/share/licenses/cliproxyapi-unraid/LICENSE
COPY licenses /usr/share/licenses/cliproxyapi-unraid/dependencies
LABEL org.opencontainers.image.source="https://github.com/Sivivatu/CLIProxyAPI_unraid" \
      org.opencontainers.image.title="CLIProxyAPI for Unraid (Sivivatu test fork)" \
      org.opencontainers.image.licenses="MIT"
WORKDIR /data
EXPOSE 8317 8318
HEALTHCHECK --interval=30s --timeout=5s --start-period=45s --retries=3 CMD ["/usr/local/bin/unraid-wrapper", "healthcheck"]
ENTRYPOINT ["/usr/local/bin/unraid-wrapper"]
CMD []
