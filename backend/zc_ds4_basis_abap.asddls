@EndUserText.label: 'ABAP response-time hit list'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_DS4_BASIS_ABAP_QUERY'
define custom entity ZC_DS4_BASIS_ABAP {
  key RankNumber : abap.int4;
  ProgramName : abap.char(40);
  TransactionCode : abap.char(20);
  EndDate : abap.dats;
  EndTime : abap.tims;
  ResponseMillis : abap.int8;
  CpuMillis : abap.int8;
}
