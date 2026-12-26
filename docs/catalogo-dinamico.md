# Catálogo dinámico local

La ruta `/catalogo` conserva el diseño y los textos editoriales de `src/data/catalog.ts`. Solo cambian las categorías, las fichas y el contador. En ambos modos, el componente de servidor espera una solicitud con `connection()` de Next.js 16.5. Así se puede compilar sin Docker y elegir el origen al iniciar el servidor.

| Variable de servidor | Uso |
| --- | --- |
| D3D_CATALOG_SOURCE | Ausente o `static` lee el archivo local sin solicitudes. `supabase-local` activa el SDK. Otros valores producen un error público. |
| D3D_CATALOG_SUPABASE_URL | Solo se acepta `http://127.0.0.1:54321`, con barra final opcional. Se bloquean redirecciones. |
| D3D_CATALOG_SUPABASE_PUBLISHABLE_KEY | Clave publicable del entorno Docker. El servidor comprueba el formato y la API verifica la clave. |

El selector en `src/features/catalog/server.ts` está protegido por `server-only`. La lectura en `read.ts` ignora las variables NEXT_PUBLIC del cliente HTTPS remoto. No usa sesiones ni credenciales privilegiadas.

## Probar en Windows PowerShell

Inicia Docker Desktop con WSL 2 y contenedores Linux. Usa Node.js 24 y abre PowerShell en la raíz del repositorio.

```powershell
npm ci
docker info
npx supabase@3.7.0 start
npx supabase@3.7.0 status
npx supabase@3.7.0 test db --local
```

El primer inicio carga las migraciones y semillas. Para instalaciones existentes consulta el [modelo local](modelo-base-datos.md) antes de reinicializar datos. Mantén privada la salida de la CLI. Copia únicamente la clave Publishable local que empieza por `sb_publishable_`. En la misma terminal de PowerShell 7 ejecuta lo siguiente. Pega la clave cuando se solicite para que no quede en el historial de comandos.

```powershell
$env:D3D_CATALOG_SOURCE = 'supabase-local'
$env:D3D_CATALOG_SUPABASE_URL = 'http://127.0.0.1:54321'
$env:D3D_CATALOG_SUPABASE_PUBLISHABLE_KEY = Read-Host 'Clave publicable local' -MaskInput
npm run dev
```

Abre http://localhost:3000/catalogo. La muestra inicial tiene seis categorías, diez fichas, tres servicios y trece enlaces. Compara el orden, los precios y las tres fichas mixtas con el modo estático. En una copia local desechable, edita una descripción en Studio local y recarga. Comprueba también que los borradores quedan ocultos y restaura la muestra. Las pruebas con HTTP simulado se ejecutan con `node --test tests/catalog.mjs` sin Docker.

Para volver al catálogo estático, detén Next.js con Ctrl+C y reinicia en la misma terminal.

```powershell
$env:D3D_CATALOG_SOURCE = 'static'
Remove-Item Env:D3D_CATALOG_SUPABASE_PUBLISHABLE_KEY -ErrorAction SilentlyContinue
Remove-Item Env:D3D_CATALOG_SUPABASE_URL -ErrorAction SilentlyContinue
npm run dev
```

## Visibilidad y fallos

Las políticas RLS determinan qué registros puede leer el visitante. El SDK consulta en paralelo product_categories, products, services y product_services sin caché persistente. Cada lectura pide hasta 500 filas por página y comprueba el total exacto. Las entidades se ordenan por sort_order e id y los enlaces por ambas claves. Las consultas son independientes y pueden observar momentos distintos si hay ediciones simultáneas.

Se conservan categorías sin fichas y price_note como texto. Se omiten productos sin categoría o servicio visible. Dos o más servicios distintos producen Mixto. Solo se admite /cotizar. Una respuesta inválida, un conteo incompleto, configuración incorrecta o un fallo de conexión muestran un aviso genérico. Las solicitudes comparten un límite de cinco segundos. Una lista vacía muestra su propio mensaje. En ambos casos se evita recuperar automáticamente las referencias estáticas para respetar las retiradas.

## Próxima integración

Mantener deshabilitada la lectura remota hasta revisar migraciones, RLS y contenido autorizado en un entorno separado. Definir un modo explícito con HTTPS, pruebas de paridad, invalidación de caché y un plan de reversión que respete los productos retirados. No desplegar las semillas de ejemplo como catálogo comercial.
