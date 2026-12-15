@EndUserText.label: 'HANA volume I/O totals'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_DS4_BASIS_IO_QUERY'
define custom entity ZC_DS4_BASIS_IO {
  key HostName : abap.char(64);
  key ServicePort : abap.int4;
  key VolumeId : abap.int4;
  key VolumeType : abap.char(16);
  key VolumePath : abap.char(512);
  ReadBytes : abap.int8;
  WriteBytes : abap.int8;
  ReadMicros : abap.int8;
  WriteMicros : abap.int8;
}
