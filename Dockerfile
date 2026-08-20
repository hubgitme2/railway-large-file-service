FROM debian:bookworm-slim AS tgapi-build

RUN apt-get update && apt-get install -y --no-install-recommends \
    git make cmake g++ zlib1g-dev libssl-dev gperf php-cli ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 --recursive https://github.com/tdlib/telegram-bot-api.git .

RUN mkdir build && cd build \
    && cmake -DCMAKE_BUILD_TYPE=Release .. \
    && cmake --build . --target install -- -j"$(nproc)"

# ── مرحله‌ی نهایی: همون توزیع (Debian bookworm) که مرحله‌ی بیلد بود، تا کتابخونه‌ها ۱۰۰٪ سازگار باشن ──
FROM node:20-bookworm-slim

COPY --from=tgapi-build /usr/local/bin/telegram-bot-api /usr/local/bin/telegram-bot-api

WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev
COPY server.js ./
COPY entrypoint.sh ./
RUN chmod +x entrypoint.sh

RUN mkdir -p /data/telegram-bot-api

ENV TELEGRAM_LOCAL_PORT=8081
EXPOSE 8080

ENTRYPOINT ["./entrypoint.sh"]
