import { describe, expect, it } from "vitest";
import { verificarTotaisMedicao } from "./medicaoTotais";

const valores = [32000, 34720, 32000, 32000, 32000, 32000, 38080, 34000, 45873.6, 45873.6];
const itens = valores.map(valor => ({ valor_bruto: valor, valor_final: valor }));
const resumo = {
  total_horas_informadas: 0, total_horas_liquidas: 0, total_horas_pagar: 0,
  valor_bruto: 358547.20, valor_final: 358547.20,
  valor_complementares: 0, valor_descontos: 0, valor_glosas: 0, valor_aditivos: 0,
};

describe("conferência dos totais importados", () => {
  it("confirma os R$ 358.547,20 dos dez equipamentos do BM Novembro Sump", () => {
    expect(() => verificarTotaisMedicao(resumo, itens)).not.toThrow();
  });
  it("recusa resumo zerado quando os equipamentos têm valor", () => {
    expect(() => verificarTotaisMedicao({ ...resumo, valor_final: 0 }, itens)).toThrow("valor_final");
  });
  it("recusa horas zeradas quando há horas a pagar", () => {
    expect(() => verificarTotaisMedicao(resumo, [{ valor_final: 358547.20, valor_bruto: 358547.20, horas_a_pagar: 2228.42 }])).toThrow("total_horas_pagar");
  });
  it("não declara importação vazia como concluída", () => {
    expect(() => verificarTotaisMedicao(resumo, [])).toThrow("não possui equipamentos");
  });
});