insert into public.product_categories (slug, name, description, sort_order, publication_status, published_at)
values
  ('impresion-3d', 'Impresión 3D', 'Piezas, figuras y objetos capa por capa.', 1, 'published', now()),
  ('corte-laser', 'Corte láser', 'Formas precisas para productos y series.', 2, 'published', now()),
  ('grabado-laser', 'Grabado láser', 'Textos, marcas y detalles permanentes.', 3, 'published', now()),
  ('regalos-personalizados', 'Regalos personalizados', 'Objetos únicos para momentos especiales.', 4, 'published', now()),
  ('emprendimientos', 'Emprendimientos', 'Productos y apoyos para pequeñas marcas.', 5, 'published', now()),
  ('prototipos', 'Prototipos', 'Modelos para evaluar forma y funcionamiento.', 6, 'published', now())
on conflict (slug) do nothing;

insert into public.services (slug, name, description, sort_order, publication_status, published_at)
values
  ('impresion-3d', 'Impresión 3D', 'Piezas, figuras y objetos capa por capa.', 1, 'published', now()),
  ('corte-laser', 'Corte láser', 'Formas precisas para productos y series.', 2, 'published', now()),
  ('grabado-laser', 'Grabado láser', 'Textos, marcas y detalles permanentes.', 3, 'published', now())
on conflict (slug) do nothing;

insert into public.products (
  slug, category_id, name, description, price_note, price_from, tags,
  commercial_status, visual_key, quote_action, sort_order, publication_status, published_at
)
values
  ('figura-personalizada-3d', (select id from public.product_categories where slug = 'regalos-personalizados'),
   'Figura personalizada 3D', 'Figura decorativa modelada y fabricada según una referencia acordada.',
   'Desde cotización', null, array['Personalizado', 'Pieza única'], 'Disponible a pedido', 'figure', '/cotizar', 1, 'published', now()),
  ('llavero-personalizado', (select id from public.product_categories where slug = 'emprendimientos'),
   'Llavero personalizado', 'Llavero con nombre, forma o identidad de marca para unidades y series.',
   'Valor según cantidad', null, array['Series', 'Marca'], 'Disponible a pedido', 'keyring', '/cotizar', 2, 'published', now()),
  ('letrero-grabado-en-madera', (select id from public.product_categories where slug = 'grabado-laser'),
   'Letrero grabado en madera', 'Letrero decorativo o comercial con texto y gráfica de alta definición.',
   'Desde cotización', null, array['Madera', 'Decoración'], 'Referencial', 'sign', '/cotizar', 3, 'published', now()),
  ('soporte-funcional-impreso', (select id from public.product_categories where slug = 'impresion-3d'),
   'Soporte funcional impreso', 'Soporte adaptado a medidas y condiciones de uso específicas.',
   'Desde $8.000', 8000::bigint, array['Funcional', 'A medida'], 'Sujeto a evaluación', 'support', '/cotizar', 4, 'published', now()),
  ('organizador-de-escritorio', (select id from public.product_categories where slug = 'impresion-3d'),
   'Organizador de escritorio', 'Sistema modular para ordenar herramientas, accesorios o artículos de oficina.',
   'Desde $12.000', 12000::bigint, array['Modular', 'Utilitario'], 'Disponible a pedido', 'organizer', '/cotizar', 5, 'published', now()),
  ('placa-con-logo-grabado', (select id from public.product_categories where slug = 'grabado-laser'),
   'Placa con logo grabado', 'Placa de identificación con logo, texto y formato personalizado.',
   'Desde cotización', null, array['Corporativo', 'Identidad'], 'Disponible a pedido', 'plate', '/cotizar', 6, 'published', now()),
  ('packaging-cortado-laser', (select id from public.product_categories where slug = 'emprendimientos'),
   'Packaging cortado láser', 'Propuesta de empaque rígido para presentación de productos especiales.',
   'Valor según cantidad', null, array['Packaging', 'Series'], 'Sujeto a evaluación', 'packaging', '/cotizar', 7, 'published', now()),
  ('prototipo-tecnico', (select id from public.product_categories where slug = 'prototipos'),
   'Prototipo técnico', 'Modelo físico para revisar dimensiones, ensambles y ajustes antes de producir.',
   'Desde cotización', null, array['Validación', 'Técnico'], 'Sujeto a evaluación', 'prototype', '/cotizar', 8, 'published', now()),
  ('decoracion-personalizada', (select id from public.product_categories where slug = 'regalos-personalizados'),
   'Decoración personalizada', 'Composición decorativa que combina volumen, corte y detalles personalizados.',
   'Desde cotización', null, array['Hogar', 'Diseño'], 'Referencial', 'decoration', '/cotizar', 9, 'published', now()),
  ('kit-para-emprendimiento', (select id from public.product_categories where slug = 'emprendimientos'),
   'Kit para emprendimiento', 'Conjunto coordinado de exhibidores, placas y elementos con identidad de marca.',
   'Desde cotización', null, array['Marca', 'Solución integral'], 'Referencial', 'kit', '/cotizar', 10, 'published', now())
on conflict (slug) do nothing;

insert into public.product_services (product_id, service_id)
select p.id, s.id
from (values
  ('figura-personalizada-3d', 'impresion-3d'),
  ('llavero-personalizado', 'impresion-3d'),
  ('llavero-personalizado', 'grabado-laser'),
  ('letrero-grabado-en-madera', 'grabado-laser'),
  ('soporte-funcional-impreso', 'impresion-3d'),
  ('organizador-de-escritorio', 'impresion-3d'),
  ('placa-con-logo-grabado', 'grabado-laser'),
  ('packaging-cortado-laser', 'corte-laser'),
  ('prototipo-tecnico', 'impresion-3d'),
  ('decoracion-personalizada', 'impresion-3d'),
  ('decoracion-personalizada', 'corte-laser'),
  ('kit-para-emprendimiento', 'corte-laser'),
  ('kit-para-emprendimiento', 'grabado-laser')
) as links(product_slug, service_slug)
join public.products p on p.slug = links.product_slug
join public.services s on s.slug = links.service_slug
on conflict (product_id, service_id) do nothing;
