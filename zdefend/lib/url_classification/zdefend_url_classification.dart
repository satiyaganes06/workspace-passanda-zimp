import 'dart:convert';

import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/threat/zdefend_threat.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/url_classification/zdefend_url_classification_result.dart';

class ZDefendURLClassification {
  static Future<ZDefendURLClassificationResult> classifyURL(String url) async {
    JSONObject parameters = {"url": url};
    JSONObject result = await ZEvent.submitForResponseAsync('com.zimperium.api.internal.scan_url',
        arguments: jsonEncode(parameters), parse: true);
    ZDefendThreat? threat;

    if (result['error'] != null) {
      throw result['error'];
    } else if (result['status'] == 'no_listeners') {
      throw 'no_listeners';
    } else if (result['threat'] != null) {
      threat = ZDefendThreat(result['threat']);
    }

    var contentInspectionMode = await ZDefendEngine.getContentInspectionMode();

    return ZDefendURLClassificationResult(url: url, contentInspectionMode: contentInspectionMode, threat: threat);
  }

  static Future<void> mitigateWebThreats() async {
    await ZDefendEngine.mitigateWebThreats();
  }
}
