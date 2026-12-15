CLASS zcl_ds4_basis_abap_query DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.

CLASS zcl_ds4_basis_abap_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    TYPES: BEGIN OF workload,
             ranknumber TYPE i,
             programname TYPE c LENGTH 40,
             transactioncode TYPE c LENGTH 20,
             enddate TYPE d,
             endtime TYPE t,
             responsemillis TYPE int8,
             cpumillis TYPE int8,
           END OF workload.
    DATA rows TYPE STANDARD TABLE OF workload WITH EMPTY KEY.
    DATA page LIKE rows.
    DATA hits TYPE STANDARD TABLE OF swnchitlist WITH EMPTY KEY.

    AUTHORITY-CHECK OBJECT 'S_TCODE' ID 'TCD' FIELD 'ST03N'.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_ds4_basis_query.
    ENDIF.

    DATA(collect_date) = sy-datum - 1.
    CALL FUNCTION 'SWNC_COLLECTOR_GET_AGGREGATES'
      EXPORTING component = 'TOTAL'
                periodtype = 'D'
                periodstrt = collect_date
                factor = 1000
      TABLES hitlist_resptime = hits
      EXCEPTIONS no_data_found = 1
                 OTHERS = 2.
    IF sy-subrc > 1.
      RAISE EXCEPTION TYPE zcx_ds4_basis_query.
    ENDIF.
    DELETE hits WHERE mandt <> sy-mandt.
    SORT hits BY respti DESCENDING enddate DESCENDING endtime DESCENDING report tcode wpid.
    LOOP AT hits INTO DATA(hit) TO 200.
      APPEND VALUE #( ranknumber = lines( rows ) + 1
                      programname = hit-report
                      transactioncode = hit-tcode
                      enddate = hit-enddate
                      endtime = hit-endtime
                      responsemillis = hit-respti
                      cpumillis = hit-cputi ) TO rows.
    ENDLOOP.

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
