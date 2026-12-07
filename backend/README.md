# API e pipeline de dados

API somente de leitura e pipeline de coleta sobre desastres no Recife e na região metropolitana. A especificação completa está em [`specs/`](../specs/README.md).

## Requisitos

- Node.js 20 ou superior
- PostgreSQL (o projeto usa o Supabase)
- Chave gratuita da API do Gemini, somente para a etapa de extração

## Instalação

```bash
npm install
cp .env.example .env   # preencha o arquivo .env
npm run prisma:generate
npx prisma migrate deploy
npm run db:seed
npm run referencias
```

## Execução

```bash
npm run dev            # API em http://localhost:3001
npm test               # testes das regras de tratamento
npm run spec:verificar # confere regras e testes
```

## Coleta de dados

```bash
npm run defesa-civil:importar        # atendimentos oficiais; pode ser retomada
npm run pipeline -- planejar         # cria as consultas de notícias
npm run pipeline -- diario           # coleta e extrai dentro da cota diária
npm run pipeline -- relatorio        # mostra o funil e os bloqueios
```

As etapas estão descritas em [`specs/04-pipeline.md`](../specs/04-pipeline.md). Os dados brutos e as cópias de segurança ficam em `dados/`, fora do controle de versão.

## Rotas

| Rota | Função |
|---|---|
| `GET /health` | Estado da API |
| `GET /api/noticias` | Lista paginada, com filtros |
| `GET /api/noticias/:id` | Uma notícia |
| `GET /api/tipos-evento` | Tipos de evento |
| `GET /api/municipios` | Municípios do recorte |
| `GET /api/indicadores` | Agregações de notícias e de atendimentos |

## Implantação no Render

O arquivo `render.yaml`, na raiz do repositório, descreve o serviço da API. No Render, escolha **New › Blueprint** e selecione o repositório. O serviço compila e aplica as migrações pendentes com `npm run build:producao`, inicia com `npm run start:producao` e usa `/health` como verificação de saúde. A porta é lida da variável `PORT`, que o próprio Render define.

Variáveis a preencher no painel:

| Variável | Valor |
|---|---|
| `URL_BANCO_DE_DADOS` | URL do pooler de transação do Supabase (porta 6543, com `?pgbouncer=true`), usada pela API |
| `URL_BANCO_DE_DADOS_DIRETA` | URL do pooler de sessão do Supabase (porta 5432), usada pelas migrações |
| `ORIGENS_PERMITIDAS` | Domínio do site no Vercel, como `https://<seu-projeto>.vercel.app` (vários separados por vírgula) |
| `CHAVE_API_GEMINI` | Opcional; só é usada pela coleta, que roda localmente |

### Banco de dados

O banco é um PostgreSQL no Supabase. As duas URLs ficam no painel do projeto, em **Connect › ORM › Prisma**: a `DATABASE_URL` corresponde a `URL_BANCO_DE_DADOS` e a `DIRECT_URL` corresponde a `URL_BANCO_DE_DADOS_DIRETA`. Não use a conexão direta (`db.<ref>.supabase.co`), que só aceita IPv6 e não funciona no plano gratuito do Render. Se a senha tiver caracteres especiais, codifique-os na URL (por exemplo, `@` vira `%40`).

As migrações criam as tabelas, mas não os dados. Depois de `npx prisma migrate deploy`, rode `npm run db:seed`, `npm run referencias` e as etapas de coleta descritas acima.

O `.env` local aponta para o mesmo banco, então a coleta e a importação rodadas na sua máquina gravam direto no Supabase.

No plano gratuito, o serviço hiberna após 15 minutos sem acesso e leva cerca de um minuto para responder à primeira requisição. Para evitar essa espera, o fluxo `.github/workflows/manter-api-acordada.yml` acessa a API a cada 10 minutos. Um único serviço ligado o mês inteiro cabe nas 750 horas mensais do plano gratuito.
