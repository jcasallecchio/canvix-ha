# Canvix para Home Assistant

App nativo do Home Assistant para executar o editor open-source Canvix com PostgreSQL dedicado, armazenamento persistente e atualizações controladas pelo Supervisor.

## Estado

Esta primeira versão está em preparação e ainda não deve ser instalada em um Home Assistant de produção. A imagem precisa ser publicada no GitHub Container Registry e validada no hardware de destino.

## O que inclui

- Canvix upstream fixado por commit em [`upstream-ref.txt`](upstream-ref.txt).
- PostgreSQL 17 privado ao container, sem porta de banco publicada.
- Banco, credencial interna e dados no volume persistente `/data` do app.
- Migrações Prisma no início do app.
- Encerramento do app e PostgreSQL para backup nativo consistente (`backup: cold`).
- Acesso direto pela porta TCP 8095 do Home Assistant.
- Opções de configuração para cookie HTTP e integrações externas opcionais.
- GitHub Actions para testes, build amd64 e publicação versionada no GHCR.
- Verificação semanal upstream; mudanças só são liberadas depois de typecheck, lint, testes e build passarem.

O upstream Canvix é licenciado sob MIT e mantém seus créditos. A adaptação deste repositório adiciona a embalagem para Home Assistant e um patch pequeno para cookies seguros em instalações HTTP na rede local. Veja [`patches/`](patches/) e [`canvix/DOCS.md`](canvix/DOCS.md).

## Instalação

Depois que uma imagem pública estiver disponível:

1. No Home Assistant, abra **Configurações → Apps → Lojas de apps**.
2. Adicione `https://github.com/jcasallecchio/canvix-ha` como repositório.
3. Atualize a loja, abra Canvix e instale.
4. Revise as opções do app, inicie-o e abra `http://<IP-DO-HOME-ASSISTANT>:8095`.

Este guia só se torna aplicável após a publicação e validação da imagem. Não configure o Cloudflare Tunnel para apontar a esta porta até revisar autenticação, TLS e regras de acesso.

## Atualizações

O workflow semanal verifica o commit padrão do upstream. Um candidato só recebe novo número de versão e imagem se os testes passarem. O Supervisor então mostra a atualização; a instalação continua manual por padrão. A execução de atualização e a aceitação pelo Supervisor ainda precisam de validação no HA de destino.

## Desenvolvimento

Requisitos: Git, Node.js 22, npm e Bash. Para executar os gates localmente:

```bash
bash scripts/test.sh
```

O build Docker amd64 é feito no GitHub Actions. O ambiente local desta tarefa não tem Docker.
