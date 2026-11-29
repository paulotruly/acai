-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Sentimento" AS ENUM ('POSITIVO', 'NEGATIVO', 'NEUTRO', 'MISTO');

-- CreateEnum
CREATE TYPE "OrigemNoticia" AS ENUM ('LEGADO', 'COLETA');

-- CreateEnum
CREATE TYPE "EstadoExecucao" AS ENUM ('PENDENTE', 'CONCLUIDA', 'SATURADA', 'FALHOU');

-- CreateEnum
CREATE TYPE "EstadoCandidato" AS ENUM ('DESCOBERTO', 'DESCARTADO_TITULO', 'URL_RESOLVIDA', 'FALHA_DECODIFICACAO', 'DUPLICADO_URL', 'BLOQUEADO', 'SEM_TEXTO', 'FORA_TERRITORIO', 'AGUARDANDO_LLM', 'EXTRAIDO', 'IRRELEVANTE', 'FALHA_LLM');

-- CreateTable
CREATE TABLE "Usuario" (
    "id" SERIAL NOT NULL,
    "email" TEXT NOT NULL,
    "nome" TEXT,
    "senha" TEXT NOT NULL,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizadoEm" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Usuario_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TipoEvento" (
    "id" SERIAL NOT NULL,
    "nome" TEXT NOT NULL,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizadoEm" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "TipoEvento_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Noticia" (
    "id" SERIAL NOT NULL,
    "titulo" VARCHAR(500),
    "dataPublicacao" DATE,
    "dataEvento" DATE,
    "fonte" TEXT NOT NULL,
    "url" VARCHAR(700) NOT NULL,
    "textoCompleto" TEXT NOT NULL,
    "origem" "OrigemNoticia" NOT NULL DEFAULT 'COLETA',
    "candidatoId" INTEGER,
    "duplicadaDeId" INTEGER,
    "hashTexto" CHAR(64),
    "tipoEventoId" INTEGER,
    "localizacaoTexto" TEXT,
    "bairroTexto" TEXT,
    "ruaOuPontoDeReferencia" TEXT,
    "pessoasAfetadas" TEXT,
    "danoMaterial" TEXT,
    "problemaInfraestrutura" TEXT,
    "depoimentoMorador" TEXT,
    "depoimentoInstituicao" TEXT,
    "sentimento" "Sentimento",
    "temas" JSONB,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizadoEm" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Noticia_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Municipio" (
    "id" SERIAL NOT NULL,
    "codigoIbge" INTEGER NOT NULL,
    "nome" TEXT NOT NULL,

    CONSTRAINT "Municipio_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Bairro" (
    "id" SERIAL NOT NULL,
    "municipioId" INTEGER NOT NULL,
    "nome" TEXT NOT NULL,
    "nomeNormalizado" TEXT NOT NULL,

    CONSTRAINT "Bairro_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "NoticiaLocal" (
    "id" SERIAL NOT NULL,
    "noticiaId" INTEGER NOT NULL,
    "municipioId" INTEGER NOT NULL,
    "bairroId" INTEGER,
    "textoOriginal" VARCHAR(255),

    CONSTRAINT "NoticiaLocal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ArtefatoBruto" (
    "id" SERIAL NOT NULL,
    "tipo" TEXT NOT NULL,
    "urlOrigem" VARCHAR(1000) NOT NULL,
    "caminho" VARCHAR(500) NOT NULL,
    "sha256" CHAR(64) NOT NULL,
    "httpStatus" INTEGER,
    "contentType" TEXT,
    "coletadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ArtefatoBruto_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExecucaoColeta" (
    "id" SERIAL NOT NULL,
    "chave" VARCHAR(255) NOT NULL,
    "conector" TEXT NOT NULL,
    "consulta" TEXT NOT NULL,
    "janelaInicio" DATE,
    "janelaFim" DATE,
    "estado" "EstadoExecucao" NOT NULL DEFAULT 'PENDENTE',
    "itensRetornados" INTEGER,
    "erro" TEXT,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizadoEm" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ExecucaoColeta_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Candidato" (
    "id" SERIAL NOT NULL,
    "chave" CHAR(64) NOT NULL,
    "urlDescoberta" TEXT NOT NULL,
    "urlCanonica" VARCHAR(700),
    "titulo" VARCHAR(500),
    "fonteDescoberta" TEXT,
    "publicadoEm" TIMESTAMP(3),
    "execucaoId" INTEGER,
    "estado" "EstadoCandidato" NOT NULL DEFAULT 'DESCOBERTO',
    "motivo" TEXT,
    "tentativas" INTEGER NOT NULL DEFAULT 0,
    "ordemFila" BIGINT NOT NULL,
    "textoTratado" TEXT,
    "hashTexto" CHAR(64),
    "tituloPagina" VARCHAR(500),
    "dataPublicacao" DATE,
    "artefatoId" INTEGER,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "atualizadoEm" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Candidato_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExtracaoLlm" (
    "id" SERIAL NOT NULL,
    "candidatoId" INTEGER NOT NULL,
    "modelo" TEXT NOT NULL,
    "versaoPrompt" TEXT NOT NULL,
    "respostaBruta" JSONB,
    "sucesso" BOOLEAN NOT NULL,
    "erro" TEXT,
    "criadoEm" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ExtracaoLlm_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RecursoDefesaCivil" (
    "id" SERIAL NOT NULL,
    "ckanId" TEXT NOT NULL,
    "conjunto" TEXT NOT NULL,
    "ano" INTEGER NOT NULL,
    "licenca" TEXT NOT NULL,
    "ultimaModificacao" TIMESTAMP(3) NOT NULL,
    "totalDeclarado" INTEGER,
    "totalImportado" INTEGER NOT NULL DEFAULT 0,
    "concluido" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "RecursoDefesaCivil_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AtendimentoDefesaCivil" (
    "id" SERIAL NOT NULL,
    "recursoId" INTEGER NOT NULL,
    "idOrigem" INTEGER NOT NULL,
    "regional" TEXT,
    "ano" INTEGER,
    "dataSolicitacao" DATE,
    "ocorrencia" VARCHAR(255),
    "solicitacao" VARCHAR(255),
    "categoria" TEXT,
    "tipoEventoId" INTEGER,
    "colunasDeslocadas" BOOLEAN NOT NULL DEFAULT false,
    "hashLinha" CHAR(64) NOT NULL,
    "bairroOriginal" TEXT,
    "bairroId" INTEGER,
    "grauRisco" TEXT,
    "dataAcao" DATE,
    "tipoAcao" VARCHAR(255),
    "quantidade" DOUBLE PRECISION,
    "altura" DOUBLE PRECISION,
    "largura" DOUBLE PRECISION,
    "areaM2" DOUBLE PRECISION,
    "alertas" JSONB,

    CONSTRAINT "AtendimentoDefesaCivil_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Usuario_email_key" ON "Usuario"("email");

-- CreateIndex
CREATE UNIQUE INDEX "TipoEvento_nome_key" ON "TipoEvento"("nome");

-- CreateIndex
CREATE UNIQUE INDEX "Noticia_url_key" ON "Noticia"("url");

-- CreateIndex
CREATE UNIQUE INDEX "Noticia_candidatoId_key" ON "Noticia"("candidatoId");

-- CreateIndex
CREATE INDEX "Noticia_dataPublicacao_idx" ON "Noticia"("dataPublicacao");

-- CreateIndex
CREATE INDEX "Noticia_tipoEventoId_dataPublicacao_idx" ON "Noticia"("tipoEventoId", "dataPublicacao");

-- CreateIndex
CREATE INDEX "Noticia_hashTexto_idx" ON "Noticia"("hashTexto");

-- CreateIndex
CREATE UNIQUE INDEX "Municipio_codigoIbge_key" ON "Municipio"("codigoIbge");

-- CreateIndex
CREATE UNIQUE INDEX "Municipio_nome_key" ON "Municipio"("nome");

-- CreateIndex
CREATE UNIQUE INDEX "Bairro_municipioId_nomeNormalizado_key" ON "Bairro"("municipioId", "nomeNormalizado");

-- CreateIndex
CREATE INDEX "NoticiaLocal_noticiaId_idx" ON "NoticiaLocal"("noticiaId");

-- CreateIndex
CREATE INDEX "NoticiaLocal_municipioId_idx" ON "NoticiaLocal"("municipioId");

-- CreateIndex
CREATE INDEX "NoticiaLocal_bairroId_idx" ON "NoticiaLocal"("bairroId");

-- CreateIndex
CREATE UNIQUE INDEX "ExecucaoColeta_chave_key" ON "ExecucaoColeta"("chave");

-- CreateIndex
CREATE INDEX "ExecucaoColeta_estado_idx" ON "ExecucaoColeta"("estado");

-- CreateIndex
CREATE UNIQUE INDEX "Candidato_chave_key" ON "Candidato"("chave");

-- CreateIndex
CREATE UNIQUE INDEX "Candidato_urlCanonica_key" ON "Candidato"("urlCanonica");

-- CreateIndex
CREATE INDEX "Candidato_estado_ordemFila_idx" ON "Candidato"("estado", "ordemFila");

-- CreateIndex
CREATE INDEX "ExtracaoLlm_criadoEm_idx" ON "ExtracaoLlm"("criadoEm");

-- CreateIndex
CREATE INDEX "ExtracaoLlm_candidatoId_idx" ON "ExtracaoLlm"("candidatoId");

-- CreateIndex
CREATE UNIQUE INDEX "RecursoDefesaCivil_ckanId_key" ON "RecursoDefesaCivil"("ckanId");

-- CreateIndex
CREATE INDEX "AtendimentoDefesaCivil_dataSolicitacao_bairroId_idx" ON "AtendimentoDefesaCivil"("dataSolicitacao", "bairroId");

-- CreateIndex
CREATE INDEX "AtendimentoDefesaCivil_categoria_idx" ON "AtendimentoDefesaCivil"("categoria");

-- CreateIndex
CREATE INDEX "AtendimentoDefesaCivil_tipoEventoId_dataSolicitacao_idx" ON "AtendimentoDefesaCivil"("tipoEventoId", "dataSolicitacao");

-- CreateIndex
CREATE INDEX "AtendimentoDefesaCivil_hashLinha_idx" ON "AtendimentoDefesaCivil"("hashLinha");

-- CreateIndex
CREATE INDEX "AtendimentoDefesaCivil_bairroId_idx" ON "AtendimentoDefesaCivil"("bairroId");

-- CreateIndex
CREATE UNIQUE INDEX "AtendimentoDefesaCivil_recursoId_idOrigem_key" ON "AtendimentoDefesaCivil"("recursoId", "idOrigem");

-- AddForeignKey
ALTER TABLE "Noticia" ADD CONSTRAINT "Noticia_candidatoId_fkey" FOREIGN KEY ("candidatoId") REFERENCES "Candidato"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Noticia" ADD CONSTRAINT "Noticia_duplicadaDeId_fkey" FOREIGN KEY ("duplicadaDeId") REFERENCES "Noticia"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Noticia" ADD CONSTRAINT "Noticia_tipoEventoId_fkey" FOREIGN KEY ("tipoEventoId") REFERENCES "TipoEvento"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Bairro" ADD CONSTRAINT "Bairro_municipioId_fkey" FOREIGN KEY ("municipioId") REFERENCES "Municipio"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "NoticiaLocal" ADD CONSTRAINT "NoticiaLocal_noticiaId_fkey" FOREIGN KEY ("noticiaId") REFERENCES "Noticia"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "NoticiaLocal" ADD CONSTRAINT "NoticiaLocal_municipioId_fkey" FOREIGN KEY ("municipioId") REFERENCES "Municipio"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "NoticiaLocal" ADD CONSTRAINT "NoticiaLocal_bairroId_fkey" FOREIGN KEY ("bairroId") REFERENCES "Bairro"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Candidato" ADD CONSTRAINT "Candidato_execucaoId_fkey" FOREIGN KEY ("execucaoId") REFERENCES "ExecucaoColeta"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExtracaoLlm" ADD CONSTRAINT "ExtracaoLlm_candidatoId_fkey" FOREIGN KEY ("candidatoId") REFERENCES "Candidato"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AtendimentoDefesaCivil" ADD CONSTRAINT "AtendimentoDefesaCivil_recursoId_fkey" FOREIGN KEY ("recursoId") REFERENCES "RecursoDefesaCivil"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AtendimentoDefesaCivil" ADD CONSTRAINT "AtendimentoDefesaCivil_tipoEventoId_fkey" FOREIGN KEY ("tipoEventoId") REFERENCES "TipoEvento"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AtendimentoDefesaCivil" ADD CONSTRAINT "AtendimentoDefesaCivil_bairroId_fkey" FOREIGN KEY ("bairroId") REFERENCES "Bairro"("id") ON DELETE SET NULL ON UPDATE CASCADE;
