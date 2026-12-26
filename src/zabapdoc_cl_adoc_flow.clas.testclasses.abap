CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS scenario FOR TESTING.
    METHODS other_moves FOR TESTING.
    METHODS refused FOR TESTING.
    METHODS balance
      IMPORTING
        moves         TYPE zabapdoc_cl_adoc_flow=>ty_moves
        capacity      TYPE zabapdoc_cl_adoc_flow=>ty_quantity DEFAULT 5
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_flow=>ty_balance.
ENDCLASS.
CLASS ltcl_test IMPLEMENTATION.
  METHOD balance.
    result = zabapdoc_cl_adoc_flow=>balance(
      source   = `D`
      line_id  = `1`
      capacity = capacity
      moves    = moves ).
  ENDMETHOD.

  METHOD scenario.
    DATA temp1 TYPE zabapdoc_cl_adoc_flow=>ty_moves.
    CLEAR temp1.
    DATA temp2 LIKE LINE OF temp1.
    temp2-document = `I1`.
    temp2-source = `D`.
    temp2-line_id = `1`.
    temp2-quantity = 3.
    INSERT temp2 INTO TABLE temp1.
    DATA moves LIKE temp1.
    moves = temp1.
    DATA b TYPE zabapdoc_cl_adoc_flow=>ty_balance.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_true( b-valid ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 2 ).
    DATA temp3 TYPE zabapdoc_cl_adoc_flow=>ty_move.
    CLEAR temp3.
    temp3-document = `I2`.
    temp3-source = `D`.
    temp3-line_id = `1`.
    temp3-quantity = 3.
    INSERT temp3 INTO TABLE moves.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " the whole rest can be taken
    FIELD-SYMBOLS <temp4> LIKE LINE OF moves.
    DATA temp5 LIKE sy-tabix.
    temp5 = sy-tabix.
    READ TABLE moves INDEX 2 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp4>-quantity = 2.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_true( b-valid ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 0 ).
  ENDMETHOD.

  METHOD other_moves.
    " the moves of another source or another line do not count
    DATA temp6 TYPE zabapdoc_cl_adoc_flow=>ty_moves.
    CLEAR temp6.
    DATA temp7 LIKE LINE OF temp6.
    temp7-document = `I1`.
    temp7-source = `D`.
    temp7-line_id = `1`.
    temp7-quantity = 3.
    INSERT temp7 INTO TABLE temp6.
    temp7-document = `I2`.
    temp7-source = `E`.
    temp7-line_id = `1`.
    temp7-quantity = 1.
    INSERT temp7 INTO TABLE temp6.
    temp7-document = `I1`.
    temp7-source = `D`.
    temp7-line_id = `2`.
    temp7-quantity = 1.
    INSERT temp7 INTO TABLE temp6.
    DATA b TYPE zabapdoc_cl_adoc_flow=>ty_balance.
    b = balance( temp6 ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 2 ).
  ENDMETHOD.

  METHOD refused.
    " the same document twice
    DATA temp8 TYPE zabapdoc_cl_adoc_flow=>ty_moves.
    CLEAR temp8.
    DATA temp9 LIKE LINE OF temp8.
    temp9-document = `I1`.
    temp9-source = `D`.
    temp9-line_id = `1`.
    temp9-quantity = 1.
    INSERT temp9 INTO TABLE temp8.
    temp9-document = `I1`.
    temp9-source = `D`.
    temp9-line_id = `1`.
    temp9-quantity = 1.
    INSERT temp9 INTO TABLE temp8.
    DATA moves LIKE temp8.
    moves = temp8.
    DATA b TYPE zabapdoc_cl_adoc_flow=>ty_balance.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " a document that is its own source
    FIELD-SYMBOLS <temp10> LIKE LINE OF moves.
    DATA temp11 LIKE sy-tabix.
    temp11 = sy-tabix.
    READ TABLE moves INDEX 2 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp10>-document = `D`.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " a quantity below zero
    FIELD-SYMBOLS <temp12> LIKE LINE OF moves.
    DATA temp13 LIKE sy-tabix.
    temp13 = sy-tabix.
    READ TABLE moves INDEX 2 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp12>-document = `I2`.
    FIELD-SYMBOLS <temp14> LIKE LINE OF moves.
    DATA temp15 LIKE sy-tabix.
    temp15 = sy-tabix.
    READ TABLE moves INDEX 2 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp14>-quantity = -1.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " no capacity
    CLEAR moves.
    b = balance( moves = moves capacity = 0 ).
    cl_abap_unit_assert=>assert_false( b-valid ).
  ENDMETHOD.
ENDCLASS.
