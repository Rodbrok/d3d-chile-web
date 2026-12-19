begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

select has_table('public', t, t || ' existe')
from unnest(array['products','services','product_categories','product_services']) t;
select ok(relrowsecurity, relname || ' tiene RLS')
from pg_class where relnamespace = 'public'::regnamespace
  and relname in ('products','services','product_categories','product_services');

select is((select count(*) from product_categories), 6::bigint, 'categorías');
select is((select count(*) from services), 3::bigint, 'servicios');
select is((select count(*) from products), 10::bigint, 'productos');
select is((select count(*) from product_services), 13::bigint, 'asociaciones');
select is((select array_agg(price_from order by sort_order) from products where price_from is not null),
          array[8000,12000]::bigint[], 'solo importes explícitos');
select is((select array_agg(visual_key order by sort_order) from products p
           where (select count(*) from product_services where product_id = p.id) = 2),
          array['keyring','decoration','kit'], 'mixtos');
select throws_ok('insert into product_services select * from product_services limit 1',
                 '23505', null, 'relación única');
select throws_ok('delete from product_categories where sort_order = 1',
                 '23503', null, 'categoría en uso');
select throws_ok('update products set category_id = gen_random_uuid()', '23503', null, 'FK categoría');
select throws_ok('update product_services set service_id = gen_random_uuid()', '23503', null, 'FK servicio');
select throws_ok('update product_services set product_id = gen_random_uuid()', '23503', null, 'FK producto');
select throws_ok('update products set price_from = -1', '23514', null, 'precio negativo');
select throws_ok('update services set published_at = null', '23514', null, 'publicación sin fecha');
select throws_ok($$update products set commercial_status = 'draft'$$, '23514', null, 'estado comercial');
select throws_ok($$update products set slug = 'igual'$$, '23505', null, 'slug único');

-- Cambios de prueba revertidos al finalizar.
update product_categories set publication_status = 'draft', published_at = null where sort_order = 1;
update services set publication_status = 'archived', published_at = null where sort_order = 3;
update products set publication_status = 'draft', published_at = null where sort_order = 1;
update products set publication_status = 'archived', published_at = null where sort_order = 3;
update products set published_at = now() + interval '1 day' where sort_order = 8;
select ok((select updated_at > created_at from products where sort_order = 1), 'fecha automática');

create function pg_temp.check_reader() returns setof text language plpgsql security invoker as $$
declare
  t text;
  stmt text;
begin
  return next is((select array_agg(sort_order order by sort_order) from product_categories),
                 array[2,3,4,5,6], current_user || ' categorías incluida la vacía');
  return next is((select array_agg(sort_order order by sort_order) from services),
                 array[1,2], current_user || ' servicios');
  return next is((select array_agg(sort_order order by sort_order) from products),
                 array[2,6,7,9,10], current_user || ' productos vigentes con categoría publicada');
  return next is((select array_agg(p.sort_order * 10 + s.sort_order order by p.sort_order, s.sort_order)
                  from product_services ps
                  left join products p on p.id = ps.product_id
                  left join services s on s.id = ps.service_id),
                 array[21,72,91,92,102], current_user || ' enlaces sin extremos ocultos');

  foreach t in array array['products','services','product_categories','product_services'] loop
    foreach stmt in array array[
      format('insert into public.%I default values', t),
      format('update public.%I set %I = default where false', t,
             case when t = 'product_services' then 'product_id' else 'name' end),
      format('delete from public.%I where false', t)
    ] loop
      return next throws_ok(stmt, '42501', null, current_user || ' sin permiso para ' || stmt);
    end loop;
  end loop;
end;
$$;

set local role anon;
select * from pg_temp.check_reader();
reset role;
set local role authenticated;
select * from pg_temp.check_reader();
reset role;
select * from finish();
rollback;
