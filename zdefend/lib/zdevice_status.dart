import 'dart:convert';
import 'package:collection/collection.dart';

import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/zdevice_status_compression_type.dart';
import 'package:zdefend_flutter/zlogin_error.dart';
import 'package:zdefend_flutter/policy/zdefend_policy.dart';
import 'package:zdefend_flutter/zlogin_status.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/policy/zdefend_policy_type.dart';

import 'threat/zdefend_threat.dart';

/// The device status describing the ZDefend state when the status event occurred. See {@link ZDeviceStatusCallback}.
///
/// The device status is updated when new policies are processed, device threats are generated and mitigated, and the device login status changes.
///
/// The device status provides the base64 encoded status and the digital signature that can be used to verify the event authenticity.
class ZDeviceStatus {
  List<ZDefendThreat> _activeNewThreats = [];
  List<ZDefendThreat> _mitigatedNewThreats = [];

  ///The device status generation time/date.
  late final DateTime statusDate;

  /// Get the base64 encoded device status. This is the base64 encoding of the json key/value pairs describing this device status. The base64 string can be authenticated using the digital signature, see {@link #getBase64Signature()}.
  late final String base64Data;

  /// Get the base64 device status digital signature. See {@link #getBase64()}.
  late final String base64Sig;

  /// Get the login status.
  late final ZLoginStatus loginStatus;

  late final ZLoginError logInLastError;

  // Get noonce string
  late final String nonce;

  /// The device status policies.
  late final List<ZDefendPolicy> policies;

  /// Get the threats in the device device status. The threat list will include all new, active and previous threats including mitigated threats.
  late final List<ZDefendThreat> allThreats;

  /// The initial scan progress percentage. The initial scan starts immediately after ZDefend login.
  /// return 0 as the scan is starting,
  /// return 1 to 99 of the current scan progress percentage, return 100 when the scan is complete.
  late final int initialScanProgressPercentage;

  /// The last login error. See {@link ZLoginError}.
  ///          LOGGED_IN is returned when loginStatus is LOGGED_IN.
  late final ZLoginError lastLoginError;

  /// The new non-mitigated threat list since the prior {@link ZDeviceStatus} event.
  List<ZDefendThreat> get activeNewThreats => _activeNewThreats;

  /// The new mitigated threat list since the prior {@link ZDeviceStatus} event.
  List<ZDefendThreat> get mitigatedNewThreats => _mitigatedNewThreats;

  /// The unique identifier of the device.
  late final String deviceId;

  /// The current ZDefend SDK version.
  late final String sdkVersion;

  /// Get the text excluded configuration state for this device status event. See ZDeviceStatus#excludeThreatText(boolean).
  /// Property is  true if the localized text has been excluded for this event.
  bool threatTextExcluded = false;

  /// policyStatusExcluded - Get the policy status excluded configuration state for this device status event. See ZDeviceStatus#excludePolicyStatus(boolean).
  /// Property is true if the policy status has been excluded for this event.
  bool policyStatusExcluded = false;

  /// compressedDeviceStatusBase64 - the compressed base64 encoded device status. This is the base64 encoding of the json key/value pairs
  /// describing this device status. The base64 string can be authenticated using the digital signature, see ZDeviceStatus#getBase64Signature.
  /// See #getCompressionType() for how this data is compressed.
  /// This property is nil if compression is set to COMPRESSION_TYPE_NONE. See #setCompressionType(CompressionType).
  /// Value is nil if
  String? compressedDeviceStatusBase64 = '';

  /// @property compressedDeviceStatusBase64Signature - the compressed base64 device status digital signature. See ZDeviceStatus#compressedDeviceStatusBase64.
  /// This property is nil if compression is set to COMPRESSION_TYPE_NONE. See #setCompressionType(CompressionType).
  String? compressedDeviceStatusBase64Signature = '';

  /// Get the compression type used for this device status event. See ZDeviceStatus#setCompressionType(ZDeviceStatusCompressionType).
  /// @return the data compression type used for #getCompressedBase64()}. COMPRESSION_TYPE_NONE is returned if compressed is not enabled.
  ZDeviceStatusCompressionType compressionType = ZDeviceStatusCompressionType.compressionTypeNone;

