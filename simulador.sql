-- Néctar 🐝 — SIMULADOR do estande (simulador/index.html)
-- Cole no Supabase → SQL Editor → Run (só uma vez).
--
-- Tabela SEPARADA das leituras reais: os visitantes (sem login) podem
-- registrar e ver simulações, mas nunca tocam em "estudantes" ou "leituras".

create table if not exists simulacoes (
  id         uuid primary key default gen_random_uuid(),
  nome       text not null check (char_length(nome) between 1 and 40),
  tag        text not null check (char_length(tag) between 4 and 32),
  tipo       text not null check (tipo in ('Entrada', 'Saída')),
  created_at timestamptz not null default now()
);
create index if not exists simulacoes_data_idx on simulacoes (created_at desc);

alter table simulacoes enable row level security;

-- Qualquer visitante pode ver e registrar simulações (não pode editar nem apagar).
create policy "simulador le"     on simulacoes for select to anon, authenticated using (true);
create policy "simulador grava"  on simulacoes for insert to anon, authenticated with check (true);

-- Tempo real: o notebook do estande vê na hora as leituras feitas pelo celular dos visitantes.
alter publication supabase_realtime add table simulacoes;

-- Para limpar tudo depois da feira (rode quando quiser):
-- delete from simulacoes;
