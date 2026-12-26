import { createClient } from "@supabase/supabase-js";
import type { CatalogCategory, CatalogProduct, CatalogService, CatalogStatus, CatalogVisual } from "@/types/catalog";

type Catalog = { categories: CatalogCategory[]; products: CatalogProduct[] };
type Row = Record<string, unknown>;

function required(value: unknown): string {
  if (typeof value !== "string" || !value.trim()) throw new Error("Campo inválido");
  return value;
}

function choice<T extends string>(value: unknown, options: T[]): T {
  const match = options.find(option => option === value);
  if (!match) throw new Error("Opción inválida");
  return match;
}

function adapt(categories: Row[], products: Row[], services: Row[], links: Row[]): Catalog {
  const names = new Map(categories.map(c => [required(c.id), required(c.name)]));
  const processes = new Map(services.map(s => [
    required(s.id), choice<Exclude<CatalogService, "Mixto">>(s.name, ["Impresión 3D", "Corte láser", "Grabado láser"]),
  ]));
  const byProduct = new Map<string, Set<string>>();
  for (const link of links) {
    const id = required(link.product_id);
    const service = required(link.service_id);
    if (!processes.has(service)) continue;
    const ids = byProduct.get(id) ?? new Set<string>();
    ids.add(service);
    byProduct.set(id, ids);
  }

  const items: CatalogProduct[] = [];
  for (const p of products) {
    const category = names.get(required(p.category_id));
    const ids = byProduct.get(required(p.id));
    if (!category || !ids?.size) continue;
    const service = ids.size > 1 ? "Mixto" : processes.get([...ids][0]);
    if (!service) continue;
    if (!Array.isArray(p.tags)) throw new Error("Etiquetas inválidas");
    items.push({
      name: required(p.name), category, service,
      description: required(p.description),
      price: required(p.price_note),
      tags: [...new Set(p.tags.map(required))],
      status: choice<CatalogStatus>(p.commercial_status, ["Disponible a pedido", "Referencial", "Sujeto a evaluación"]),
      visual: choice<CatalogVisual>(p.visual_key, [
        "figure", "keyring", "sign", "support", "organizer", "plate", "packaging", "prototype", "decoration", "kit",
      ]),
      quoteHref: choice(p.quote_action, ["/cotizar"]),
    });
  }
  return {
    categories: categories.map(c => ({ name: required(c.name), description: required(c.description) })),
    products: items,
  };
}

const origin = "http://127.0.0.1:54321";

export async function readCatalog(env: Record<string, string | undefined>, local: Catalog): Promise<Catalog | null> {
  const source = env.D3D_CATALOG_SOURCE ?? "static";
  if (source === "static") return local;

  const url = env.D3D_CATALOG_SUPABASE_URL;
  const key = env.D3D_CATALOG_SUPABASE_PUBLISHABLE_KEY;
  if (source !== "supabase-local" || (url !== origin && url !== origin + "/") ||
      !key || !/^sb_publishable_[A-Za-z0-9_-]{20,}$/.test(key)) return null;

  try {
    const signal = AbortSignal.timeout(5000);
    const client = createClient(origin, key, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false, skipAutoInitialize: true },
      global: { fetch: (input, init) => fetch(input, { ...init, signal, cache: "no-store", redirect: "error" }) },
    });

    async function rows(table: string, columns: string): Promise<Row[]> {
      const result: Row[] = [];
      const links = table === "product_services";
      let total: number | null = null;
      do {
        const { data, error, count } = await client.from(table)
          .select(columns, { count: "exact" })
          .order(links ? "product_id" : "sort_order")
          .order(links ? "service_id" : "id")
          .range(result.length, result.length + 499)
          .abortSignal(signal);
        if (error || !Array.isArray(data) || count === null || !Number.isSafeInteger(count) ||
            (total !== null && count !== total) || (!data.length && count > 0)) {
          throw new Error("Lectura incompleta");
        }
        total = count;
        result.push(...data as unknown as Row[]);
      } while (result.length < total);
      if (result.length !== total) throw new Error("Conteo inválido");
      return result;
    }

    return adapt(...await Promise.all([
      rows("product_categories", "id,name,description"),
      rows("products", "id,category_id,name,description,price_note,tags,commercial_status,visual_key,quote_action"),
      rows("services", "id,name"),
      rows("product_services", "product_id,service_id"),
    ]));
  } catch {
    return null;
  }
}
