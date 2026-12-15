@EndUserText.label: 'Basis background job runtimes'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_DS4_BASIS_QUERY'
define custom entity ZC_DS4_BASIS_JOB {
  key JobName : btcjob;
  key JobCount : btcjobcnt;
  ProgramName : btcrep;
  StartDate : abap.dats;
  StartTime : abap.tims;
  EndDate : abap.dats;
  EndTime : abap.tims;
  JobStatus : btcstatus;
  RuntimeSeconds : abap.dec(15,0);
}
