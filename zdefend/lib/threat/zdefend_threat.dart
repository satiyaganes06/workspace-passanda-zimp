import 'dart:convert';

import 'package:zdefend_flutter/threat/zthreat_severity.dart';
import 'package:zdefend_flutter/types.dart';

/// ZDefendThreat contains all of the information needed to determine what threat was encountered.
/// There are also methods for retrieving the localized threat names and descriptions in human readable format.
/// See [ZDeviceStatus].
class ZDefendThreat {
  final JSONObject _threat;
  final JSONObject _forensic;
  final JSONObject _jsonLang;

  ZDefendThreat(JSONObject json)
      : _threat = json,
        _jsonLang = json["lang_description"] ?? {},
        _forensic = jsonDecode(json['forensicJson'] ?? '{}');

  /// Get the App name of an App threat.
  /// Return empty string if the Label is not available.
  String get appName => _forensic['server_ooc_detail']?['app_name'] ??
                        _forensic['server_suspicious_ipa_detail']?['app_name'] ??
                        _forensic['app_name'] ?? 
                        _forensic['Process'] ??
                        _forensic['Application'] ??
                        _forensic['SideloadedAppName'] ??
                        '';
                        

  /// Get the date and time of the threat detection.
  DateTime get attackTime => DateTime.fromMillisecondsSinceEpoch((_threat['threatTime'] ?? 0) * 1000);

  /// Get the internal threat name.
  String get internalName => _jsonLang['internalLocalizationName'] ?? '';

  /// Get the internal threat ID.
  int get internalThreatID => _threat['legacyThreatId'] ?? 0;

  /// Get the threat key/value pair set describing this threat.
  JSONObject get json => _threat;

  /// Get the localized name of the threat reported (example, "ARP MITM", "SSL STRIP", "TCP SCAN", etc).
  String get localizedName => _jsonLang['deviceName'] ?? _threat['internalName'] ?? '';

  /// Get the localized threat resolution message. This is the same as calling [getLocalizedResolution(boolean)] with false.
  String get localizedResolution => _jsonLang['deviceResolution'] ?? '';

  /// Get the package name of an App threat.
  /// Return empty string if the Label is not available.
  String get packageName => _forensic['server_ooc_detail']?["package"] ?? 
                            _forensic['server_suspicious_ipa_detail']?['package'] ?? 
                            _forensic['package'] ??
                            _forensic['SideloadedAppPackage'] ?? 
                            _forensic['AppPackageName'] ?? 
                            _forensic['Application'] ?? 
                            '';

  /// Get the severity of the threat reported, see {@link ZThreatSeverity}.
  ZThreatSeverity get severity => ZThreatSeverity.values
      .firstWhere((item) => item.value == (_threat["severity"] ?? ''), orElse: () => ZThreatSeverity.hidden);

  /// Get the SSID of the access point when the attack was detected. Only present when the device was connected to a wifi network.
  /// Return empty string if the Label is not available.
  String get ssid => _forensic["ssid"] ?? '';

  /// Get the URL of a web threat.
  /// Return empty string if the Label is not available.
  String get url => _forensic["SuspectedUrl"] ?? '';

  /// Get the unique threat UUID value. Each generated threat will have a unique UUID that can be used to identify the specific threat.
  String get uuid => _threat['uuid'] ?? '';

  /// Get the threat vector description.
  ///
  /// Returns the threat vector description string of the following possible values (new entries may be added dynamically):
  ///   "DEVICE" - for device related threats
  ///   "NETWORK" - for network related threats
  ///   "APP" - for application related threats
  ///   "WEB" - for URL scan and content inspection related threats
  ///   "TRACKER" - for tracker related threats (e.g. AirTag)
  String get vector => _jsonLang['vector'] ?? '';

  /// Represent whether a threat has been mitigated.
  bool get isMitigated => _threat["mitigated"] ?? false;

  /// Represent whether a threat is a simulated test threat.
  bool get isSimulated => (_threat['internalName'] ?? '') == 'simulated_threat';

  String get threatCategory => _forensic['localized_category_name'] ?? '';

  String get malwareFamily {
    String name = malwareName;

    var parts = name.split('.');

    if (parts.isNotEmpty) {
      return parts[0];
    }

    return name;
  }

  String get malwareName => _forensic['MalwareThreatName'] ?? '';

  String get sideloadedAppDeveloper => _forensic['SideloadedAppDeveloper'] ?? '';

  //
  // Get the name of the suspicious profile threat.
  //
  // Returns the profile name. return an empty string if the Label is not available.
  String get profileName {
    JSONObject profileDetails;

    if (_forensic['server_untrusted_profile_detail'] != null) {
      profileDetails = _forensic["server_untrusted_profile_detail"] ?? {};
    } else if (_forensic['server_suspicious_profile_detail'] != null) {
      profileDetails = _forensic["server_suspicious_profile_detail"] ?? {};
    } else {
      return '';
    }

    return profileDetails['profile_name'] ?? '';
  }

  /// Get the localized (configurable) alert string. The alert string can be configured in zConsole.
  ///
  /// [html] when true return alert string without stripping html elements. Defaults to false
  String localizedAlertText({bool html = false}) {
    String alertText = _jsonLang['deviceAlert'] ?? '';

    if (!html) {
      alertText = _removeHTML(alertText);
    }

    return alertText;
  }

      
  /// Get the localized threat resolution message allowing from HTML stripping.
  /// 
  /// @param returnHtml when true return the message string without stripping html elements.
  ///
  /// @return the threat resolution message string.
  String getLocalizedResolution(bool returnHtml) {
    String resolution = _jsonLang['deviceResolution'] ?? '';
    if(!returnHtml) {
      resolution = _removeHTML(resolution);
    }
    return resolution;
  }

  /// Get the localized (configurable) description of the attack allowing from HTML stripping.
  ///
  /// [html] when true return description string without stripping html elements. Defaults to false.
  String localizedDetails({bool html = false}) {
    String details = _jsonLang['deviceDetailV5'] ?? '';

    if (!html) {
      details = _removeHTML(details);
    }

    return details;
  }

  /// The user-configured alert button link.
  /// The alert button link can be configured in zConsole.
  String get localizedAlertButtonLink {
    return _jsonLang['deviceAlertLink'] ?? '';
  }

  /// The user-configured alert button string.
  /// The alert button string can be configured in zConsole.
  String get localizedAlertButtonText {
    return _jsonLang['deviceAlertButton'] ?? '';
  }

  /// Get the threat debug description.
  @override
  String toString() {
    return localizedDetails();
  }

  String _removeHTML(String source) {
    return source.replaceAll('<br>', '\n').replaceAll(RegExp(r'<[^>]*>'), '');
  }
}
