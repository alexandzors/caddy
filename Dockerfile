# Packages prebuilt binaries: run build.sh for the target platform first.
# BINARY selects the variant: caddy or caddy-l4.
ARG VERSION=2
ARG BASE_DIGEST
FROM docker.io/library/caddy:${VERSION}-alpine${BASE_DIGEST:+@${BASE_DIGEST}}

ARG TARGETOS
ARG TARGETARCH
ARG BINARY=caddy
COPY --chmod=755 dist/${TARGETOS}_${TARGETARCH}/${BINARY} /usr/bin/caddy

# Set every label the base image sets, or its values are inherited.
ARG VERSION=2
ARG BASE_DIGEST
ARG CREATED
ARG REVISION
LABEL org.opencontainers.image.created="${CREATED}" \
      org.opencontainers.image.authors="github.com/alexandzors" \
      org.opencontainers.image.url="https://hub.docker.com/r/alexandzors/caddy" \
      org.opencontainers.image.documentation="https://github.com/alexandzors/caddy#readme" \
      org.opencontainers.image.source="https://github.com/alexandzors/caddy" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.vendor="alexandzors" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.title="${BINARY}" \
      org.opencontainers.image.description="Unofficial Caddy build with extra plugins. The caddy-l4 variant adds layer 4 proxying and the CrowdSec bouncer." \
      org.opencontainers.image.base.name="docker.io/library/caddy:${VERSION}-alpine" \
      org.opencontainers.image.base.digest="${BASE_DIGEST}"
