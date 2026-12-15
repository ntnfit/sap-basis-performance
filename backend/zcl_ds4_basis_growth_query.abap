CLASS zcl_ds4_basis_growth_query DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
ENDCLASS.

CLASS zcl_ds4_basis_growth_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    TYPES: BEGIN OF footprint,
             tablename TYPE c LENGTH 128,
             perioddays TYPE i,
             fromutc TYPE c LENGTH 19,
             toutc TYPE c LENGTH 19,
             beforebytes TYPE int8,
             afterbytes TYPE int8,
             growthbytes TYPE int8,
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
          |WITH periods AS (SELECT 7 AS N FROM DUMMY UNION ALL SELECT 30 FROM DUMMY), | &&
          |snapshots AS (SELECT p.N, | &&
          |MAX(CASE WHEN s.SNAPSHOT_ID <= ADD_DAYS(CURRENT_UTCTIMESTAMP,-p.N) | &&
          |AND s.SNAPSHOT_ID >= ADD_DAYS(CURRENT_UTCTIMESTAMP,-p.N-1) THEN s.SNAPSHOT_ID END) AS BASELINE, | &&
          |MAX(CASE WHEN s.SNAPSHOT_ID >= ADD_DAYS(CURRENT_UTCTIMESTAMP,-1) THEN s.SNAPSHOT_ID END) AS LATEST | &&
          |FROM periods p CROSS JOIN "_SYS_STATISTICS"."GLOBAL_TABLE_PERSISTENCE_STATISTICS" s | &&
          |WHERE s.SCHEMA_NAME = CURRENT_SCHEMA | &&
          |AND (s.SNAPSHOT_ID >= ADD_DAYS(CURRENT_UTCTIMESTAMP,-1) OR | &&
          |s.SNAPSHOT_ID BETWEEN ADD_DAYS(CURRENT_UTCTIMESTAMP,-p.N-1) AND ADD_DAYS(CURRENT_UTCTIMESTAMP,-p.N)) | &&
          |GROUP BY p.N), | &&
          |sizes AS (SELECT s.TABLE_NAME,s.SNAPSHOT_ID,SUM(s.DISK_SIZE) AS BYTES | &&
          |FROM "_SYS_STATISTICS"."GLOBAL_TABLE_PERSISTENCE_STATISTICS" s | &&
          |WHERE s.SCHEMA_NAME = CURRENT_SCHEMA AND s.SNAPSHOT_ID IN | &&
          |(SELECT BASELINE FROM snapshots UNION SELECT LATEST FROM snapshots) | &&
          |GROUP BY s.TABLE_NAME,s.SNAPSHOT_ID) | &&
          |SELECT a.TABLE_NAME,p.N,TO_VARCHAR(p.BASELINE,'YYYY-MM-DD HH24:MI:SS'), | &&
          |TO_VARCHAR(p.LATEST,'YYYY-MM-DD HH24:MI:SS'),b.BYTES,a.BYTES,a.BYTES-b.BYTES AS GROWTH | &&
          |FROM snapshots p JOIN sizes a ON a.SNAPSHOT_ID=p.LATEST | &&
          |JOIN sizes b ON b.SNAPSHOT_ID=p.BASELINE AND b.TABLE_NAME=a.TABLE_NAME | &&
          |WHERE a.BYTES>b.BYTES ORDER BY GROWTH DESC,p.N,a.TABLE_NAME LIMIT 500| ).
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
