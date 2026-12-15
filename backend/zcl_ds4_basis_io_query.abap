CLASS zcl_ds4_basis_io_query DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.

CLASS zcl_ds4_basis_io_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    TYPES: BEGIN OF footprint,
             hostname TYPE c LENGTH 64,
             serviceport TYPE i,
             volumeid TYPE i,
             volumetype TYPE c LENGTH 16,
             volumepath TYPE c LENGTH 512,
             readbytes TYPE int8,
             writebytes TYPE int8,
             readmicros TYPE int8,
             writemicros TYPE int8,
           END OF footprint.
    DATA rows TYPE STANDARD TABLE OF footprint WITH EMPTY KEY.
    DATA page LIKE rows.
    DATA result TYPE REF TO cl_sql_result_set.

    AUTHORITY-CHECK OBJECT 'S_TCODE' ID 'TCD' FIELD 'ST04'.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_ds4_basis_query.
    ENDIF.

    TRY.
        DATA(statement) = NEW cl_sql_statement( ).
        result = statement->execute_query(
          |SELECT HOST, PORT, VOLUME_ID, TYPE, PATH, TOTAL_READ_SIZE, TOTAL_WRITE_SIZE, TOTAL_READ_TIME, TOTAL_WRITE_TIME | &&
          |FROM SYS.M_VOLUME_IO_TOTAL_STATISTICS WHERE TYPE IN ('DATA','LOG') | &&
          |ORDER BY HOST, PORT, VOLUME_ID, TYPE, PATH LIMIT 500| ).
        result->set_param_table( REF #( rows ) ).
        result->next_package( 500 ).
        result->close( ).
      CATCH cx_sql_exception cx_parameter_invalid INTO DATA(failure).
        IF result IS BOUND.
          result->close( ).
        ENDIF.
        RAISE EXCEPTION TYPE zcx_ds4_basis_query
          EXPORTING previous = failure.
    ENDTRY.

    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( rows ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      DATA(paging) = io_request->get_paging( ).
      DATA(start_row) = paging->get_offset( ) + 1.
      DATA(page_size) = paging->get_page_size( ).
      DATA(end_row) = COND i( WHEN page_size < 0 THEN lines( rows )
                            ELSE nmin( val1 = lines( rows ) val2 = start_row + page_size - 1 ) ).
      IF start_row <= end_row.
        APPEND LINES OF rows FROM start_row TO end_row TO page.
      ENDIF.
      io_response->set_data( page ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
