FROM alpine:latest

ARG PB_VERSION=0.37.5
ARG PLATFORM=linux
# PocketBase releases moved off GitHub starting with v0.41.0.
# Releases are downloaded from PB_DOWNLOAD_URL, falling back to the old GitHub
# releases (PB_FALLBACK_DOWNLOAD_URL) for versions that were never migrated (<= v0.40.x).
ARG PB_DOWNLOAD_URL=https://ganigeorgiev.com/meta/pocketbase/pocketbase/download
ARG PB_FALLBACK_DOWNLOAD_URL=https://github.com/pocketbase/pocketbase/releases/download
# Docker automatically sets these
ARG TARGETARCH
ARG TARGETVARIANT

RUN apk add --no-cache \
    unzip \
    ca-certificates

# Logic to map Docker's architecture names to PocketBase's filenames
# 1. If TARGETARCH is "arm", we assume "armv7" (PocketBase naming)
# 2. For everything else (amd64, arm64, ppc64le, s390x), we use the TARGETARCH directly.
RUN set -ex; \
    if [ "$TARGETARCH" = "arm" ]; then \
        PB_ARCH="armv7"; \
    else \
        PB_ARCH="$TARGETARCH"; \
    fi && \
    PB_FILE="pocketbase_${PB_VERSION}_${PLATFORM}_${PB_ARCH}.zip" && \
    { wget -O /tmp/pb.zip "${PB_DOWNLOAD_URL}/v${PB_VERSION}/${PB_FILE}" \
      || wget -O /tmp/pb.zip "${PB_FALLBACK_DOWNLOAD_URL}/v${PB_VERSION}/${PB_FILE}"; }

RUN unzip /tmp/pb.zip -d /pb/

EXPOSE 8080

CMD ["/pb/pocketbase", "serve", "--http=0.0.0.0:8080"]
