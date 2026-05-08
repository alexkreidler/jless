FROM rust:1.75-bookworm AS builder
RUN apt-get update && apt-get install -y libxcb-shape0-dev libxcb-xfixes0-dev
WORKDIR /src
COPY . .
RUN cargo build --release --target=x86_64-unknown-linux-gnu \
    && strip target/x86_64-unknown-linux-gnu/release/jless

FROM scratch
COPY --from=builder /src/target/x86_64-unknown-linux-gnu/release/jless /jless
