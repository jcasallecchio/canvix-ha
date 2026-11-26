# Changelog

## 1.0.2 — upload anônimo em HTTP LAN

- Cookies anônimos agora respeitam `secure_cookie`, corrigindo uploads anônimos por HTTP na rede local e mantendo `Secure` quando a opção está ativada.
- Smoke test inclui upload anônimo; patch validado sobre o commit upstream fixado.

## 1.0.1 — atualização de validação

- Rebuild versionado para validar a atualização nativa pelo Supervisor sem alterar os dados persistentes.
- CI diário do upstream e smoke de autenticação, design, upload e persistência após reinício.

## 1.0.0 — versão inicial

- Empacotamento nativo do Canvix para Home Assistant OS amd64.
- PostgreSQL 17 interno e persistente em `/data`.
- Backup frio e porta direta 8095.
- Patch para cookies HTTP na rede local.
- CI com validação, smoke test e publicação pública no GHCR.
