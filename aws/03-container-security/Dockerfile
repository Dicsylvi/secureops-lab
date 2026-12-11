FROM alpine:3.22

LABEL org.opencontainers.image.title="SecureOps Lab"
LABEL org.opencontainers.image.description="Container supply chain security lab"

RUN apk upgrade --no-cache && \
    addgroup -S secureops && \
    adduser -S -G secureops secureops

USER secureops

CMD ["sh", "-c", "echo 'SecureOps Lab container security test'"]
