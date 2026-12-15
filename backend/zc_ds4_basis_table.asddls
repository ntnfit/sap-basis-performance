@EndUserText.label: 'HANA Table Footprint'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_DS4_BASIS_TABLE_QUERY'
define custom entity ZC_DS4_BASIS_TABLE {
  key TableName : abap.char(128);
  RecordCount : abap.int8;
  MemoryBytes : abap.int8;
  DiskBytes : abap.int8;
}
