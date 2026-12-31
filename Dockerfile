# syntax=docker/dockerfile:1

FROM swift:6.4-noble AS build

RUN apt-get update && apt-get install -y --no-install-recommends \
        libssl-dev zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY Package.swift Package.resolved ./
COPY Sources ./Sources

RUN swift build -c release --product swift_garuda \
    && cp "$(swift build -c release --show-bin-path)/swift_garuda" /usr/local/bin/swift_garuda

FROM ubuntu:noble

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates libssl3 zlib1g libstdc++6 curl tzdata \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/lib/swift/linux/*.so /usr/lib/swift/linux/
COPY --from=build /usr/local/bin/swift_garuda /usr/local/bin/swift_garuda
ENV LD_LIBRARY_PATH=/usr/lib/swift/linux

WORKDIR /app
COPY Public ./Public

RUN useradd --uid 10001 --create-home --shell /usr/sbin/nologin garuda \
    && chown -R garuda:garuda /app
USER 10001:10001

EXPOSE 8000

HEALTHCHECK --interval=10s --timeout=3s --start-period=15s --retries=3 \
    CMD curl -fsS http://127.0.0.1:8000/health || exit 1

ENTRYPOINT ["/usr/local/bin/swift_garuda"]
CMD ["--host", "0.0.0.0", "--port", "8000", "--shards", "auto", "--access-log", "--drain-delay", "5000"]
