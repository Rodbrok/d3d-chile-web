# Configuración local de Supabase

Supabase es una plataforma que ofrece una base de datos PostgreSQL, una API para acceder a los datos, autenticación y almacenamiento de archivos. D3D Chile Web incorpora el SDK de JavaScript y la configuración para un futuro uso. Las páginas siguen leyendo desde `src/data` y puedes iniciar o compilar el sitio con las variables de Supabase vacías.

## 1. Crear un proyecto de desarrollo

1. Entra al [panel de Supabase](https://supabase.com/dashboard) y elige tu organización o crea una si el panel lo solicita.
2. Selecciona **New project**. Usa un nombre que identifique el entorno de desarrollo, como `d3d-chile-dev`.
3. Elige una región, configura una contraseña de base de datos y crea el proyecto. Guarda la contraseña en un gestor de contraseñas. La aplicación de esta etapa no la necesita.
4. Espera a que el panel muestre el proyecto listo. Mantén este proyecto separado de cualquier entorno de producción.

Consulta la [documentación oficial de proyectos](https://supabase.com/docs/guides/platform/projects).

## 2. Obtener la URL y la clave publicable

1. Abre el proyecto y selecciona **Connect**. Copia la **Project URL**. Usa la URL base HTTPS del proyecto, sin añadir rutas como `/rest/v1`.
2. En **Settings > API Keys**, copia la clave de la sección **Publishable keys**. Empieza por `sb_publishable_`.
3. Usa solo esa clave para esta integración. Las variables con prefijo `NEXT_PUBLIC_` pueden quedar visibles en el navegador.

La clave publicable identifica a la aplicación y puede compartirse con el cliente. El acceso a los datos deberá limitarse con permisos y Row Level Security (RLS) antes de exponer tablas. Las claves privadas o privilegiadas pueden saltarse RLS y dar acceso amplio a los datos. Guárdalas solo en un entorno de servidor cuando un flujo posterior las requiera. Nunca las publiques en GitHub, porque pueden quedar en el historial incluso después de borrar el archivo.

Consulta la [guía oficial para Next.js](https://supabase.com/docs/guides/getting-started/quickstarts/nextjs) y la [documentación oficial sobre claves de API](https://supabase.com/docs/guides/api/api-keys).

## 3. Configurar PowerShell e iniciar el sitio

Abre PowerShell en la raíz del repositorio. Si aún no tienes `.env.local`, copia la plantilla vacía:

```powershell
Copy-Item -Path .env.example -Destination .env.local
git check-ignore -- .env.local
```

Git debe imprimir `.env.local`. Si ya tenías ese archivo, conserva su contenido y ejecuta solo la comprobación de Git. Abre `.env.local` en tu editor y pega la URL después de `NEXT_PUBLIC_SUPABASE_URL=` y la clave publicable después de `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=`, una por línea. Conserva `.env.example` con ambos valores vacíos.

Con Node.js 22 o superior, instala las dependencias e inicia Next.js:

```powershell
npm ci
npm run dev
```

Visita `http://localhost:3000`. Reinicia el servidor de desarrollo después de editar `.env.local`. Ver el sitio confirma que Next.js está funcionando. Estas variables no activan el [catálogo dinámico local](catalogo-dinamico.md), que usa configuración independiente del servidor.

## Qué queda pendiente

El cliente se crea solo cuando un futuro módulo lo solicita y la configuración es válida. El [modelo local del catálogo](modelo-base-datos.md) incluye migraciones, RLS, semillas y pruebas de permisos. La lectura de contenido remoto, la autenticación, el panel administrador, los formularios reales y el almacenamiento pertenecen a fases posteriores descritas en el [plan técnico](plan-admin-supabase.md).
