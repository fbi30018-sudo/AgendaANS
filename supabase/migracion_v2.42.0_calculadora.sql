-- ════════════════════════════════════════════════════════════════════
--  AgendaANS v2.42.0 — Calculadora de descuentos (solo administrador)
--  Ejecutar UNA vez en Supabase → SQL Editor. Es seguro re-ejecutarlo.
--  No modifica datos existentes.
--
--  Qué crea:
--   • calculadora_descuentos → una fila por clave:
--       'config'           → porcentajes de asociados/OPS y el contrato de
--                            cada anestesiólogo (FAB %, régimen, seg. social)
--       'periodo:AAAA-MM'  → facturación bruta y préstamos de ese mes
--   • Solo el administrador (public.es_admin()) puede leer o escribir.
--     Ni los anestesiólogos ni el visualizador administrativo ven estos datos.
-- ════════════════════════════════════════════════════════════════════

create table if not exists public.calculadora_descuentos (
  clave       text primary key,
  datos       jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now(),
  updated_by  uuid references public.perfiles(id) on delete set null
);

alter table public.calculadora_descuentos enable row level security;

drop policy if exists calc_admin_todo on public.calculadora_descuentos;
create policy calc_admin_todo on public.calculadora_descuentos
  for all to authenticated using (public.es_admin()) with check (public.es_admin());

revoke all on public.calculadora_descuentos from anon;
grant select, insert, update, delete on public.calculadora_descuentos to authenticated;
