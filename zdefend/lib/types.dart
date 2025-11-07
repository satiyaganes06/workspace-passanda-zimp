import 'package:zdefend_flutter/threat/zdefend_threat.dart';
import 'package:zdefend_flutter/zdevice_status.dart';

/// ZDeviceStatusJsonCallback is the handler for receiving device status json updates.
///
/// A block implementing this interface is required for receiving device status json updates. See ZDefend#addDeviceStatusJsonCallback:ZDeviceStatusJsonCallback for registering the custom handler implementation.
///
/// [deviceStatusJsonBase64]deviceStatusJsonBase64 the base64 encoded device status json string.
/// [base64Signature] the base64 device status digital signature.
typedef ZDeviceStatusJsonCallback = void Function(String deviceStatusJsonBase64, String base64Signature);


typedef ZDeviceStatusCallback = void Function(ZDeviceStatus);
typedef ZLinkedFunctionCallback = void Function(String, ZDefendThreat?);
typedef JSONObject = Map<String, dynamic>;
typedef JSONList = List<dynamic>;
