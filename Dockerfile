FROM --platform=$BUILDPLATFORM rust:1.75-bookworm AS builder

ARG TARGETPLATFORM
ARG BUILDPLATFORM

RUN apt-get update && apt-get install -y \
    libxcb-shape0-dev libxcb-xfixes0-dev \
    gcc-aarch64-linux-gnu libc6-dev-arm64-cross \
    libxcb-shape0-dev:arm64 libxcb-xfixes0-dev:arm64 \
    || true

RUN case "$TARGETPLATFORM" in \
      linux/amd64) echo "x86_64-unknown-linux-gnu" ;; \
      linux/arm64) echo "aarch64-unknown-linux-gnu" ;; \
      *) echo "unsupported: $TARGETPLATFORM" && exit 1 ;; \
    esac > /tmp/rust-target && \
    rustup target add $(cat /tmp/rust-target)

WORKDIR /src
COPY . .

RUN TARGET=$(cat /tmp/rust-target) && \
    if [ "$TARGET" = "aarch64-unknown-linux-gnu" ]; then \
      export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc; \
    fi && \
    cargo build --release --target="$TARGET" && \
    cp "target/$TARGET/release/jless" /jless

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y libxcb-shape0 libxcb-xfixes0 && rm -rf /var/lib/apt/lists/*
COPY --from=builder /jless /usr/local/bin/jless
ENTRYPOINT ["jless"]
