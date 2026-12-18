# syntax=docker/dockerfile:1
# GitHub Actions runner (linux/arm64) = imagem oficial + libs de sistema do Chromium do Playwright
# + ferramentas de CI/CD (kubectl, toolchain do `deploy` do resendegu/cli, clientes psql/redis-cli).
# Camadas finas de proposito: a base e compartilhada pelo digest e o disco efemero dos nos e apertado.

# --- Estagio JS: toolchain do `deploy` (kube-templates). Pacotes JS puros; so os arquivos sao copiados.
FROM --platform=linux/arm64 node:22-slim AS js
RUN npm i -g --no-fund --no-audit ejs-cli ts-node typescript@~5 @resendegu/kube-templates@1.1.0 @types/node@~24
RUN npm cache clean --force \
 && rm -rf /root/.npm /root/.cache /tmp/* \
 && (find /usr/local/lib/node_modules -type d \( -name test -o -name tests \) -prune -exec rm -rf {} + 2>/dev/null || true) \
 && (find /usr/local/lib/node_modules -name '*.map' -delete 2>/dev/null || true)
# Smoke: o pacote carrega e os binarios respondem.
RUN NODE_PATH=/usr/local/lib/node_modules node -e "require('@resendegu/kube-templates'); console.log('kube-templates ok')" \
 && ts-node --version && test -e /usr/local/bin/ejs-cli && test -e /usr/local/bin/tsc
# Recria os symlinks relativos de /usr/local/bin no estagio final (COPY nao preserva symlink como link).
RUN for b in ts-node ejs-cli tsc; do printf 'ln -sf %s /usr/local/bin/%s\n' "$(readlink /usr/local/bin/$b)" "$b"; done > /links.sh \
 && cat /links.sh

# --- Estagio final
FROM --platform=linux/arm64 ghcr.io/actions/actions-runner:2.339.1@sha256:9875ccfbe6abf16b94c90fe13787f733abc5ecf6c4e13978ecb7239ad5e5352a

LABEL org.opencontainers.image.source="https://github.com/resendegu/gha-runner-image" \
      org.opencontainers.image.description="actions-runner 2.339.1 + Chromium/Playwright 1.64.0 libs + kubectl + deploy toolchain (arm64)" \
      org.opencontainers.image.licenses="MIT"

ARG KUBECTL_VERSION=v1.36.4
ARG KUBECTL_SHA256=0ecf44450ee6063bf19dd166a103ee6df4a9034455c2abce626e6eea657d73fb

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libasound2t64 libatk-bridge2.0-0t64 libatk1.0-0t64 libatspi2.0-0t64 libcairo2 libcups2t64 libdbus-1-3 libdrm2 libgbm1 libglib2.0-0t64 libnspr4 libnss3 libpango-1.0-0 libx11-6 libxcb1 libxcomposite1 libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2 \
      libfontconfig1 libfreetype6 fonts-liberation fonts-freefont-ttf fonts-noto-color-emoji \
      jq unzip zip curl ca-certificates \
      postgresql-client redis-tools \
 && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb \
 && chmod 0755 /home/runner

# kubectl (versao do servidor do OKE; sha256 fixo, verificado no build).
RUN curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/arm64/kubectl" \
 && echo "${KUBECTL_SHA256}  /usr/local/bin/kubectl" | sha256sum --check --strict \
 && chmod 0755 /usr/local/bin/kubectl

# Toolchain do `deploy` (o script espera /usr/local/lib/node_modules/@resendegu/kube-templates e @types/node).
# `node` vem do actions/setup-node do job (use node-version 22, como o resendegu/cli).
COPY --from=js /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --from=js /links.sh /tmp/links.sh
RUN sh /tmp/links.sh && rm -f /tmp/links.sh
COPY --chmod=0755 cli/cluster_from_env cli/deploy /usr/local/bin/

# Smoke do build: falha cedo se algo nao executa em arm64.
RUN kubectl version --client && psql --version && redis-cli --version \
 && test -x /usr/local/bin/ts-node && test -x /usr/local/bin/ejs-cli \
 && test -d /usr/local/lib/node_modules/@resendegu/kube-templates \
 && test -d /usr/local/lib/node_modules/@types/node
USER runner
