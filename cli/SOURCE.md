Scripts vendorizados de https://github.com/resendegu/cli (MIT), diretório `kubectl/`, no commit
`727a1b96d18537711aa46c9f7f92a0b832227641` (`cluster_from_env` e `deploy`). Usados pelo job `deploy` do heimdall-web/api sem `container:`
(o runner do OKE não tem Docker). Atualizar copiando do repo de origem e subindo a tag da imagem.
