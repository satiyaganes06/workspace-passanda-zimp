import 'dart:convert';

import 'package:zdefend_flutter/internal/listener_result.dart';
import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/zdevice_status.dart';
import 'package:zdefend_flutter/zlinked_function_event.dart';
import 'package:zdefend_flutter/zlinked_function_registration_v2.dart';

import '../types.dart';
import 'event_bus_registration.dart';

class ZLinkedFunctionV2 {
  final List<ZLinkedFunctionRegistrationV2> _userEventCallbacks = [];
  late final EventBusRegistration _userEventListener;
  late final EventBusRegistration _userEventMitigatedListener;
  ZLinkedFunctionV2() {
    _userEventListener = ZEvent.listen('com.zimperium.sdkresponse.FUNCTION_LABEL', _userEventHandler);
    _userEventMitigatedListener = ZEvent.listen('com.zimperium.sdkresponse.FUNCTION_LABEL.mitigate', _userEventHandler);
  }

  void removeListener(ZLinkedFunctionRegistrationV2 registration) {
    int regId = registration.regId ?? 0;
     _userEventCallbacks.remove(registration);
     registration.regId = null;
     ZEvent.submit("com.zimperium.sdksupport.FUNCTION_LABEL.unregister", arguments: jsonEncode({'reg_id': regId}));
  }

  Future<ZLinkedFunctionRegistrationV2> addListener(
      String name, ZLinkedFunctionCallbackV2? callback, ZLinkedFunctionCallbackV2? mitigationCallback) async {
    ZLinkedFunctionRegistrationV2 registration = ZLinkedFunctionRegistrationV2(0, name, callback, mitigationCallback);
    _userEventCallbacks.add(registration);

    JSONObject result = await ZEvent.submitForResponseAsync("com.zimperium.sdksupport.FUNCTION_LABEL.register",
        arguments: jsonEncode({'label': name}), parse: true);
    registration.regId = result["reg_id"];

    JSONList relatedThreats = result["related_threats"] ?? [];
    ZDeviceStatus? lastStatus = ZDefendEngine().lastDeviceStatus;

    if (callback != null && relatedThreats.isNotEmpty) {
      var deviceStatus = ZDeviceStatus();
      JSONObject deviceStatusDict = result['device_status'];
      await deviceStatus.create(json: deviceStatusDict, lastStatus: lastStatus);

      var event = ZLinkedFunctionEvent(
          registration.label, ZLinkedFunctionEventType.activatedLinkFunction, deviceStatus, relatedThreats);
      callback(event);
    }

    return registration;
  }

  void _userEventHandler(String eventName, String json, ListenerResult callback) async {
    var event = jsonDecode(json);
    var deviceStatus = ZDeviceStatus();
    String label = event["responseArgument"] ?? "";
    JSONList relatedThreats = event["related_threats"];
    JSONObject deviceStatusDict = event['device_status'];
    await deviceStatus.create(json: deviceStatusDict);
    bool mitigated = event['mitigated'] ?? false;

    var functionEvent = ZLinkedFunctionEvent(
        label,
        mitigated ? ZLinkedFunctionEventType.mitigatedLinkFunction : ZLinkedFunctionEventType.activatedLinkFunction,
        deviceStatus,
        relatedThreats);

    for (var callback in _userEventCallbacks) {
      if (callback.label == label) {
        // ensure this registration ID is included in the event registrations list, this avoids getting duplicate events in some circumstances
        List<int> eventRegs = event["registrations"].cast<int>() ?? [];
        if (eventRegs.contains(callback.regId)) {
          if (functionEvent.eventType == ZLinkedFunctionEventType.mitigatedLinkFunction &&
              callback.linkedFunction != null) {
            callback.mitgateFunction!(functionEvent);
          } else if (callback.linkedFunction != null) {
            callback.linkedFunction!(functionEvent);
          }
        }
      }
    }
  }

  void shutdown() {
    ZEvent.unlisten(_userEventListener);
    ZEvent.unlisten(_userEventMitigatedListener);
  }
}
