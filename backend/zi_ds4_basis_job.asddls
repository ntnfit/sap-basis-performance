@EndUserText.label: 'Basis monitoring - background job runtimes'
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZI_DS4_BASIS_JOB
  as select from tbtco
{
  key jobname as JobName,
  key jobcount as JobCount,
  intreport as ProgramName,
  strtdate as StartDate,
  strttime as StartTime,
  enddate as EndDate,
  endtime as EndTime,
  status as JobStatus,
  tstmp_seconds_between(
    dats_tims_to_tstmp( strtdate, strttime, abap_system_timezone( $session.client, 'NULL' ), $session.client, 'NULL' ),
    dats_tims_to_tstmp( enddate, endtime, abap_system_timezone( $session.client, 'NULL' ), $session.client, 'NULL' ),
    'NULL'
  ) as RuntimeSeconds
}
where strtdate <> '00000000' and enddate <> '00000000'
