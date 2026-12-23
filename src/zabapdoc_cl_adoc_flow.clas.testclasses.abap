CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS scenario FOR TESTING.
ENDCLASS.
CLASS ltcl_test IMPLEMENTATION.
  METHOD scenario.
    DATA moves TYPE zabapdoc_cl_adoc_flow=>ty_moves.
    DATA temp1 TYPE zabapdoc_cl_adoc_flow=>ty_move.
    CLEAR temp1.
    temp1-document = 'I1'.
    temp1-source = 'D'.
    temp1-line_id = '1'.
    temp1-quantity = 3.
    APPEND temp1 TO moves.
    DATA b TYPE zabapdoc_cl_adoc_flow=>ty_balance.
    b = zabapdoc_cl_adoc_flow=>balance( source = `D` line_id = `1` capacity = 5 moves = moves ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 2 ).
    DATA temp2 TYPE zabapdoc_cl_adoc_flow=>ty_move.
    CLEAR temp2.
    temp2-document = 'I2'.
    temp2-source = 'D'.
    temp2-line_id = '1'.
    temp2-quantity = 3.
    APPEND temp2 TO moves.
    b = zabapdoc_cl_adoc_flow=>balance( source = `D` line_id = `1` capacity = 5 moves = moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
  ENDMETHOD.
ENDCLASS.
