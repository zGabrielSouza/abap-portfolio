REPORT z_demo_derivacao_prctr.

CLASS lcl_derivacao DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: ty_empresa TYPE c LENGTH 4,
           ty_centro TYPE c LENGTH 4,
           ty_prctr TYPE c LENGTH 10.
    CLASS-METHODS derivar
      IMPORTING empresa TYPE ty_empresa
                centro TYPE ty_centro
                prctr_atual TYPE ty_prctr OPTIONAL
      RETURNING VALUE(prctr) TYPE ty_prctr.
ENDCLASS.

CLASS lcl_derivacao IMPLEMENTATION.
  METHOD derivar.
    prctr = prctr_atual.
    IF prctr IS NOT INITIAL OR empresa IS INITIAL.
      RETURN.
    ENDIF.

    " Regras fictícias de faturamento para a empresa A100.
    IF empresa = 'A100'.
      CASE centro.
        WHEN 'C010'.
          prctr = 'PC-010'.
        WHEN OTHERS.
          prctr = 'PC-PADRAO'.
      ENDCASE.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_derivacao DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS preserva_valor FOR TESTING.
    METHODS aplica_regra_especifica FOR TESTING.
    METHODS aplica_padrao FOR TESTING.
    METHODS retorna_inicial_sem_regra FOR TESTING.
    METHODS retorna_inicial_sem_empresa FOR TESTING.
ENDCLASS.

CLASS ltc_derivacao IMPLEMENTATION.
  METHOD preserva_valor.
    cl_abap_unit_assert=>assert_equals(
      act = lcl_derivacao=>derivar( empresa = 'A100' centro = 'C010'
                                    prctr_atual = 'PC-MANUAL' )
      exp = 'PC-MANUAL' ).
  ENDMETHOD.

  METHOD aplica_regra_especifica.
    cl_abap_unit_assert=>assert_equals(
      act = lcl_derivacao=>derivar( empresa = 'A100' centro = 'C010' )
      exp = 'PC-010' ).
  ENDMETHOD.

  METHOD aplica_padrao.
    cl_abap_unit_assert=>assert_equals(
      act = lcl_derivacao=>derivar( empresa = 'A100' centro = 'C999' )
      exp = 'PC-PADRAO' ).
  ENDMETHOD.

  METHOD retorna_inicial_sem_regra.
    cl_abap_unit_assert=>assert_initial(
      act = lcl_derivacao=>derivar( empresa = 'B200' centro = 'C010' ) ).
  ENDMETHOD.

  METHOD retorna_inicial_sem_empresa.
    DATA empresa_vazia TYPE lcl_derivacao=>ty_empresa.
    cl_abap_unit_assert=>assert_initial(
      act = lcl_derivacao=>derivar( empresa = empresa_vazia centro = 'C010' ) ).
  ENDMETHOD.
ENDCLASS.

START-OF-SELECTION.
  DATA(prctr) = lcl_derivacao=>derivar( empresa = 'A100' centro = 'C010' ).
  WRITE: / 'Centro de lucro derivado:', prctr.
