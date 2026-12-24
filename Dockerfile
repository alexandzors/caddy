# Packages prebuilt binaries: run build.sh for the target platform first.
# BINARY selects the variant: caddy or caddy-l4.
ARG VERSION=2
FROM caddy:${VERSION}-alpine

ARG TARGETOS
ARG TARGETARCH
ARG BINARY=caddy
COPY --chmod=755 dist/${TARGETOS}_${TARGETARCH}/${BINARY} /usr/bin/caddy

LABEL org.opencontainers.image.authors="github.com/alexandzors" \
      org.opencontainers.image.source="https://github.com/alexandzors/caddy" \
      org.opencontainers.image.url="https://github.com/alexandzors/caddy"
