-- 1. Criação da tabela de fechamento diário
create table if not exists relatorio_vendas_diarias (
  id uuid primary key default gen_random_uuid(),
  data_relatorio date not null default current_date,
  nome_prato text not null,
  custo_producao numeric(10,2) not null check (custo_producao >= 0),
  preco_venda numeric(10,2) not null check (preco_venda >= 0),
  margem_percentual numeric(5,2) not null,
  unidades_vendidas_ontem integer not null check (unidades_vendidas_ontem >= 0),
  media_historica integer not null check (media_historica >= 0),
  situacao_estoque text not null,
  alerta_risco text,
  created_at timestamp with time zone default now()
);

-- 2. Ativar Row Level Security (RLS)
alter table relatorio_vendas_diarias enable row level security;

-- 3. Blindagem contra vazamento de chave anon (API pública)
-- Revoga qualquer permissão de inserção, alteração ou exclusão para usuários não logados
revoke insert, update, delete, truncate on table relatorio_vendas_diarias from anon;

-- 4. Política: apenas usuários autenticados podem ler os dados via API
-- (A role 'anon' continua com zero acesso)
create policy "Permitir leitura apenas para usuarios autenticados"
on relatorio_vendas_diarias
for select
to authenticated
using (true);

-- 5. Carga inicial controlada dos dados de teste
insert into relatorio_vendas_diarias 
(data_relatorio, nome_prato, custo_producao, preco_venda, margem_percentual, unidades_vendidas_ontem, media_historica, situacao_estoque, alerta_risco)
values
(current_date - interval '1 day', 'Smash Burger Tradicional', 12.00, 28.00, 57.14, 42, 40, 'Normal', null),
(current_date - interval '1 day', 'Risoto de Camarão Especial', 28.00, 62.00, 54.84, 3, 18, 'Crítico', '25 porções descongeladas com risco de perda em 48h'),
(current_date - interval '1 day', 'Pizza Calabresa Família', 18.00, 45.00, 60.00, 35, 30, 'Normal', null),
(current_date - interval '1 day', 'Batata Rústica com Alecrim', 5.00, 22.00, 77.27, 8, 25, 'Alto', 'Estoque parado com margem excelente');
