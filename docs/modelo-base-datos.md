# Catálogo local de D3D Chile

PostgreSQL permite exigir integridad entre fichas, categorías y servicios en cada escritura. Supabase aporta un entorno reproducible con migraciones, roles de API y pruebas pgTAP. El [catálogo dinámico](catalogo-dinamico.md) puede leer este modelo en Docker. El origen predeterminado sigue siendo estático.

```mermaid
erDiagram
  product_categories ||--o{ products : agrupa
  products ||--o{ product_services : requiere
  services ||--o{ product_services : participa
```

## Campos y reglas

Las tres entidades editoriales comparten `id` UUID generado, `slug` único y estable por tabla, `name`, `description` y `sort_order` entero no negativo. Ordenar por `sort_order, id` para resolver empates. PostgreSQL asigna `created_at` y `updated_at` al crear y un trigger renueva el segundo al editar. Todas las fechas incluyen zona horaria.

`publication_status` empieza en `draft`. Solo `published` exige y admite `published_at`. Al archivar (`archived`) o volver a borrador hay que limpiar esa fecha en la misma operación. Una fecha futura programa la visibilidad.

| Tabla | Uso |
| --- | --- |
| product_categories | Clasificación editorial. Se impide eliminar una categoría en uso. |
| services | Procesos de fabricación independientes de la clasificación editorial. |
| products | Cada ficha requiere una categoría mediante `category_id`. |
| product_services | La clave primaria compuesta de `product_id` y `service_id` impide duplicados. Al borrar cualquiera de los extremos se eliminan sus enlaces. |

En productos, `price_note` conserva el texto original. `price_from` es un mínimo orientativo entero y no negativo en `currency` (CLP por defecto). Solo el soporte y el organizador tienen cifras, 8.000 y 12.000 CLP respectivamente. Los demás conservan NULL. Ninguno representa un precio final.

`tags` guarda etiquetas ordenadas. `commercial_status` admite Disponible a pedido, Referencial y Sujeto a evaluación, sin afirmar existencias ni controlar la publicación. `visual_key` identifica el visual CSS del contrato actual. `image_path` e `image_alt` quedan vacíos hasta disponer de imágenes autorizadas. `quote_action` solo admite la ruta interna `/cotizar`.

## Semillas y visibilidad

La semilla copia las seis categorías y diez productos de `src/data/catalog.ts` en su orden original. Los primeros tres textos de categoría describen también los tres servicios. Se usan slugs para resolver UUID y se omiten conflictos de clave. Repetir la carga conserva ediciones y agrega enlaces faltantes. Para reproducir exactamente la muestra hay que partir de una base vacía.

Los 13 enlaces incluyen estas inferencias para «Mixto», pendientes de validación comercial según los ejemplos de `printing3d.ts` y `laser.ts`.

| Producto | Servicios propuestos | Motivo |
| --- | --- | --- |
| Llavero personalizado | Impresión 3D y grabado láser | Forma personalizada y nombre |
| Decoración personalizada | Impresión 3D y corte láser | Volumen y corte |
| Kit para emprendimiento | Corte y grabado láser | Exhibidores y placas de marca |

RLS filtra las filas que puede leer cada rol. Se revocan los permisos generales y solo se concede lectura a `anon` y `authenticated`. Categorías y servicios publicados con fecha cumplida son visibles por sí mismos. Así se conserva Corte láser aunque el packaging pertenezca a Emprendimientos. Los productos requieren además una categoría visible. Los enlaces requieren producto y servicio visibles. Ninguna política consulta sus dependientes.

RLS no oculta columnas y los roles privilegiados pueden omitirla. Mantener datos privados fuera de estas tablas. Revisar los ejemplos simulados antes de exponerlos y comparar orden, estados y asociaciones con la fuente activa al integrar la lectura.

## Windows PowerShell

Instalar [Node.js 22 o superior](https://nodejs.org/) y [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows/) con WSL 2 y contenedores Linux. Iniciar Docker Desktop. Desde la raíz ejecutar lo siguiente. La primera llamada a npx descarga la [CLI de Supabase](https://supabase.com/docs/guides/local-development/cli/getting-started) sin modificar las dependencias del proyecto.

```powershell
docker info
npx supabase --version
npx supabase start
npx supabase db reset --local
npx supabase test db --local
npx supabase stop
```

El reset destruye los datos locales del proyecto, aplica las migraciones en orden y carga `supabase/seed.sql`. Usarlo solo con datos desechables. La suite en `supabase/tests/database` espera esa muestra, crea pgTAP si hace falta y revierte los cambios de prueba. No se necesitan credenciales remotas. Evitar compartir la salida de inicio con claves locales.

## Antes de cualquier aplicación remota futura

1. Revisar el SQL y separar las semillas simuladas del despliegue. Verificar destino, roles, políticas existentes y posibles conflictos de nombres.
2. Respaldar esquema, datos, permisos e historial de migraciones en almacenamiento cifrado y restringido. Registrar el punto de recuperación y ensayar la restauración en un entorno aislado.
3. Probar primero en desarrollo separado. Comparar conteos, permisos efectivos y lecturas con ambos roles antes de habilitar tráfico.
4. Ante una exposición, revocar el acceso afectado y mantener la web en datos locales. Corregir con una nueva migración versionada. Si hay pérdida, detener escrituras, restaurar el respaldo en una instancia aislada y reconciliar cambios posteriores antes de reabrir. Nunca usar reset remoto.
