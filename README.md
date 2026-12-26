# D3D Chile

Vitrina pública inicial de D3D Chile para presentar servicios de impresión 3D, corte y grabado láser, exhibir referencias comerciales y orientar cotizaciones y consultas.

## Stack

- Next.js 16 con App Router
- React 19
- TypeScript en modo estricto
- Tailwind CSS 4
- ESLint 9 con las reglas recomendadas de Next.js y TypeScript
- npm para la gestión de dependencias y comandos

## Requisitos locales

- Node.js 22 o superior
- npm, incluido con Node.js
- Git

## Instalación y uso

Instalar las dependencias declaradas en `package-lock.json`:

```bash
npm install
```

Iniciar el entorno de desarrollo en `http://localhost:3000`:

```bash
npm run dev
```

Validar el código con ESLint:

```bash
npm run lint
```

Generar la compilación de producción:

```bash
npm run build
```

Ejecutar localmente una compilación ya generada:

```bash
npm run start
```

## Estructura inicial

```text
docs/                   Documentación funcional y reglas de trabajo
public/                 Archivos estáticos públicos
src/
  app/                  Rutas, layouts y estilos globales del App Router
  components/
    layout/             Componentes de estructura compartida
    ui/                 Componentes visuales reutilizables
  data/                 Contenido estático y datos locales
  features/             Funcionalidades organizadas por dominio
  lib/                  Utilidades y configuraciones compartidas
  styles/               Estilos adicionales organizados por alcance
  types/                Tipos TypeScript compartidos
```

Las carpetas vacías incluyen un archivo `.gitkeep` temporal para conservar la estructura en Git. Debe eliminarse al incorporar el primer archivo real en cada carpeta.

## Estado actual

El proyecto cuenta con una identidad visual inicial, layout público, navegación responsive y componentes reutilizables. La portada incluye presentación comercial, servicios, trabajos destacados simulados, proceso de atención, beneficios y llamados a cotizar. Las rutas `/impresion-3d` y `/laser` presentan aplicaciones, materiales, ejemplos simulados, referencias comerciales, proceso y preguntas frecuentes de cada servicio. La ruta `/catalogo` reúne categorías y productos simulados con valores referenciales. La ruta `/galeria` presenta una vitrina de proyectos simulados mediante visuales CSS, categorías informativas y llamados a cotizar. La ruta `/lanzamientos` presenta próximos diseños, categorías, estados de avance y condiciones comerciales referenciales. La ruta `/ofertas` presenta promociones mock, condiciones y llamados a solicitar una cotización, sin compra en línea. La ruta `/cotizar` orienta al cliente, detalla los antecedentes necesarios e incluye una vista previa no funcional del futuro formulario. La ruta `/contacto` centraliza los canales de atención, información útil y una vista no funcional del futuro formulario de contacto. La ruta `/preguntas-frecuentes` reúne respuestas referenciales por categoría sobre servicios, archivos, materiales, coordinación y alcance actual del sitio. Los textos de marca, contacto, navegación y contenido de las páginas se administran desde `src/data`, mientras que las piezas de interfaz se organizan en `src/components`.

Rutas públicas existentes: `/`, `/impresion-3d`, `/laser`, `/catalogo`, `/ofertas`, `/lanzamientos`, `/galeria`, `/cotizar`, `/contacto` y `/preguntas-frecuentes`.

En esta etapa no hay base de datos conectada, autenticación, panel administrador, ecommerce, carrito ni pagos. Tampoco hay API routes, server actions ni backend real. Los formularios visibles son informativos: sus campos están deshabilitados y no envían ni guardan datos. Los enlaces de correo abren el cliente de correo del visitante; no envían información desde el sitio.

El catálogo, la galería, las ofertas y los lanzamientos contienen referencias simuladas. Valores, disponibilidad, materiales y plazos están sujetos a evaluación y cotización. No se garantiza stock permanente ni se informa una dirección física o teléfono confirmado. El contenido editable permanece en `src/data`.

La planificación funcional se encuentra en [docs/plan-proyecto.md](docs/plan-proyecto.md) y las normas de colaboración en [docs/reglas-desarrollo.md](docs/reglas-desarrollo.md).

La planificación técnica de la futura integración con Supabase y el panel administrador está en [docs/plan-admin-supabase.md](docs/plan-admin-supabase.md). Consulta la [guía de configuración local de Supabase](docs/configuracion-supabase.md) para preparar un proyecto de desarrollo. Por defecto el sitio usa `src/data`. La [guía del catálogo dinámico](docs/catalogo-dinamico.md) explica cómo probar `/catalogo` con Supabase en Docker sin conectar el proyecto remoto.

El [modelo local del catálogo](docs/modelo-base-datos.md) describe las migraciones, semillas y pruebas de seguridad en `supabase/`.

## Seguridad

- No subir claves, tokens, contraseñas, credenciales ni secretos al repositorio.
- Versionar únicamente la plantilla vacía `.env.example`. Mantener `.env.local`, `.env.production` y las demás variantes fuera de Git.
- Mantener la regla `.env*` de `.gitignore` y verificar los cambios antes de cada commit.
- Usar variables de entorno locales para cualquier dato sensible cuando se incorporen integraciones.
- Revocar y reemplazar inmediatamente cualquier secreto expuesto por error; eliminarlo del último commit no basta si ya fue compartido.

## Flujo de trabajo

Los cambios deben ser pequeños, documentados, validados y fáciles de revisar. Antes de considerar terminado un cambio, ejecutar `npm run lint` y `npm run build`. Consultar [docs/reglas-desarrollo.md](docs/reglas-desarrollo.md) para las reglas completas.