  Future<void> create({required JSONObject json, ZDeviceStatus? lastStatus}) async {
    base64Data = json['device_status_base64'] ?? '';
    base64Sig = json['signature'] ?? '';
    
    compressedDeviceStatusBase64 = json['compressed_device_status_base64'];
    compressedDeviceStatusBase64Signature = json['compressed_signature'];


    JSONObject deviceStatusConfig = json['config'] ?? {};
    if (deviceStatusConfig.isNotEmpty) {
      threatTextExcluded = deviceStatusConfig['exclude_text'] ?? false;
      policyStatusExcluded = deviceStatusConfig['exclude_policies'] ?? false;

      String compression = deviceStatusConfig['compression'] ?? '';
      if(compression.isNotEmpty){
        if(compression.contains('deflate')){
          compressionType = ZDeviceStatusCompressionType.compressionTypeDeflate;
        }
      }
    }

    var statusJSON = jsonDecode(utf8.decode(base64.decode(base64Data)));

    statusDate = DateTime.fromMillisecondsSinceEpoch(statusJSON['date']);
    loginStatus = await ZDefendEngine.getLoginStatus();
    lastLoginError = ZLoginError.fromStatus(loginStatus, statusJSON['login_last_error'] ?? '');

    nonce = statusJSON['nonce'] ?? '';

    _buildPolicies(statusJSON["policies"] ?? {});

    JSONList threats = statusJSON['threats'] ?? [];

    _processThreats(threats, lastStatus);
    initialScanProgressPercentage = statusJSON['scan_progress_percentage'] ?? 0;

    deviceId = statusJSON['device_id'] ?? '';
    sdkVersion = statusJSON['sdk_version'] ?? '';
  }

  void _buildPolicies(JSONObject policiesJSON) {
    if (policiesJSON.isNotEmpty) {
      policies = ZDefendPolicyType.values.map((type) {
        DateTime date = DateTime.fromMillisecondsSinceEpoch(policiesJSON["${type.value} Policy Date"]);
        String hash = policiesJSON["${type.value} Policy Hash"];
        return ZDefendPolicy(type, date, hash);
      }).toList();
    } else {
      policies = [];
    }
  }

  void _processThreats(JSONList threats, ZDeviceStatus? priorStatus){
    Map<String, ZDefendThreat> priorThreats = {};

    if(priorStatus != null){
      for(ZDefendThreat threat in priorStatus.allThreats){
        priorThreats[threat.uuid] = threat;
      }
    }

    allThreats = [];

    for(JSONObject threat in threats){
      final threatObj = ZDefendThreat(threat);
      allThreats.add(threatObj);

      if(threatObj.isMitigated){
        mitigatedThreats.add(threatObj);
      } else {
        activeThreats.add(threatObj);
      }

      if(!priorThreats.containsKey(threatObj.uuid) || priorThreats[threatObj.uuid]?.isMitigated != threatObj.isMitigated){
        if(threatObj.isMitigated){
          _mitigatedNewThreats.add(threatObj);
        } else {
          _activeNewThreats.add(threatObj);
        }
      }
    }
  }

  /// The non-mitigated only threats for the [ZDeviceStatus] event.
  List<ZDefendThreat> get activeThreats => allThreats.where((threat) => threat.isMitigated == false).toList();

  /// The mitigated only threat list for the [ZDeviceStatus] event.
  List<ZDefendThreat> get mitigatedThreats => allThreats.where((threat) => threat.isMitigated == true).toList();

  /// Get a specific device status policy.
  ///
  /// [type] the device policy requested. See [ZDefendPolicyType].
  ///
  /// Returns the [ZDefendPolicy]. null is returned if the requsted policy type is not recognized.
  ZDefendPolicy? getPolicy({required ZDefendPolicyType type}) {
    return policies.firstWhereOrNull((element) => element.type == type);
  }

  /// Configure the device status to exclude localized text from device status updates. Setting true will reduce the device status event size.
  /// This configuration is persistent for the current login.
  /// [excludeText] true to exclude localized text from status updates. The default configuration is false.
  static Future<void> excludeThreatText(bool excludeText) async {
    JSONObject updateDetails = {
      'update': {'exclude_text': excludeText}
    };
    return ZEvent.submit("com.zimperium.api.device_status.config", arguments: jsonEncode(updateDetails));
  }

  /// Configure the device status to exclude policy status from device status updates. Setting true will reduce the device status event size.
  /// This configuration is persistent for the current login.
  /// [excludePolicyStatus] true to exclude policy status from status updates. The default configuration is false.
  static Future<void> excludePolicyStatus(bool excludePolicyStatus) async {
    JSONObject updateDetails = {
      'update': {'exclude_policies': excludePolicyStatus}
    };
    return ZEvent.submit("com.zimperium.api.device_status.config", arguments: jsonEncode(updateDetails));
  }

  /// Configure the device status to produce compressed base64 device status. ZDeviceStatus#getCompressedBase64().
  /// By default compression is disabled and the type is set to COMPRESSION_TYPE_NONE.
  /// [type] the compression type use.
  static Future<void> setCompressionType(ZDeviceStatusCompressionType type) async {
    JSONObject updateDetails = {
      'update': {'compression': type == ZDeviceStatusCompressionType.compressionTypeDeflate ? "deflate" : "none"}
    };
    return ZEvent.submit("com.zimperium.api.device_status.config", arguments: jsonEncode(updateDetails));
  }
}
