
import 'dart:convert';
import 'zdefend_license_key_names.dart';
import 'internal/zevent.dart';


/// ZDefendDeveloper is the developer assist api to aid in development and debugging.
class ZDefendLicenseKeys {
  /// Remove all active simulated test threats.
  static Future<void> selectLicenseKey(ZDefendLicenseKeyNames name) async {
    var details = {'index': name.index};
    await ZEvent.submit('com.zimperium.api.license_key.name.select', arguments: jsonEncode(details));
  }
}
