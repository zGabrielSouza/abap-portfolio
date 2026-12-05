# Portfólio SAP ABAP | Gabriel Rosa

Sou desenvolvedor SAP ABAP. Neste portfólio apresento exemplos de implementação de regras de negócio e revisão de código.

## Estudo de caso — centro de lucro no fluxo SD → FI

[Ver a solução em ABAP](src/z_caso_prctr_sd_fi.abap)

A solução aplica o centro de lucro do primeiro item de faturamento às linhas contábeis. A regra só é acionada para tipos de faturamento habilitados. A identificação temporária tem prioridade e a identificação do cabeçalho serve como alternativa. Sem um item correspondente, as linhas contábeis são preservadas.

O exemplo de portfólio usa estruturas locais e dados fictícios para reproduzir esse fluxo. A execução de demonstração deve mostrar `PC-PRIMEIR` nas duas linhas contábeis.


## Exemplo introdutório de derivação (PRCTR)

[Demonstração em ABAP](src/z_demo_derivacao_prctr.abap) para um cenário fictício de faturamento. O relatório preserva um centro de lucro já informado, consulta uma regra por empresa e centro e, na ausência de regra, usa o padrão da empresa quando disponível.

| Cenário | Resultado esperado |
| --- | --- |
| Centro de lucro já informado | Preserva o valor |
| Empresa e centro com regra específica | Aplica a regra específica |
| Centro sem regra específica | Aplica o padrão da empresa |
| Empresa sem regra ou empresa ausente | Retorna valor inicial |

O relatório inclui cenários ABAP Unit. Compile e execute os testes em um ambiente SAP ABAP 7.40 SP08 ou posterior.
