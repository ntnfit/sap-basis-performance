CLASS zcl_ds4_basis_query DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.

CLASS zcl_ds4_basis_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA jobs TYPE STANDARD TABLE OF zi_ds4_basis_job WITH EMPTY KEY.
    AUTHORITY-CHECK OBJECT 'S_BTCH_ADM' ID 'BTCADMIN' FIELD 'Y'.
    IF sy-subrc <> 0.
      IF io_request->is_total_numb_of_rec_requested( ).
        io_response->set_total_number_of_records( 0 ).
      ENDIF.
      IF io_request->is_data_requested( ).
        io_response->set_data( jobs ).
      ENDIF.
      RETURN.
    ENDIF.
    IF io_request->is_total_numb_of_rec_requested( ).
      SELECT COUNT( * )
        FROM zi_ds4_basis_job WITH PRIVILEGED ACCESS
        INTO @DATA(total).
      io_response->set_total_number_of_records( total ).
    ENDIF.

    IF io_request->is_data_requested( ).
      DATA(paging) = io_request->get_paging( ).
      DATA(page_size) = paging->get_page_size( ).
      DATA(row_offset) = paging->get_offset( ).
      IF page_size < 0 OR page_size > 100.
        page_size = 100.
      ENDIF.
      IF page_size > 0.
        SELECT FROM zi_ds4_basis_job WITH PRIVILEGED ACCESS
          FIELDS *
          ORDER BY runtimeseconds DESCENDING, jobname, jobcount
          INTO TABLE @jobs
          UP TO @page_size ROWS OFFSET @row_offset.
      ENDIF.
      io_response->set_data( jobs ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
