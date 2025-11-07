import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/internal/event_bus_registration.dart';
import 'package:zdefend_flutter/internal/listener_result.dart';
import 'package:zdefend_flutter/internal/zkvdb.dart';
import 'package:zdefend_flutter/internal/zlinked_function.dart';
import 'package:zdefend_flutter/internal/zlinked_function_v2.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/url_classification/zcontent_inspection_mode.dart';
import 'package:zdefend_flutter/zdevice_status.dart';
import 'package:zdefend_flutter/zdevice_status_json_registration.dart';
import 'package:zdefend_flutter/zdevice_status_registration.dart';
import 'package:zdefend_flutter/zlinked_function_registration.dart';
import 'package:zdefend_flutter/zlinked_function_registration_v2.dart';
import 'package:zdefend_flutter/zlogin_status.dart';

// ignore: unused_element
ZDefendEngine _engine = ZDefendEngine();

class ZDefendEngine {
  static final ZDefendEngine _instance = ZDefendEngine._internal();

  final List<ZDeviceStatusRegistration> _deviceStatusCallbacks = [];
  final List<ZDeviceStatusJsonRegistration> _deviceStatusJsonCallbacks = [];
  late final EventBusRegistration _deviceStatusListener;
  final ZLinkedFunction _linkedFunction = ZLinkedFunction();
  final ZLinkedFunctionV2 _linkedFunctionV2 = ZLinkedFunctionV2();

  ZDeviceStatus? _lastDeviceStatus;

  ZDeviceStatus? get lastDeviceStatus => _lastDeviceStatus;

  ZDefendEngine._internal() {
    _deviceStatusListener = ZEvent.listen('com.zimperium.device.status', _deviceStatusHandler);
  }

  shutdown() {
    ZEvent.unlisten(_deviceStatusListener);
    _linkedFunction.shutdown();
    _linkedFunctionV2.shutdown();
  }

  factory ZDefendEngine() {
    return _instance;
  }

  ZDeviceStatusRegistration addDeviceStatusCallback(ZDeviceStatusCallback callback) {
    ZDeviceStatusRegistration registration = ZDeviceStatusRegistration(callback);
    _deviceStatusCallbacks.add(registration);

    if(_isDeviceStatusAvailable()){
      ZDeviceStatus? finalStatus = _lastDeviceStatus;  
      if(finalStatus != null){
        registration.callback(finalStatus);
      }
    }
    return registration;
  }

  ZDeviceStatusJsonRegistration addDeviceStatusJsonCallback(ZDeviceStatusJsonCallback callback, {String? nonceString}) {
    ZDeviceStatusJsonRegistration registration = ZDeviceStatusJsonRegistration(callback, nonceString: nonceString);
    _deviceStatusJsonCallbacks.add(registration);

    if(nonceString != null && nonceString.isNotEmpty){
      JSONObject params = {
        'nonce': nonceString,
        'synchronous': true
      };
      ZEvent.submitForResponse('com.zimperium.api.update_nonce', jsonEncode(params), (String eventName, String eventDetails, String jResponse) {
        JSONObject responseDict = jsonDecode(jResponse);
        String base64 = responseDict["device_status_base64"] ?? "";
        String base64Sig = responseDict["signature"] ?? "";
        if(base64.isNotEmpty && base64Sig.isNotEmpty){
           registration.callback(base64, base64Sig);
        }
      });
    } else {
      ZDeviceStatus? finalStatus = _lastDeviceStatus;  
      if(finalStatus != null){
        registration.callback(finalStatus.base64Data, finalStatus.base64Sig);
      }
    }
    return registration;
  }

  void removeDeviceStatusCallback(ZDeviceStatusRegistration registration) =>
      _deviceStatusCallbacks.remove(registration);

  void removeDeviceStatusJsonCallback(ZDeviceStatusJsonRegistration registration) =>
      _deviceStatusJsonCallbacks.remove(registration);

  ZLinkedFunctionRegistration addUserEventListener(String name, ZLinkedFunctionCallback callback) => _linkedFunction.addListener(name, callback);
  Future<ZLinkedFunctionRegistrationV2> addUserEventListenerV2(String name, ZLinkedFunctionCallbackV2? callback, ZLinkedFunctionCallbackV2? mitigationCallback) async => _linkedFunctionV2.addListener(name, callback, mitigationCallback);
  

  void removeUserEventListener(ZLinkedFunctionRegistration registration) => _linkedFunction.removeListener(registration);
  void removeUserEventListenerV2(ZLinkedFunctionRegistrationV2 registration) => _linkedFunctionV2.removeListener(registration);

  bool _isDeviceStatusAvailable() {
    if (_lastDeviceStatus == null) {
      Timer(const Duration(seconds: 1), () {
        ZEvent.submit('com.zimperium.device.request_status_update');
      });
      return false;
    }
    return true;
  }

  void _deviceStatusHandler(String eventName, String json, ListenerResult callback) async {
    await doCallback(json);
  }
  
  String _decodeB64StringAndConvertToString(String b64String) {
    Uint8List decodedBytes = base64Decode(b64String);
    String decodedString = utf8.decode(decodedBytes);
    return decodedString;
  }

  Future<void> doCallback(String json) async {
    try {
      ZDeviceStatus status = ZDeviceStatus();
      JSONObject statusDict = jsonDecode(json);
      await status.create(json: statusDict , lastStatus: _lastDeviceStatus);
      _lastDeviceStatus = status;
      for (var callback in _deviceStatusCallbacks) {
        callback.callback(status);
      }

      if(_deviceStatusJsonCallbacks.isNotEmpty){
        String base64 = statusDict["device_status_base64"] ?? "";
        if(base64.isNotEmpty){
          String base64DecodedString = _decodeB64StringAndConvertToString(base64);
          JSONObject status = jsonDecode(base64DecodedString);
          String nonceString = status["nonce"] ?? "";

          for (var callback in _deviceStatusJsonCallbacks) {
            if(callback.nonceString == null || (nonceString.isNotEmpty && callback.nonceString != null && callback.nonceString == nonceString)){
              String signature = statusDict['signature'] ?? '';
              callback.callback(base64, signature);
            }
          }
        }
      }
    } catch (e) {
      log('Device Status callback exception: $e');
    }
  }

  // sonme static helpers.
  static Future<ZLoginStatus> getLoginStatus() async {
    try {
      JSONObject status = await ZEvent.submitForResponseAsync("com.zimperium.login.status", parse: true);
      switch (status['login']) {
        case 'logged_in':
          return ZLoginStatus.loggedIn;

        case 'authenticating':
          return ZLoginStatus.authenticating;

        default:
          return ZLoginStatus.loggedOut;
      }
    } catch (error) {
      log('sendLoginStateToListenerException: $error');
      return ZLoginStatus.loggedOut;
    }
  }

  static Future<ZContentInspectionMode> getContentInspectionMode() async {
    bool enabled = await ZKVDB.getValue("com.zimperium.zdetection.content_filter.enabled", false);

    return enabled ? ZContentInspectionMode.contentFiltering : ZContentInspectionMode.phishing;
  }

  static Future<void> mitigateWebThreats() async {
    try {
      JSONObject params = {'url': '*'};
      await ZEvent.submit('com.zimperium.threat.mitigate_by_url', arguments: jsonEncode(params));
      // ignore: empty_catches
    } catch (error) {
      log(error.toString());
    }
  }

  Future<void> logout() {
    return ZEvent.submit('com.zimperium.logout');
  }
}
