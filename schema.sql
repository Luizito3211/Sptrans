-- SPTrans Eco-Monitor - Schema Supabase/PostgreSQL
-- Execute este script no SQL Editor do Supabase.

create extension if not exists "pgcrypto";

do $$
begin
    if not exists (select 1 from pg_type where typname = 'capacidade_co2_enum') then
        create type capacidade_co2_enum as enum ('Alta', 'Média', 'Baixa');
    end if;

    if not exists (select 1 from pg_type where typname = 'status_saude_enum') then
        create type status_saude_enum as enum ('Excelente', 'Alerta', 'Crítico');
    end if;
end
$$;

create table if not exists terminais_rotas (
    id uuid primary key default gen_random_uuid(),
    nome_local varchar(120) not null unique,
    zona varchar(40) not null,
    created_at timestamptz not null default now()
);

create table if not exists especies_flora (
    id uuid primary key default gen_random_uuid(),
    nome_popular varchar(120) not null,
    nome_cientifico varchar(160) not null unique,
    capacidade_co2 capacidade_co2_enum not null,
    created_at timestamptz not null default now()
);

create table if not exists registro_plantio (
    id uuid primary key default gen_random_uuid(),
    id_local uuid not null references terminais_rotas(id) on delete cascade,
    id_especie uuid not null references especies_flora(id) on delete restrict,
    data_plantio date not null,
    status_saude status_saude_enum not null,
    created_at timestamptz not null default now(),
    constraint uq_registro_plantio unique (id_local, id_especie, data_plantio)
);

create index if not exists idx_terminais_rotas_zona on terminais_rotas(zona);
create index if not exists idx_registro_plantio_status on registro_plantio(status_saude);
create index if not exists idx_registro_plantio_local on registro_plantio(id_local);
create index if not exists idx_registro_plantio_especie on registro_plantio(id_especie);

-- Dados iniciais realistas para teste do protótipo.
insert into terminais_rotas (nome_local, zona)
values
    ('Terminal Lapa', 'Oeste'),
    ('Terminal Sacomã', 'Sudeste'),
    ('Terminal Grajaú', 'Sul'),
    ('Terminal Santana', 'Norte'),
    ('Terminal Bandeira', 'Centro'),
    ('Terminal Santo Amaro', 'Sul'),
    ('Terminal Parque Dom Pedro II', 'Centro'),
    ('Terminal São Mateus', 'Leste'),
    ('Terminal Itaquera', 'Leste'),
    ('Terminal Pirituba', 'Norte'),
    ('Corredor Radial Leste', 'Leste'),
    ('Terminal Cachoeirinha', 'Norte'),
    ('Terminal Pinheiros', 'Oeste'),
    ('Corredor Rebouças', 'Oeste'),
    ('Corredor São Mateus', 'Leste')
on conflict (nome_local) do update
set zona = excluded.zona;

insert into especies_flora (nome_popular, nome_cientifico, capacidade_co2)
values
    ('Ipê Amarelo', 'Handroanthus chrysotrichus', 'Alta'),
    ('Ipê-amarelo', 'Handroanthus albus', 'Alta'),
    ('Pau-brasil', 'Paubrasilia echinata', 'Alta'),
    ('Quaresmeira', 'Pleroma granulosum', 'Média'),
    ('Pitangueira', 'Eugenia uniflora', 'Média'),
    ('Sibipiruna', 'Poincianella pluviosa', 'Alta'),
    ('Manacá da Serra', 'Pleroma mutabile', 'Média'),
    ('Manacá-da-serra', 'Tibouchina mutabilis', 'Média'),
    ('Aroeira-pimenteira', 'Schinus terebinthifolia', 'Alta'),
    ('Pau-ferro', 'Libidibia ferrea', 'Alta'),
    ('Canafístula', 'Peltophorum dubium', 'Alta'),
    ('Jacarandá-mimoso', 'Jacaranda mimosifolia', 'Média'),
    ('Ingá', 'Inga vera', 'Média'),
    ('Araçá', 'Psidium cattleianum', 'Média'),
    ('Cambuci', 'Campomanesia phaea', 'Média'),
    ('Embaúba', 'Cecropia pachystachya', 'Alta')
on conflict (nome_cientifico) do update
set
    nome_popular = excluded.nome_popular,
    capacidade_co2 = excluded.capacidade_co2;

