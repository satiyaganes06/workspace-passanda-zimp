import 'dart:convert';
import 'dart:developer';

import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/zlog_type.dart';

///ZDefendTroubleshoot is the troubleshooting api to aid in development and debugging.
class ZDefendTroubleshoot {
  /// Request the device details to assist in troubleshooting.
  ///
  /// The device troubleshoot details request will asynchronously provide the details to the provided callback.
  /// Retunns the trouble shooting details as key value pairs.
  static Future<JSONList> getTroubleShootDetails() async {
    try {
      return await ZEvent.submitForResponseAsync('com.zimperium.advanced_troubleshoot.advanced_details', parse: true);
    } catch (e) {
      JSONList details = [];
      JSONObject error = {"key": "error", "val": e.toString()};
      details.add(error);

      return details;
    }
  }

  /// Request the current device ZLog contents.
  ///
  /// [type]: The type of log to request. Defaults to ZLogType.Normal.
  ///
  /// The device logs request will asynchronously provide the logs to the provided callback.
  /// Returns the requested device logs.
  static Future<String> getZLog({ZLogType type = ZLogType.normal}) async {
    try {
      JSONObject logs = await ZEvent.submitForResponseAsync("com.zimperium.public_log.get.text",
          arguments: jsonEncode({'type': type.name}), parse: true);

      return logs["ZLOG"] ?? '';
    } catch (e) {
      log('ZDefendTroubleshoot: getZLog callback exception ${e.toString()}');
    }

    return '';
  }
}
