# Portfólio SAP ABAP | Gabriel Rosa

Sou desenvolvedor SAP ABAP. Neste portfólio apresento exemplos de implementação de regras de negócio e revisão de código.

## Estudo de caso — centro de lucro no fluxo SD → FI

[Ver a solução em ABAP](src/z_caso_prctr_sd_fi.abap)

A solução aplica o centro de lucro do primeiro item de faturamento às linhas contábeis. A regra só é acionada para tipos de faturamento habilitados. A identificação temporária tem prioridade e a identificação do cabeçalho serve como alternativa. Sem um item correspondente, as linhas contábeis são preservadas.

O exemplo de portfólio usa estruturas locais e dados fictícios para reproduzir esse fluxo. A execução de demonstração deve mostrar `PC-PRIMEIR` nas duas linhas contábeis.


## Estudo de caso — validação de filtros em um relatório ABAP

[Ver a solução e os testes em ABAP](src/z_caso_filtros_relatorio.abap)

Em um relatório SAP, uma data exata podia passar na validação mesmo quando outra linha do filtro ampliava a seleção. Como as inclusões do mesmo intervalo são combinadas por OR, a solução verifica todas as inclusões antes da consulta. Sem um período fechado, exige identificadores exatos ou intervalos fechados. Exclusões sozinhas não liberam a consulta.

A versão de portfólio inclui cinco cenários ABAP Unit, como a combinação de uma data exata com um limite aberto e a alternativa de filtrar por identificador. Os testes precisam ser executados em um ambiente SAP.

## Estudo de caso — busca por grupos em tabelas internas ABAP

[Ver a solução e os testes em ABAP](src/z_caso_perf_busca_binaria.abap)

Em um relatório com consultas repetidas por grupo, a varredura de uma tabela standard sem uma chave adequada examinava linhas de outros grupos a cada busca. A solução ordena os itens uma vez, usa `BINARY SEARCH` para localizar o início do grupo e percorre apenas suas linhas. A ordenação estável preserva a ordem original dentro de cada grupo.

O exemplo usa dados fictícios e inclui três cenários ABAP Unit: comparação com a varredura original, grupo inexistente e tabela vazia. A demonstração não inclui medições de tempo.

## Exemplo introdutório de derivação (PRCTR)

[Demonstração em ABAP](src/z_demo_derivacao_prctr.abap) para um cenário fictício de faturamento. O relatório preserva um centro de lucro já informado, consulta uma regra por empresa e centro e, na ausência de regra, usa o padrão da empresa quando disponível.

| Cenário | Resultado esperado |
| --- | --- |
| Centro de lucro já informado | Preserva o valor |
| Empresa e centro com regra específica | Aplica a regra específica |
| Centro sem regra específica | Aplica o padrão da empresa |
| Empresa sem regra ou empresa ausente | Retorna valor inicial |

O relatório inclui cenários ABAP Unit. Compile e execute os testes em um ambiente SAP ABAP 7.40 SP08 ou posterior.
