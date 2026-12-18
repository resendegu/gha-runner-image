# gha-runner-image

Imagem `linux/arm64` do runner do GitHub Actions (`actions/actions-runner`) com as bibliotecas de sistema
do Chromium do Playwright, para rodar em um cluster Kubernetes ARM64 sem `root` nem `sudo` no pod.

- Base: `ghcr.io/actions/actions-runner` fixada por digest.
- Camadas finas: libs do Chromium (lista `nativeDeps` do Playwright), fontes básicas, `jq`, `unzip`, `zip`.
- **r2:** `kubectl` (sha256 fixo), clientes `psql` e `redis-cli`, e a toolchain do `deploy` do [`resendegu/cli`](https://github.com/resendegu/cli) (`ts-node`, `ejs-cli`, `typescript`, `@resendegu/kube-templates@1.1.0`, `cluster_from_env`, `deploy`; ver `cli/SOURCE.md`), para jobs de deploy **sem `container:`** (o runner não tem Docker). O `node` vem do `actions/setup-node` (versão 22) do próprio job.
- Não contém segredos nem configuração de registro: o registro do runner é feito em tempo de execução.
- Build automático por GitHub Actions (runner ARM64 hospedado, gratuito em repositório público).
