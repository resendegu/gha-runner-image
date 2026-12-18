# syntax=docker/dockerfile:1
# GitHub Actions runner (linux/arm64) = imagem oficial + libs de sistema do Chromium do Playwright.
# Camada unica e fina de proposito: a base e compartilhada pelo digest e o disco efemero dos nos e apertado.
# Lista = nativeDeps "chromium" do Playwright 1.64.0 para Ubuntu 24.04 (atualizar junto com o Playwright).
FROM --platform=linux/arm64 ghcr.io/actions/actions-runner:2.339.1@sha256:9875ccfbe6abf16b94c90fe13787f733abc5ecf6c4e13978ecb7239ad5e5352a

LABEL org.opencontainers.image.source="https://github.com/resendegu/gha-runner-image" \
      org.opencontainers.image.description="actions-runner 2.339.1 + Chromium/Playwright 1.64.0 system libs (arm64)" \
      org.opencontainers.image.licenses="MIT"

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libasound2t64 libatk-bridge2.0-0t64 libatk1.0-0t64 libatspi2.0-0t64 libcairo2 libcups2t64 libdbus-1-3 libdrm2 libgbm1 libglib2.0-0t64 libnspr4 libnss3 libpango-1.0-0 libx11-6 libxcb1 libxcomposite1 libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2 \
      libfontconfig1 libfreetype6 fonts-liberation fonts-freefont-ttf fonts-noto-color-emoji \
      jq unzip zip \
 && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb \
 && chmod 0755 /home/runner
USER runner
