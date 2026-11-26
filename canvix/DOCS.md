# Canvix — documentação do app

## Estado e arquitetura

O app está instalado no Home Assistant `192.168.15.83` como `509d9462_canvix`, versão `1.0.1`, imagem `ghcr.io/jcasallecchio/canvix-ha/amd64:1.0.1`. O Supervisor informa estado `started`, boot `auto`, watchdog ativo e `auto_update: false`. A página é `http://192.168.15.83:8095`.

A imagem amd64 executa Next.js e PostgreSQL 17 dedicado. O banco só escuta dentro do container; a única porta publicada é web `8095/tcp`. O app usa armazenamento persistente do Supervisor em `/data`. Migrações Prisma são aplicadas no início. O upstream está pinado em [`../upstream-ref.txt`](../upstream-ref.txt), commit `3e8579f3391e57f67e7fef10f30ba4a0346a88da`, com adaptação em [`../patches/canvix-ha-compatibility.patch`](../patches/canvix-ha-compatibility.patch).

O upstream armazena projetos, sessões, templates e uploads em PostgreSQL; arquivos de mídia ficam em `bytea`. Não há diretório de uploads separado para mover a um disco externo. O app não monta discos nem pastas de outras aplicações.

## Acesso e autenticação

Abra `http://192.168.15.83:8095` pela rede local. O login e as contas são providos pelo Canvix. `secure_cookie` está `false` para suportar HTTP na LAN. Ative essa opção quando o acesso ocorrer por HTTPS; HTTP não deve ser encaminhado diretamente à internet.

Ingress permanece desligado porque ainda não foi validado com rotas e ativos Next.js sob prefixo. O acesso direto está validado. Nenhuma configuração de Cloudflare Tunnel, DNS, proxy ou firewall foi modificada.

## Opções

| Opção | Padrão | Uso |
|---|---:|---|
| `secure_cookie` | `false` | Define o atributo `Secure` nos cookies de sessão e visitantes. Ative para HTTPS; mantenha desligado para HTTP na LAN. |
| `zai_base_url` | vazio | Endpoint compatível usado por recursos opcionais de IA. |
| `zai_api_key` | vazio | Chave opcional do provedor de IA configurado. |
| `pexels_api_key` | vazio | Pesquisa opcional de mídia. |
| `pixabay_api_key` | vazio | Pesquisa opcional de mídia. |
| `freesound_api_key` | vazio | Pesquisa opcional de áudio. |

Chaves são campos secretos no formulário do Supervisor e não são necessárias para criar e editar projetos básicos. Reinicie o app após alterar opções.

## Recursos e medições

Medições reais no HAOS amd64 em estado ocioso, após a atualização para `1.0.1`:

- Imagem Docker: `1.078.715.831` bytes, aproximadamente `1,08 GB` decimal.
- Memória do app: `115.453.952` bytes, aproximadamente `110 MiB` na amostra registrada; limite informado pelo Supervisor: `8.217.833.472` bytes (aprox. `7,65 GiB`).
- CPU: `0,83%` na amostra pontual; o valor oscila e não representa carga sustentada.
- SSD: cerca de `27,3 GB` livres no último diagnóstico. Este host roda outros apps e serviços que também consomem recursos.
- Custo direto de uso local do app: sem licença do Canvix ou serviço pago obrigatório. Provedores externos de IA/busca são opcionais e podem cobrar separadamente; custos e cotas de GitHub Actions/GHCR dependem do plano e uso da conta.

## Dados e backups

O Supervisor inclui os dados do app em backup frio, parando o container para uma cópia consistente. Foi criado o backup parcial `Canvix 1.0.0 before update`, de `9,22 MB`, somente com o app Canvix, antes do teste de atualização. A atualização `1.0.0 → 1.0.1` manteve os registros e arquivos no PostgreSQL.

Para criar outro backup, use **Configurações → Sistema → Backups** e inclua Canvix. Para restaurar, escolha o backup e restaure o app Canvix com os seus dados; depois confirme o estado e `/api/health`. A restauração não foi executada nesta entrega.

