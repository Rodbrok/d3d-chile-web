create table public.product_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (btrim(name) <> ''),
  description text not null check (btrim(description) <> ''),
  sort_order integer not null default 0 check (sort_order >= 0),
  publication_status text not null default 'draft'
    check (publication_status in ('draft', 'published', 'archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((publication_status = 'published') = (published_at is not null))
);

create table public.services (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (btrim(name) <> ''),
  description text not null check (btrim(description) <> ''),
  sort_order integer not null default 0 check (sort_order >= 0),
  publication_status text not null default 'draft'
    check (publication_status in ('draft', 'published', 'archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((publication_status = 'published') = (published_at is not null))
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (btrim(name) <> ''),
  description text not null check (btrim(description) <> ''),
  category_id uuid not null references public.product_categories on delete restrict,
  price_note text not null check (btrim(price_note) <> ''),
  price_from bigint check (price_from >= 0),
  currency text not null default 'CLP' check (currency ~ '^[A-Z]{3}$'),
  tags text[] not null default '{}',
  commercial_status text not null check (commercial_status in
    ('Disponible a pedido', 'Referencial', 'Sujeto a evaluación')),
  visual_key text not null check (visual_key in
    ('figure','keyring','sign','support','organizer','plate','packaging','prototype','decoration','kit')),
  image_path text,
  image_alt text,
  quote_action text not null check (quote_action = '/cotizar'),
  sort_order integer not null default 0 check (sort_order >= 0),
  publication_status text not null default 'draft'
    check (publication_status in ('draft', 'published', 'archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((publication_status = 'published') = (published_at is not null))
);

create table public.product_services (
  product_id uuid references public.products on delete cascade,
  service_id uuid references public.services on delete cascade,
  primary key (product_id, service_id)
);

create index product_services_service_idx on public.product_services (service_id, product_id);
create index products_category_idx on public.products (category_id, sort_order);
create index products_published_idx on public.products (sort_order, id)
  where publication_status = 'published';

create function public.catalog_set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  return new;
end;
$$;

revoke execute on function public.catalog_set_updated_at() from public, anon, authenticated;
create trigger set_updated_at before update on public.product_categories
  for each row execute function public.catalog_set_updated_at();
create trigger set_updated_at before update on public.services
  for each row execute function public.catalog_set_updated_at();
create trigger set_updated_at before update on public.products
  for each row execute function public.catalog_set_updated_at();

alter table public.product_categories enable row level security;
alter table public.services enable row level security;
alter table public.products enable row level security;
alter table public.product_services enable row level security;

revoke all on public.product_categories, public.services, public.products, public.product_services
  from public, anon, authenticated;
grant usage on schema public to anon, authenticated;
grant select on public.product_categories, public.services, public.products, public.product_services
  to anon, authenticated;

-- Las subconsultas también aplican las políticas del lector.
create policy published_product_categories on public.product_categories
  for select to anon, authenticated
  using (publication_status = 'published' and published_at <= now());

create policy published_services on public.services
  for select to anon, authenticated
  using (publication_status = 'published' and published_at <= now());

create policy published_products on public.products
  for select to anon, authenticated
  using (publication_status = 'published' and published_at <= now()
    and exists (select 1 from public.product_categories c where c.id = products.category_id));

create policy visible_links on public.product_services
  for select to anon, authenticated using (
    exists (select 1 from public.products p where p.id = product_services.product_id)
    and exists (select 1 from public.services s where s.id = product_services.service_id)
  );
