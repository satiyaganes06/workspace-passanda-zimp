import 'package:zdefend_flutter/threat/zdefend_threat.dart';
import 'package:zdefend_flutter/url_classification/zcontent_inspection_mode.dart';

class ZDefendURLClassificationResult {
  final String url;
  final ZDefendThreat? threat;
  final ZContentInspectionMode contentInspectionMode;

  const ZDefendURLClassificationResult({required this.url, this.threat, required this.contentInspectionMode});

  bool get isSafe => threat == null;
  String get _ruleName => threat?.json['internalName'] ?? '';
  bool get isPhising => threat != null && _ruleName.startsWith('zphish_');
  String get contentCategory => threat?.threatCategory ?? '';

  @override
  String toString() {
    return isSafe ? '$url - SAFE' : '$url\n$threat';
  }
}