Não remova manualmente `/data/.db-password` nem `postgres/data`. Projetos e mídia compartilham o banco; uploads consomem o espaço da área de dados do app.

## Atualização e rollback

O workflow [Check upstream](https://github.com/jcasallecchio/canvix-ha/actions/workflows/check-upstream.yml) roda diariamente às 06:17 UTC e pode ser executado manualmente. Ele prepara o commit upstream pinado, aplica o patch, executa typecheck, lint, testes, build e smoke test funcional. Mudanças só são promovidas se todos os gates passarem; o workflow incrementa versão patch e publica uma tag versionada. O CI principal também valida o build e a imagem.

O Supervisor descobriu `1.0.1` como atualização e instalou essa versão manualmente. `auto_update` continua desativado: novas versões serão mostradas para instalação sob controle do usuário.

Antes de uma atualização que altere schema, faça backup do app. Selecionar uma imagem antiga não reverte migrations; para rollback compatível, restaure o backup que contém a versão anterior e o banco correspondente. Tags versionadas ficam no GHCR; não use `latest` como referência de rollback.

## Validação registrada

- GitHub Actions no commit `2de462d`: typecheck, lint, `1.747` testes, build Next.js, smoke test de autenticação, criar/ler design, upload/mídia, reinício do container e confirmação dos dados persistidos; publicação da imagem concluída. [Execução](https://github.com/jcasallecchio/canvix-ha/actions/runs/45858732427).
- Execução manual do workflow upstream concluiu com sucesso e não encontrou novo commit upstream.
- Testes de API no HA: cadastro, sessão, logout/login, design com texto e forma, upload PNG de `338` bytes validado por SHA-256, associação da mídia ao projeto e leitura após salvar.
- Reinício do app e atualização Supervisor `1.0.0 → 1.0.1`: `/api/health` respondeu `ok`; conta, design e todos os bytes da mídia permaneceram no PostgreSQL.
- Os dados temporários das contas/projetos de QA e da mídia foram removidos depois dos testes.
- Typecheck, lint, testes e build local upstream: aprovados; detalhes e limitações estão no relatório entregue junto ao projeto.
- 1.0.2: o cookie anônimo passou a respeitar `secure_cookie`, corrigindo uploads de imagens sem login por HTTP na LAN. O patch sobre o upstream fixado passou typecheck, lint e 1745 testes unitários.
- Exportações reais pela interface em navegador headless: PNG 2160×1440 com transparência, SVG com mídia inline, PDF de duas páginas, WebP e PPTX válido.
- Restauração efetiva de backup, Ingress, recursos de IA externos, HTTPS externo e encaminhamento via Cloudflare continuam sem validação.

## Resolução de problemas

- **App reinicia:** consulte o log no Supervisor; PostgreSQL e migrations precisam ficar saudáveis antes do Next.js.
- **Porta 8095 não abre:** confirme app `started`, mapeamento TCP e disponibilidade da porta.
- **Sessão não persiste em HTTP LAN:** confirme `secure_cookie: false`.
- **Recursos opcionais indisponíveis:** configure somente a chave do provedor correspondente; a edição básica continua local.
- **Pouco espaço:** projetos e mídia ficam no banco de `/data`. Faça backup e remova dados pelo próprio Canvix.

## Limitações atuais

- Imagem publicada apenas para amd64; ARM não está configurado.
- Ingress e restauração real de backup não foram validados.
- Exportações de arquivo são geradas no cliente; a suíte cobre os módulos de SVG/PDF e outros formatos, mas o download pelo navegador não foi exercitado nesta instalação.
- O host está em HAOS `18.5.rc1` (staging/unsupported), Core `2026.11.2` e Supervisor `2026.11.1`, não na versão estável baseline do plano.
- Nenhuma alteração foi feita em MariaDB, outros apps, serviços de rede, discos USB, firewall ou Cloudflare.