insert into registro_plantio (id_local, id_especie, data_plantio, status_saude)
select tr.id, ef.id, dados.data_plantio::date, dados.status_saude::status_saude_enum
from (
    values
        ('Terminal Lapa', 'Handroanthus chrysotrichus', '2022-02-18', 'Excelente'),
        ('Terminal Lapa', 'Poincianella pluviosa', '2023-05-09', 'Excelente'),
        ('Terminal Lapa', 'Eugenia uniflora', '2024-09-14', 'Alerta'),
        ('Terminal Sacomã', 'Pleroma granulosum', '2022-03-22', 'Excelente'),
        ('Terminal Sacomã', 'Schinus terebinthifolia', '2023-08-11', 'Excelente'),
        ('Terminal Sacomã', 'Campomanesia phaea', '2025-01-29', 'Alerta'),
        ('Terminal Grajaú', 'Libidibia ferrea', '2022-06-07', 'Excelente'),
        ('Terminal Grajaú', 'Peltophorum dubium', '2023-11-20', 'Excelente'),
        ('Terminal Grajaú', 'Inga vera', '2024-04-16', 'Excelente'),
        ('Terminal Grajaú', 'Pleroma mutabile', '2026-02-03', 'Alerta'),
        ('Terminal Santana', 'Jacaranda mimosifolia', '2022-07-12', 'Excelente'),
        ('Terminal Santana', 'Handroanthus chrysotrichus', '2023-02-25', 'Excelente'),
        ('Terminal Santana', 'Eugenia uniflora', '2025-06-06', 'Excelente'),
        ('Terminal Santo Amaro', 'Poincianella pluviosa', '2022-10-19', 'Excelente'),
        ('Terminal Santo Amaro', 'Pleroma granulosum', '2023-06-28', 'Excelente'),
        ('Terminal Santo Amaro', 'Schinus terebinthifolia', '2024-12-04', 'Alerta'),
        ('Terminal Santo Amaro', 'Paubrasilia echinata', '2026-03-17', 'Excelente'),
        ('Terminal Bandeira', 'Pleroma mutabile', '2022-04-08', 'Excelente'),
        ('Terminal Bandeira', 'Campomanesia phaea', '2023-09-13', 'Excelente'),
        ('Terminal Bandeira', 'Cecropia pachystachya', '2024-02-21', 'Crítico'),
        ('Terminal Parque Dom Pedro II', 'Handroanthus chrysotrichus', '2022-08-30', 'Excelente'),
        ('Terminal Parque Dom Pedro II', 'Jacaranda mimosifolia', '2023-12-07', 'Alerta'),
        ('Terminal Parque Dom Pedro II', 'Libidibia ferrea', '2025-04-23', 'Excelente'),
        ('Terminal São Mateus', 'Peltophorum dubium', '2022-01-27', 'Excelente'),
        ('Terminal São Mateus', 'Inga vera', '2023-04-18', 'Excelente'),
        ('Terminal São Mateus', 'Schinus terebinthifolia', '2024-07-02', 'Excelente'),
        ('Terminal São Mateus', 'Psidium cattleianum', '2025-10-15', 'Alerta'),
        ('Terminal Itaquera', 'Poincianella pluviosa', '2022-09-05', 'Excelente'),
        ('Terminal Itaquera', 'Pleroma granulosum', '2023-03-31', 'Excelente'),
        ('Terminal Itaquera', 'Cecropia pachystachya', '2024-11-18', 'Crítico'),
        ('Terminal Pirituba', 'Handroanthus chrysotrichus', '2022-05-24', 'Excelente'),
        ('Terminal Pirituba', 'Eugenia uniflora', '2023-10-10', 'Excelente'),
        ('Terminal Pirituba', 'Pleroma mutabile', '2025-02-26', 'Alerta'),
        ('Terminal Pinheiros', 'Jacaranda mimosifolia', '2022-12-13', 'Excelente'),
        ('Terminal Pinheiros', 'Campomanesia phaea', '2024-03-06', 'Excelente'),
        ('Terminal Pinheiros', 'Paubrasilia echinata', '2026-01-12', 'Excelente'),
        ('Corredor Rebouças', 'Libidibia ferrea', '2022-11-03', 'Excelente'),
        ('Corredor Rebouças', 'Poincianella pluviosa', '2023-07-19', 'Excelente'),
        ('Corredor Rebouças', 'Pleroma granulosum', '2025-08-27', 'Alerta'),
        ('Corredor São Mateus', 'Schinus terebinthifolia', '2022-06-15', 'Excelente'),
        ('Corredor São Mateus', 'Peltophorum dubium', '2023-01-20', 'Excelente'),
        ('Corredor São Mateus', 'Inga vera', '2024-08-09', 'Excelente'),
        ('Corredor Radial Leste', 'Cecropia pachystachya', '2022-03-11', 'Excelente'),
        ('Corredor Radial Leste', 'Psidium cattleianum', '2023-05-26', 'Alerta'),
        ('Corredor Radial Leste', 'Handroanthus chrysotrichus', '2025-11-05', 'Excelente'),
        ('Terminal Cachoeirinha', 'Handroanthus albus', '2024-12-15', 'Excelente')
) as dados(nome_local, nome_cientifico, data_plantio, status_saude)
join terminais_rotas tr on tr.nome_local = dados.nome_local
join especies_flora ef on ef.nome_cientifico = dados.nome_cientifico
on conflict (id_local, id_especie, data_plantio) do update
set status_saude = excluded.status_saude;

-- Solicita ao PostgREST/Supabase a atualização do cache de schema.
notify pgrst, 'reload schema';
