FROM golang:alpine AS source
WORKDIR /azcopy

ARG AZCOPY_VERSION=10.32.6
ENV AZCOPY_VERSION=$AZCOPY_VERSION
ENV AZCOPY_URLBASE=https://github.com/Azure/azure-storage-azcopy

RUN \
  apk --no-cache add curl patch && \
  curl -LO ${AZCOPY_URLBASE}/archive/v${AZCOPY_VERSION}.tar.gz && \
  tar zxf v${AZCOPY_VERSION}.tar.gz --strip-components=1 && \
  rm v${AZCOPY_VERSION}.tar.gz && \
  go mod vendor

FROM source AS builder

RUN \
  go build -o azcopy.out -mod=readonly -ldflags="-s -w" && \
  ./azcopy.out --version

FROM alpine
LABEL org.opencontainers.image.source=https://github.com/mfinelli/docker-azcopy
COPY entrypoint.sh /entrypoint.sh
COPY --from=source /azcopy/ /usr/src/azcopy
COPY --from=builder /azcopy/azcopy.out /usr/local/bin/azcopy
ENTRYPOINT ["/entrypoint.sh"]
CMD ["azcopy"]
