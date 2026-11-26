# Canvix — documentação do app

## Arquitetura

O Supervisor executa uma imagem amd64 que contém o servidor Next.js do Canvix e um PostgreSQL 17 dedicado. O PostgreSQL escuta somente em `127.0.0.1:5432`; apenas o servidor web é publicado. No primeiro início, o banco e a credencial interna são criados em `/data`, e as migrações Prisma são aplicadas antes do servidor iniciar. A credencial é um arquivo aleatório hexadecimal com permissão restrita e é persistida junto com o banco.

O upstream atual armazena projetos, sessões, templates, uploads de mídia e dados do editor no PostgreSQL, inclusive mídia em colunas `bytea`. Por isso, os dados estão em `/data/postgres`; não existe pasta separada de uploads para mover para mídia externa. O app não monta discos nem diretórios de outras aplicações.

## Acesso e autenticação

Abra `http://<IP-DO-HOME-ASSISTANT>:8095`. A porta do host pode ser alterada ou desligada na configuração do app. O login e as contas são providos pelo próprio Canvix. Para acesso externo por proxy/Tunnel HTTPS, habilite `secure_cookie`; para HTTP dentro da LAN, mantenha desabilitado. Não encaminhe a porta publicamente sem TLS e regras de acesso apropriadas.

O Ingress permanece desativado: a compatibilidade do editor com prefixos de caminho do Home Assistant ainda não foi testada. O acesso direto está configurado como o caminho inicial.

## Opções

| Opção | Padrão | Uso |
|---|---:|---|
| `secure_cookie` | `false` | Define o atributo `Secure` do cookie de sessão. Ative para HTTPS; deixe desativado para HTTP na LAN. |
| `zai_base_url` | vazio | Endpoint compatível usado por recursos opcionais de IA. |
| `zai_api_key` | vazio | Chave opcional do provedor de IA configurado. |
| `pexels_api_key` | vazio | Pesquisa opcional de imagens/vídeos do Pexels. |
| `pixabay_api_key` | vazio | Pesquisa opcional de mídia do Pixabay. |
| `freesound_api_key` | vazio | Pesquisa opcional de áudio do Freesound. |

As chaves são campos secretos no formulário do Supervisor e são passadas ao processo na inicialização. Não são necessárias para recursos básicos. Reinicie o app depois de alterar opções.

## Dados e backups

O diretório `/data` guarda o banco PostgreSQL e o arquivo de credencial. O Supervisor faz backup frio, parando o app antes de copiar os dados. Isso evita copiar o banco enquanto está em execução. O backup deve incluir o app Canvix e seus dados. Não remova manualmente `/data/.db-password` nem `postgres/data`.

Restauração: use **Configurações → Sistema → Backups** para restaurar o app Canvix e seus dados, e então inicie o app. Não foi feito um teste de restauração isolado nesta instalação.

## Atualização e rollback

O Supervisor controla a instalação das versões, com atualização automática desligada por padrão. O workflow semanal testa o upstream e publica a nova imagem somente após todos os gates passarem. Uma atualização de banco pode avançar o schema; voltar à imagem antiga não desfaz migrations. Antes de atualização importante, crie um backup do Home Assistant. Para rollback de schema, restaure o backup que contém a versão anterior do Canvix e seus dados.

Tags antigas ficam no GHCR. Não use `latest` para rollback; escolha a versão anterior pela interface do Supervisor e restaure o backup compatível.

## Resolução de problemas

- **App reinicia:** veja o log do app pelo Supervisor. O banco e as migrations precisam ficar saudáveis antes de o Next iniciar.
- **Não abre na porta 8095:** confirme que o app está iniciado e que a porta não foi desligada ou ocupada.
- **Login não persiste em HTTP:** confira `secure_cookie` (desativado no acesso local HTTP).
- **Sem recursos de IA ou busca externa:** as funções básicas continuam disponíveis; configure somente a chave do serviço opcional utilizado.
- **Pouco espaço no SSD:** uploads de imagem, áudio e vídeo são armazenados no banco do Canvix e consomem `/data`.

## Limitações atuais

- amd64 apenas; sem suporte de imagem ARM.
- Ingress não validado e desligado.
- Armazenamento externo de mídia não é aplicável ao modelo de armazenamento atual (mídia vive no PostgreSQL).
- Uso de CPU/RAM e tamanho final da imagem ainda precisam ser medidos no HA real.
- Instalação, teste funcional do editor e restauração ainda não foram concluídos.
- O app não foi integrado ao Cloudflare Tunnel.
