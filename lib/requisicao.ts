import { headers } from "next/headers";
import type { Idioma } from "./i18n";

export type Contexto = { idioma: Idioma; caminhoPT: string; busca: string };

function busca(caminhoPT: string, tema: string): string {
  return caminhoPT === "/galeria" && tema ? `?tema=${encodeURIComponent(tema)}` : "";
}

function semBusca(caminho: string): { idioma: Idioma; caminhoPT: string } {
  if (caminho === "/en") return { idioma: "en", caminhoPT: "/" };
  if (caminho.startsWith("/en/")) return { idioma: "en", caminhoPT: caminho.slice(3) };
  return { idioma: "pt", caminhoPT: caminho };
}

export async function contexto(): Promise<Contexto> {
  const cabecalhos = await headers();
  const { idioma, caminhoPT } = semBusca(cabecalhos.get("x-caminho") ?? "/");
  return { idioma, caminhoPT, busca: busca(caminhoPT, cabecalhos.get("x-tema") ?? "") };
}
