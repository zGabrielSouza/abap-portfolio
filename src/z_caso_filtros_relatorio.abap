REPORT z_caso_filtros_relatorio.

" Estudo de caso: validar filtros antes de consultar um relatório.
" Tipos e entradas fictícios. A demonstração roda via ABAP Unit.
CLASS lcl_filtros DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES ty_periodos TYPE RANGE OF d.
    TYPES ty_id TYPE n LENGTH 12.
    TYPES ty_ids TYPE RANGE OF ty_id.

    CLASS-METHODS permite_consulta
      IMPORTING periodos TYPE ty_periodos
                registros TYPE ty_ids
      RETURNING VALUE(permitida) TYPE abap_bool.
  PRIVATE SECTION.
    CLASS-METHODS faixa_fechada
      IMPORTING opcao TYPE ddoption
                tem_inicio TYPE abap_bool
                fim_valido TYPE abap_bool
      RETURNING VALUE(valida) TYPE abap_bool.
ENDCLASS.

CLASS lcl_filtros IMPLEMENTATION.
  METHOD permite_consulta.
    DATA periodo_fechado TYPE abap_bool.
    LOOP AT periodos INTO DATA(periodo) WHERE sign = 'I'.
      periodo_fechado = faixa_fechada(
        opcao = periodo-option
        tem_inicio = xsdbool( periodo-low IS NOT INITIAL )
        fim_valido = xsdbool( periodo-high >= periodo-low ) ).
      IF periodo_fechado = abap_false.
        EXIT.
      ENDIF.
    ENDLOOP.

    IF periodo_fechado = abap_true.
      permitida = abap_true.
      RETURN.
    ENDIF.

    LOOP AT registros INTO DATA(registro) WHERE sign = 'I'.
      permitida = faixa_fechada(
        opcao = registro-option
        tem_inicio = xsdbool( registro-low IS NOT INITIAL )
        fim_valido = xsdbool( registro-high >= registro-low ) ).
      IF permitida = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD faixa_fechada.
    valida = xsdbool( tem_inicio = abap_true AND
      ( opcao = 'EQ' OR ( opcao = 'BT' AND fim_valido = abap_true ) ) ).
  ENDMETHOD.
ENDCLASS.

CLASS ltc_filtros DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS permite_periodo_fechado FOR TESTING.
    METHODS rejeita_periodo_misto FOR TESTING.
    METHODS aceita_ids_como_alternativa FOR TESTING.
    METHODS rejeita_so_exclusao FOR TESTING.
    METHODS rejeita_intervalo_invertido FOR TESTING.
ENDCLASS.

CLASS ltc_filtros IMPLEMENTATION.
  METHOD permite_periodo_fechado.
    cl_abap_unit_assert=>assert_equals(
      act = lcl_filtros=>permite_consulta(
        periodos = VALUE #( ( sign = 'I' option = 'BT'
                              low = '20260101' high = '20260131' ) )
        registros = VALUE #( ) )
      exp = abap_true ).
  ENDMETHOD.

  METHOD rejeita_periodo_misto.
    cl_abap_unit_assert=>assert_initial(
      act = lcl_filtros=>permite_consulta(
        periodos = VALUE #( ( sign = 'I' option = 'EQ' low = '20260105' )
                            ( sign = 'I' option = 'GE' low = '20200101' ) )
        registros = VALUE #( ) ) ).
  ENDMETHOD.

  METHOD aceita_ids_como_alternativa.
    cl_abap_unit_assert=>assert_equals(
      act = lcl_filtros=>permite_consulta(
        periodos = VALUE #( ( sign = 'I' option = 'GE' low = '20200101' ) )
        registros = VALUE #( ( sign = 'I' option = 'EQ' low = '000000000042' ) ) )
      exp = abap_true ).
  ENDMETHOD.

  METHOD rejeita_so_exclusao.
    cl_abap_unit_assert=>assert_initial(
      act = lcl_filtros=>permite_consulta(
        periodos = VALUE #( )
        registros = VALUE #( ( sign = 'E' option = 'EQ' low = '000000000042' ) ) ) ).
  ENDMETHOD.

  METHOD rejeita_intervalo_invertido.
    cl_abap_unit_assert=>assert_initial(
      act = lcl_filtros=>permite_consulta(
        periodos = VALUE #( ( sign = 'I' option = 'BT'
                              low = '20260131' high = '20260101' ) )
        registros = VALUE #( ) ) ).
  ENDMETHOD.
ENDCLASS.
