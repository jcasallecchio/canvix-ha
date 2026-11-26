# Canvix

Editor self-hosted de design gráfico empacotado como app nativo do Home Assistant. Persistência em PostgreSQL 17 dedicado, acessível apenas dentro do container. Os dados do app ficam em `/data` e são incluídos no backup nativo do Supervisor.

- Porta direta: `8095/tcp`.
- Arquitetura publicada: `amd64` (`generic-x86-64`).
- Inicialização: automática.
- Backup: frio, interrompe o app para a captura consistente.
- Ingress: desativado até validação com as rotas e ativos atuais do Next.js.
- APIs externas: opcionais, não necessárias para salvar e editar projetos básicos.

Consulte [`DOCS.md`](DOCS.md) para configuração, dados, backup, atualização e recuperação.
