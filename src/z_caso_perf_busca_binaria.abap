REPORT z_caso_perf_busca_binaria.

" Dados fictícios. Cada solicitação pode ter vários itens.
CLASS lcl_itens DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_item,
             grupo TYPE i,
             item  TYPE i,
           END OF ty_item,
           tt_itens TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

    METHODS constructor IMPORTING itens_originais TYPE tt_itens.
    METHODS buscar IMPORTING grupo TYPE i
                   RETURNING VALUE(resultado) TYPE tt_itens.
  PRIVATE SECTION.
    DATA itens_ordenados TYPE tt_itens.
ENDCLASS.

CLASS lcl_itens IMPLEMENTATION.
  METHOD constructor.
    itens_ordenados = itens_originais.
    " Ordena uma vez e preserva a ordem original dentro de cada grupo.
    SORT itens_ordenados STABLE BY grupo.
  ENDMETHOD.

  METHOD buscar.
    READ TABLE itens_ordenados WITH KEY grupo = grupo
      BINARY SEARCH TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(primeiro_indice) = sy-tabix.

    LOOP AT itens_ordenados INTO DATA(item) FROM primeiro_indice.
      IF item-grupo <> grupo.
        EXIT.
      ENDIF.
      APPEND item TO resultado.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_itens DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compara_com_varredura FOR TESTING.
    METHODS retorna_vazio_sem_grupo FOR TESTING.
    METHODS aceita_tabela_vazia FOR TESTING.
ENDCLASS.

CLASS ltc_itens IMPLEMENTATION.
  METHOD compara_com_varredura.
    DATA entrada TYPE lcl_itens=>tt_itens.
    DATA esperado TYPE lcl_itens=>tt_itens.
    entrada = VALUE #( ( grupo = 3 item = 30 )
                       ( grupo = 2 item = 22 )
                       ( grupo = 1 item = 10 )
                       ( grupo = 2 item = 21 )
                       ( grupo = 2 item = 23 ) ).

    " Referência: varredura de uma tabela standard sem chave de grupo.
    LOOP AT entrada INTO DATA(item) WHERE grupo = 2.
      APPEND item TO esperado.
    ENDLOOP.

    DATA(busca) = NEW lcl_itens( itens_originais = entrada ).
    cl_abap_unit_assert=>assert_equals(
      act = busca->buscar( grupo = 2 )
      exp = esperado ).
  ENDMETHOD.

  METHOD retorna_vazio_sem_grupo.
    DATA(busca) = NEW lcl_itens(
      itens_originais = VALUE #( ( grupo = 1 item = 10 )
                                 ( grupo = 3 item = 30 ) ) ).
    cl_abap_unit_assert=>assert_initial( act = busca->buscar( grupo = 2 ) ).
  ENDMETHOD.

  METHOD aceita_tabela_vazia.
    DATA(busca) = NEW lcl_itens( itens_originais = VALUE #( ) ).
    cl_abap_unit_assert=>assert_initial( act = busca->buscar( grupo = 1 ) ).
  ENDMETHOD.
ENDCLASS.
