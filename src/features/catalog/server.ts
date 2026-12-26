import "server-only";
import { catalogContent } from "@/data/catalog";
import { readCatalog } from "./read";

export function getCatalog() {
  return readCatalog(process.env, {
    categories: catalogContent.categories.items,
    products: catalogContent.products.items,
  });
}
