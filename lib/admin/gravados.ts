import { apagar, gravar, type Destino } from "../armazenamento";

export type ObjetoGravado = { destino: Destino; objeto: string };

export async function gravarRegistrando(gravados: ObjetoGravado[], destino: Destino, objeto: string, bytes: Uint8Array, tipo: string): Promise<void> {
  await gravar(destino, objeto, bytes, tipo);
  gravados.push({ destino, objeto });
}

export async function desfazerGravados(gravados: ObjetoGravado[]): Promise<void> {
  for (const { destino, objeto } of gravados) {
    try {
      await apagar(destino, objeto);
    } catch (erro) {
      console.error("admin: objeto orfao no armazenamento", { destino, objeto, erro });
    }
  }
}
