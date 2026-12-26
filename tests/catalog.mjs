import test from "node:test";
import assert from "node:assert/strict";
import { readCatalog } from "../src/features/catalog/read.ts";
import { catalogContent } from "../src/data/catalog.ts";

const local = { categories: catalogContent.categories.items, products: catalogContent.products.items };
const env = {
  D3D_CATALOG_SOURCE: "supabase-local",
  D3D_CATALOG_SUPABASE_URL: "http://127.0.0.1:54321",
  D3D_CATALOG_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_" + "x".repeat(32),
};

function sample() {
  return {
    product_categories: local.categories.map((c, i) => ({ ...c, id: String(i) })),
    services: local.categories.slice(0, 3).map(({ name }) => ({ name, id: name })),
    products: local.products.map((p, i) => ({
      id: String(i), name: p.name, description: p.description,
      category_id: String(local.categories.findIndex(c => c.name === p.category)),
      tags: p.tags, commercial_status: p.status, price_note: p.price,
      visual_key: p.visual, quote_action: p.quoteHref,
    })),
    product_services: local.products.flatMap((p, i) =>
      (p.service === "Mixto" ? ["Impresión 3D", "Corte láser"] : [p.service])
        .map(service_id => ({ product_id: String(i), service_id }))),
  };
}

function mockApi(t, tables, limit = 500) {
  const calls = [];
  t.mock.method(globalThis, "fetch", async (input, options) => {
    const url = new URL(input);
    const table = url.pathname.split("/").pop();
    calls.push([table, url.searchParams.get("order"), options.redirect]);
    const rows = tables[table];
    const start = Number(url.searchParams.get("offset"));
    const page = rows.slice(start, start + limit);
    return Response.json(page, { headers: { "Content-Range": "*/" + rows.length } });
  });
  return calls;
}

test("static por defecto y explícito sin red, incluso con variables remotas", async t => {
  const calls = mockApi(t, {});
  assert.equal(await readCatalog({}, local), local);
  assert.equal(await readCatalog({ ...env, D3D_CATALOG_SOURCE: "static", NEXT_PUBLIC_SUPABASE_URL: "https://example.org" }, local), local);
  assert.deepEqual(calls, []);
});

test("rechaza origen, destinos y claves no autorizados antes de consultar", async t => {
  const calls = mockApi(t, {});
  for (const url of ["https://example.org", "http://127.0.0.1:54321@example.org", "http://127.0.0.1:54321/path", undefined]) {
    assert.equal(await readCatalog({ ...env, D3D_CATALOG_SUPABASE_URL: url }, local), null);
  }
  assert.equal(await readCatalog({ ...env, D3D_CATALOG_SUPABASE_PUBLISHABLE_KEY: "sb_secret_invalid" }, local), null);
  assert.equal(await readCatalog({ ...env, D3D_CATALOG_SOURCE: "remote" }, local), null);
  assert.deepEqual(calls, []);
});

test("SDK local conserva orden, precios, servicios simples y mixtos con páginas pequeñas", async t => {
  const calls = mockApi(t, sample(), 3);
  assert.deepEqual(await readCatalog(env, local), local);
  assert.equal(calls.length, 12);
  for (const [table, order, redirect] of calls) {
    assert.equal(order, table === "product_services" ? "product_id.asc,service_id.asc" : "sort_order.asc,id.asc");
    assert.equal(redirect, "error");
  }
});

test("omite fichas sin servicio visible y conserva categorías vacías", async t => {
  const tables = sample();
  tables.services = [];
  mockApi(t, tables);
  assert.deepEqual(await readCatalog(env, local), { categories: local.categories, products: [] });
  for (const key in tables) tables[key] = [];
  assert.deepEqual(await readCatalog(env, local), { categories: [], products: [] });
});

test("rechaza datos inválidos sin recuperar fichas estáticas", async t => {
  const tables = sample();
  mockApi(t, tables);
  const first = tables.products[0];
  for (const patch of [{ tags: [null] }, { commercial_status: "otro" }, { visual_key: "constructor" }, { quote_action: "//example.org" }]) {
    tables.products[0] = { ...first, ...patch };
    assert.equal(await readCatalog(env, local), null);
  }
});

test("fallo de Supabase y conteo ausente", async t => {
  const request = t.mock.method(globalThis, "fetch", async () => new Response("error", { status: 403 }));
  assert.equal(await readCatalog(env, local), null);
  request.mock.mockImplementation(async () => Response.json([]));
  assert.equal(await readCatalog(env, local), null);
});

test("el vencimiento compartido cancela la lectura sin respaldo estático", async t => {
  const timeout = t.mock.method(AbortSignal, "timeout", () => AbortSignal.abort());
  t.mock.method(globalThis, "fetch", async (_, options) => {
    options.signal.throwIfAborted();
    return Response.json([]);
  });
  assert.equal(await readCatalog(env, local), null);
  assert.equal(timeout.mock.calls[0].arguments[0], 5000);
});
