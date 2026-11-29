import "dotenv/config";
import { defineConfig, env } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
    seed: "tsx prisma/seed.ts",
  },
  datasource: {
    // As migrações usam a conexão de sessão: o pooler de transação (pgbouncer) não suporta DDL com segurança
    url: env("URL_BANCO_DE_DADOS_DIRETA"),
  },
});
