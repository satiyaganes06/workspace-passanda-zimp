/// The possible request types for [ZDefend.getZLog(ZLogCallback, ZLogType)].
/// Use ZLOG_ALL to request all log messages.
enum ZLogType {
  all(-1),
  normal(0),
  phishing(1),
  vpn(2),
  ruleState(3),
  ruleDownload(4),
  ruleRun(5);

  final int type;
  const ZLogType(this.type);

  // The name of the log type.
  String get name {
    switch (this) {
      case ZLogType.all:
        return "ALL";
      case ZLogType.vpn:
        return "VPN";
      case ZLogType.phishing:
        return "PHISHING";
      case ZLogType.ruleState:
        return "RULE_STATE";
      case ZLogType.ruleDownload:
        return "RULE_DOWNLOAD";
      case ZLogType.ruleRun:
        return "RULE_RUN";
      case ZLogType.normal:
      default:
        return "NORMAL";
    }
  }
}
