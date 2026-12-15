@EndUserText.label: 'HANA table disk growth'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_DS4_BASIS_GROWTH_QUERY'
define custom entity ZC_DS4_BASIS_GROWTH {
  key TableName : abap.char(128);
  key PeriodDays : abap.int4;
  FromUtc : abap.char(19);
  ToUtc : abap.char(19);
  BeforeBytes : abap.int8;
  AfterBytes : abap.int8;
  GrowthBytes : abap.int8;
}
