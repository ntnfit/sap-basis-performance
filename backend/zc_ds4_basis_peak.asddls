@EndUserText.label: 'HANA hourly peaks and disk use'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_DS4_BASIS_PEAK_QUERY'
define custom entity ZC_DS4_BASIS_PEAK {
  key HostName : abap.char(64);
  key SampleHour : abap.char(16);
  CpuPeak : abap.int8;
  MemoryPeakBytes : abap.int8;
  DiskPeakBytes : abap.int8;
  DiskSizeBytes : abap.int8;
}
