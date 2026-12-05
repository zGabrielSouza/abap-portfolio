REPORT z_caso_prctr_sd_fi.

" Caso de portfólio com tipos locais e dados fictícios.
" A lista de tipos simula uma configuração mantida fora da rotina.
CLASS lcl_prctr DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES ty_doc TYPE c LENGTH 10.
    TYPES ty_prctr TYPE c LENGTH 10.
    TYPES ty_tipo TYPE c LENGTH 4.
    TYPES tt_tipos TYPE SORTED TABLE OF ty_tipo WITH UNIQUE KEY table_line.
    TYPES: BEGIN OF ty_item_sd,
             documento TYPE ty_doc,
             prctr     TYPE ty_prctr,
           END OF ty_item_sd,
           tt_itens_sd TYPE STANDARD TABLE OF ty_item_sd WITH EMPTY KEY.
    TYPES: BEGIN OF ty_item_fi,
             item  TYPE i,
             prctr TYPE ty_prctr,
           END OF ty_item_fi,
           tt_itens_fi TYPE STANDARD TABLE OF ty_item_fi WITH EMPTY KEY.

    CLASS-METHODS aplicar
      IMPORTING tipo           TYPE ty_tipo
                tipos_ativos   TYPE tt_tipos
                doc_temporario TYPE ty_doc
                doc_cabecalho  TYPE ty_doc
                itens_sd       TYPE tt_itens_sd
      CHANGING  itens_fi       TYPE tt_itens_fi.
ENDCLASS.

CLASS lcl_prctr IMPLEMENTATION.
  METHOD aplicar.
    IF NOT line_exists( tipos_ativos[ table_line = tipo ] ).
      RETURN.
    ENDIF.

    FIELD-SYMBOLS <item_sd> TYPE ty_item_sd.
    IF doc_temporario IS NOT INITIAL.
      READ TABLE itens_sd ASSIGNING <item_sd>
        WITH KEY documento = doc_temporario.
    ENDIF.
    IF <item_sd> IS NOT ASSIGNED AND doc_cabecalho IS NOT INITIAL.
      READ TABLE itens_sd ASSIGNING <item_sd>
        WITH KEY documento = doc_cabecalho.
    ENDIF.
    IF <item_sd> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " A primeira ocorrência na ordem recebida é a fonte do valor.
    LOOP AT itens_fi ASSIGNING FIELD-SYMBOL(<item_fi>).
      <item_fi>-prctr = <item_sd>-prctr.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

START-OF-SELECTION.
  DATA(itens_fi) = VALUE lcl_prctr=>tt_itens_fi(
    ( item = 1 prctr = 'PC-ANTES' )
    ( item = 2 prctr = 'PC-ANTES' ) ).

  lcl_prctr=>aplicar(
    EXPORTING tipo           = 'F001'
              tipos_ativos   = VALUE #( ( 'F001' ) )
              doc_temporario = 'TMP001'
              doc_cabecalho  = 'DOC001'
              itens_sd       = VALUE #(
                ( documento = 'DOC001' prctr = 'PC-CAB' )
                ( documento = 'TMP001' prctr = 'PC-PRIMEIR' )
                ( documento = 'TMP001' prctr = 'PC-SEGUNDO' ) )
    CHANGING  itens_fi       = itens_fi ).

  " Esperado para as duas linhas: PC-PRIMEIR.
  LOOP AT itens_fi INTO DATA(item_fi).
    WRITE: / item_fi-item, item_fi-prctr.
  ENDLOOP.
