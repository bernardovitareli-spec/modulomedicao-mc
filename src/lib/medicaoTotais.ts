const campos = {
  total_horas_informadas: "horas_informadas",
  total_horas_liquidas: "horas_liquidas",
  total_horas_pagar: "horas_a_pagar",
  valor_bruto: "valor_bruto",
  valor_complementares: "valor_complementares",
  valor_descontos: "valor_descontos",
  valor_glosas: "valor_glosas",
  valor_aditivos: "valor_aditivos",
  valor_final: "valor_final",
} as const;

type Valores = Record<string, unknown>;

export function verificarTotaisMedicao(resumo: Valores, itens: Valores[]) {
  if (!itens.length) throw new Error("A medição não possui equipamentos gravados.");
  for (const [campoResumo, campoItem] of Object.entries(campos)) {
    const esperado = itens.reduce((soma, item) => soma + Number(item[campoItem] ?? 0), 0);
    const gravado = Number(resumo[campoResumo]);
    if (!Number.isFinite(esperado) || !Number.isFinite(gravado) || Math.abs(esperado - gravado) > 0.011) {
      throw new Error(`Totais da medição inconsistentes (${campoResumo}). A importação não foi concluída.`);
    }
  }
}