# 🍽️ Ifood - Otimizador Autônomo de Promoções Diárias

> **Agente autônomo de inteligência comercial e precificação para restaurantes e delivery.** Analisa o fechamento de vendas do dia anterior, detecta riscos de perda de insumos perecíveis e ociosidade de estoque, e recomenda ações promocionais com preservação de margem de contribuição, entregando relatórios diários via Telegram.

---

## 📌 Arquivos do Projeto

Para reproduzir este projeto em seu próprio ambiente, utilize os arquivos estruturados nesta pasta:

* 📄 **[workflow.json](./workflow.json):** Fluxo exportado do n8n contendo o agendador, a chamada ao agente e a integração com o Telegram.
* 🗄️ **[schema.sql](./schema.sql):** Script SQL completo com DDL da tabela, políticas de segurança **Row Level Security (RLS)** e massa de dados de teste.

---

## 🎯 Problema de Negócio

No setor de alimentação e delivery, dois problemas corroem diretamente o lucro dos lojistas:
1. **Desperdício de insumos nobres:** Ingredientes de alto valor e perecibilidade (ex: frutos do mar, carnes nobres) que descongelam e expiram se não houver escoamento rápido.
2. **Promoções destrutivas:** Dar descontos arbitrários em produtos que já possuem margem reduzida ou que não resolvem o gargalo operacional do dia.

Esta solução resolve o gargalo automatizando a análise diária às **09:00 da manhã** (antes da abertura do almoço), permitindo que o gestor tome decisões baseadas em margem real calculada e volume histórico.

---

## 🏗️ Arquitetura da Solução

O fluxo opera de forma autônoma sem necessidade de intervenção humana para extração ou processamento:

```text
[ Schedule Trigger ] ──( 09:00 AM )──> [ AI Agent (Gemini 3.5 Flash Lite) ]
                                              │
                                              ▼ (Tool: Postgres Query)
                                     [ Supabase / PostgreSQL ]
                                       - Conexão: Session Pooler (IPv4)
                                       - Blindagem: Row Level Security (RLS)
                                              │
                                              ▼ (Análise de Margem & Risco)
                                     [ Telegram Bot (Mensagem Direta) ]
                                       - Notificação proativa com Data Dinâmica
```

### Componentes Técnicos:
* **Orquestrador:** [n8n](https://n8n.io/) rodando localmente/Docker com arquitetura baseada em nós.
* **Modelo de IA:** Google Gemini 3.5 Flash Lite integrado como agente autônomo com uso de ferramentas (*Tool Calling*).
* **Camada de Dados:** PostgreSQL hospedado no [Supabase](https://supabase.com/).
* **Canal de Entrega:** Telegram Bot API para notificações push proativas sem custo de mensageria.

---

## ⚙️ Decisões de Engenharia e Boas Práticas

1. **Prevenção de Alucinação Financeira:** O prompt do sistema proíbe o modelo de recalcular valores matemáticos brutos da sua cabeça. O agente consome estritamente métricas agregadas e auditadas pré-calculadas pelo banco de dados (`margem_percentual`, `unidades_vendidas_ontem`, `media_historica`).
2. **Governança de Dados com RLS (Row Level Security):** A tabela `relatorio_vendas_diarias` possui RLS ativado no Supabase, impedindo consultas indevidas via API REST anônima e restringindo a leitura estritamente a identidades autorizadas de backend.
3. **Resolução de Rede (IPv4 Session Pooler):** Para garantir compatibilidade com ambientes conteinerizados em Docker (que operam nativamente em IPv4), a comunicação utiliza o **Session Pooler** do Supabase na porta `5432`/`6543`, evitando falhas de resolução DNS em instâncias diretas IPv6.
4. **Comunicação Segura (SSL/TLS):** Canal criptografado de ponta a ponta validado com certificado raiz de autoridade certificadora (CA) do banco.

---

## 📱 Exemplo Real de Saída Entregue no Telegram

```text
📅 Relatório do Almoço - 26/11/2026

- 🎯 Prato Recomendado: Risoto de Camarão Especial
- 📊 Diagnóstico do Dia Anterior: Venda de apenas 3 unidades ontem (muito abaixo da média histórica de 18), com estoque em situação crítica e 25 porções descongeladas com risco de perda em 48h.
- 💡 Ação Promocional Sugerida: Criação de combo no almoço com desconto de 15% a 20% ou oferta relâmpago para escoamento rápido do lote crítico.
- 💰 Justificativa de Margem: O prato possui preço de venda de R$ 62,00, custo de R$ 28,00 e margem percentual de 54,84%. Aplicar uma promoção controlada evita o descarte total dos insumos (perda de R$ 28,00 por porção) e garante a recuperação do custo de produção com margem de contribuição positiva.
```

---

## 🚀 Como Executar este Projeto

### 1. Configurar o Banco no Supabase
1. Crie um projeto no Supabase.
2. Acesse o **SQL Editor** e execute o script contido em **[schema.sql](./schema.sql)**.
3. Obtenha as credenciais de conexão em **Connect ➔ Direct ➔ Session pooler**.

### 2. Configurar o Bot no Telegram
1. Crie um bot no Telegram falando com o `@BotFather` e salve o seu **Bot Token**.
2. Obtenha o seu ID de usuário falando com o `@userinfobot`.

### 3. Importar o Fluxo no n8n
1. No n8n, crie um novo fluxo e selecione **Import from File**.
2. Carregue o arquivo **[workflow.json](./workflow.json)**.
3. Vincule as credenciais:
   * **Postgres:** Preencha os dados do Session Pooler do Supabase.
   * **Google Gemini:** Insira a sua API Key do Google AI Studio.
   * **Telegram:** Insira o Token do Bot e defina o seu Chat ID.
4. Ative o workflow para execução diária.
