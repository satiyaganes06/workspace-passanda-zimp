import 'package:zdefend_flutter/policy/zdefend_policy_type.dart';
import 'package:intl/intl.dart';

/// A ZDefend policy description.
class ZDefendPolicy {
  /// The policy type. See [ZDefendPolicyType].
  final ZDefendPolicyType type;

  /// The policy download date and time.
  final DateTime downloadDate;

  /// The policy hash value that uniquely identifies the policy.
  final String hash;

  ZDefendPolicy(this.type, this.downloadDate, this.hash);

  /// The policy type name.  See [ZDefendPolicyType] for possible policy types.
  String get name {
    switch (type) {
      case ZDefendPolicyType.appSettings:
        return 'App Settings Policy';
      case ZDefendPolicyType.phishing:
        return 'Phishing Policy';
      case ZDefendPolicyType.privacy:
        return 'Privacy Policy';
      case ZDefendPolicyType.threat:
        return 'Threat Policy';
      case ZDefendPolicyType.knox:
        return 'Knox Policy';
      default:
        return 'Unknown Policy';
    }
  }

  /// The debug policy description.
  @override
  String toString() {
    var message = '$name $hash ';

    message += 'DownloadDate: ${DateFormat('y-MM-dd HH:mm:ss').format(downloadDate)}';

    return message;
  }
}
