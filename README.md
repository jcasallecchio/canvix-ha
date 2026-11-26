# Canvix para Home Assistant

App nativo para executar o editor open-source Canvix com PostgreSQL dedicado, armazenamento persistente e atualizações controladas pelo Supervisor.

## Instalação ativa

- Home Assistant: `192.168.15.83`
- Endereço direto: `http://192.168.15.83:8095`
- Versão instalada e publicada: `1.0.1` (`ghcr.io/jcasallecchio/canvix-ha/amd64:1.0.1`)
- Repositório público do app: [github.com/jcasallecchio/canvix-ha](https://github.com/jcasallecchio/canvix-ha)
- Auto boot e watchdog habilitados; instalação de atualizações permanece manual.
- Ingress desativado até validação específica das rotas e ativos Next.js.

## O que inclui

- Código upstream fixado em [`upstream-ref.txt`](upstream-ref.txt), preparado por [`scripts/prepare-source.sh`](scripts/prepare-source.sh).
- PostgreSQL 17 dedicado, sem porta de banco publicada; banco, credencial e mídia em `/data`.
- Migrações Prisma aplicadas na inicialização.
- Backup frio nativo do Supervisor, que interrompe o app durante a captura.
- Porta web `8095/tcp` no host.
- Opções para cookie seguro via HTTPS e integrações externas opcionais.
- CI diário do upstream; candidatos só são publicados após validação, smoke test e build amd64 aprovados.

O upstream é licenciado sob MIT. Veja [`canvix/DOCS.md`](canvix/DOCS.md) para arquitetura, medições, backups, atualizações, limites e recuperação.

## Atualizações

O workflow [Check upstream](https://github.com/jcasallecchio/canvix-ha/actions/workflows/check-upstream.yml) roda diariamente às 06:17 UTC e aceita execução manual. Ao encontrar uma mudança, aplica o patch do Home Assistant e roda typecheck, lint, testes, build e smoke de autenticação, design, upload e persistência após reinício. Só então atualiza o pin e publica uma nova imagem versionada. O Supervisor mostra a versão nova; a instalação não é automática.

## Instalação em outro Home Assistant

1. Em **Configurações → Apps → Lojas de apps**, adicione `https://github.com/jcasallecchio/canvix-ha`.
2. Atualize a loja, instale Canvix e revise `secure_cookie` conforme o uso de HTTP LAN ou HTTPS.
3. Inicie o app e acesse `http://<IP-DO-HOME-ASSISTANT>:8095`.

Não encaminhe a porta diretamente para a internet sem TLS e controles de acesso. O Cloudflare Tunnel desta instalação não foi alterado nem conectado ao Canvix.

## Desenvolvimento

Requisitos: Git, Node.js 22, npm e Bash. Os gates locais estão em `bash scripts/test.sh`; o build Docker amd64 e publicação ocorrem no GitHub Actions.
