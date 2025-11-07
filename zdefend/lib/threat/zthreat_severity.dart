/// The possible Threat severities.
enum ZThreatSeverity {
  //NOTE: These are ordered in priority. If there ever becomes a SUPER_CRITICAL, please put it at the
  //      end and not the beginning.
  hidden('HIDDEN'),
  low('LOW'),
  important('IMPORTANT'),
  critical('CRITICAL');

  const ZThreatSeverity(this.value);
  final String value;
}
