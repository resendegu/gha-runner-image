# gha-runner-image

Imagem `linux/arm64` do runner do GitHub Actions (`actions/actions-runner`) com as bibliotecas de sistema
do Chromium do Playwright, para rodar em um cluster Kubernetes ARM64 sem `root` nem `sudo` no pod.

- Base: `ghcr.io/actions/actions-runner` fixada por digest.
- Uma camada fina: libs do Chromium (lista `nativeDeps` do Playwright), fontes básicas, `jq`, `unzip`, `zip`.
- Não contém segredos nem configuração de registro: o registro do runner é feito em tempo de execução.
- Build automático por GitHub Actions (runner ARM64 hospedado, gratuito em repositório público).
