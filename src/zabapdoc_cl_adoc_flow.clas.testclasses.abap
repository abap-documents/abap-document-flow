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
    DATA(moves) = VALUE zabapdoc_cl_adoc_flow=>ty_moves( ( document = `I1` source = `D` line_id = `1` quantity = 3 ) ).
    DATA(b) = balance( moves ).
    cl_abap_unit_assert=>assert_true( b-valid ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 2 ).
    INSERT VALUE #( document = `I2` source = `D` line_id = `1` quantity = 3 ) INTO TABLE moves.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " the whole rest can be taken
    moves[ 2 ]-quantity = 2.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_true( b-valid ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 0 ).
  ENDMETHOD.

  METHOD other_moves.
    " the moves of another source or another line do not count
    DATA(b) = balance( VALUE #(
      ( document = `I1` source = `D` line_id = `1` quantity = 3 )
      ( document = `I2` source = `E` line_id = `1` quantity = 1 )
      ( document = `I1` source = `D` line_id = `2` quantity = 1 ) ) ).
    cl_abap_unit_assert=>assert_equals( act = b-remaining exp = 2 ).
  ENDMETHOD.

  METHOD refused.
    " the same document twice
    DATA(moves) = VALUE zabapdoc_cl_adoc_flow=>ty_moves(
      ( document = `I1` source = `D` line_id = `1` quantity = 1 )
      ( document = `I1` source = `D` line_id = `1` quantity = 1 ) ).
    DATA(b) = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " a document that is its own source
    moves[ 2 ]-document = `D`.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " a quantity below zero
    moves[ 2 ]-document = `I2`.
    moves[ 2 ]-quantity = -1.
    b = balance( moves ).
    cl_abap_unit_assert=>assert_false( b-valid ).
    " no capacity
    CLEAR moves.
    b = balance( moves = moves capacity = 0 ).
    cl_abap_unit_assert=>assert_false( b-valid ).
  ENDMETHOD.
ENDCLASS.
