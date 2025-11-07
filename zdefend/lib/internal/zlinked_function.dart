import 'dart:convert';
import 'dart:developer';

import 'package:zdefend_flutter/internal/listener_result.dart';
import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/threat/zdefend_threat.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/zlinked_function_registration.dart';
import 'package:collection/collection.dart';

import 'event_bus_registration.dart';

class ZLinkedFunction {
  final List<ZLinkedFunctionRegistration> _userEventCallbacks = [];
  late final EventBusRegistration _userEventListener;

  ZLinkedFunction() {
    _userEventListener = ZEvent.listen('com.zimperium.sdkresponse.FUNCTION_LABEL', _userEventHandler);
  }

  Future<void> _userEventHandler(String eventName, String json, ListenerResult callback) async {
    try {
      JSONObject details = jsonDecode(json);
      String? responseArgument = details['responseArgument'];
      if (responseArgument == null) {
        return;
      }

      var parameters = {"uuid": details['threat']?['uuid']};

      JSONObject result = await ZEvent.submitForResponseAsync('com.zimperium.threat.get',
          arguments: jsonEncode(parameters), parse: true);

      var availableCallbacks = _userEventCallbacks.where((element) => element.label == responseArgument);

      var threat = ZDefendThreat(result);

      if (availableCallbacks.isNotEmpty) {
        for (var callback in availableCallbacks) {
          callback.function(callback.label, threat);
        }
      }
    } catch (e) {
      log('sdk linked function _userEventHandler exception: $e');
    }
  }
  
ZLinkedFunctionRegistration addListener(String name, ZLinkedFunctionCallback callback) {
    ZLinkedFunctionRegistration registration = ZLinkedFunctionRegistration(name, callback);
  
    var lastDeviceStatus = ZDefendEngine().lastDeviceStatus;
    var foundThreat = lastDeviceStatus?.activeThreats.firstWhereOrNull((threat) { 
        JSONObject details = threat.json;
        String? functionLabel = details['FUNCTION_LABEL'];

        if (functionLabel != null && functionLabel == name) { 
          if ((functionLabel?.isNotEmpty ?? false)) {
            return true;
          }
        }

        return false;
    });

    if (foundThreat != null) {
        callback(name, foundThreat);
    }

    _userEventCallbacks.add(registration);

    return registration;
  }

  void removeListener(ZLinkedFunctionRegistration registration) => _userEventCallbacks.remove(registration);

  void shutdown() {
    ZEvent.unlisten(_userEventListener);
  }
}
