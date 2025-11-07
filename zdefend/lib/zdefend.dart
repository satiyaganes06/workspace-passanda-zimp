import 'dart:convert';

import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/zdevice_status_json_registration.dart';
import 'package:zdefend_flutter/zdevice_status_registration.dart';
import 'package:zdefend_flutter/zlinked_function_registration.dart';
import 'package:zdefend_flutter/zlinked_function_registration_v2.dart';
export 'package:zdefend_flutter/types.dart';
export 'package:zdefend_flutter/zdefend_troubleshoot.dart';
export 'package:zdefend_flutter/zlog_type.dart';
export 'package:zdefend_flutter/zdevice_status.dart';
export 'package:zdefend_flutter/zlogin_status.dart';
export 'package:zdefend_flutter/threat/zdefend_threat.dart';
export 'package:zdefend_flutter/threat/zthreat_severity.dart';
export 'package:zdefend_flutter/zdefend_developer.dart';
export 'package:zdefend_flutter/zdevice_status_registration.dart';
export 'package:zdefend_flutter/url_classification/zcontent_inspection_mode.dart';
export 'package:zdefend_flutter/url_classification/zdefend_url_classification.dart';
export 'package:zdefend_flutter/url_classification/zdefend_url_classification_result.dart';

class ZDefend {
  static bool _initialized = false;

  static void _initialize() {
    if(!ZDefend._initialized) {
      ZDefend._initialized = true;
      ZDefend.startup();
      ZDefend.checkForUpdates();
      
    }
  }

  static void startup() {
    ZDefend._initialize();
  }
  static void shutdown() {
    ZDefend._initialize();
    ZDefendEngine().shutdown();
  }


  /// Set tracking id tags for threats and device events.
  /// Once id tags are set, they will be associated with device events and threats.
  /// Setting an id to null or empty string will remove the tracking ID.
  ///
  /// [id1]: tag1 string
  ///  [id2]: tag2 string
  ///
  /// An ArgumentError is thrown if any tracking ID length is greater than 128 characters.
  static Future<void> setTrackingIds(String? id1, String? id2) async {
    ZDefend._initialize();
    var maxIDLength = 128;
    var finalID1 = id1 ?? '';
    var finalID2 = id2 ?? '';

    if (finalID1.length > maxIDLength || finalID2.length > maxIDLength) {
      throw (ArgumentError('Tracking Id string lenght must be less than or equal to 128'));
    }

    JSONObject trackingIds = {'tracking_id_1': finalID1, 'tracking_id_2': finalID2};
    return ZEvent.submit("com.zimperium.zdefendx.update_tracking_id", arguments: jsonEncode(trackingIds));
  }

  /// Request the device check for ZDefend updates.
  ///
  /// The update check occurs asynchronous where any ZDefend updates will generate a ZDeviceStatusCallback. See [addDeviceStatusCallback(ZDeviceStatusCallback)].
  static Future<void> checkForUpdates() async {
    ZDefend._initialize();
    await ZEvent.submit('com.zimperium.rules.check_updates');
    await ZEvent.submit('com.zimperium.zdefendx.integrity.check');
  }

  /// Register a handler that will be called for updates to the ZDefend device status.
  ///
  /// Care must be taken not to leak activity contexts through this method. [ZDeviceStatusRegistration.deregister()] must be called before the deviceStatusCallback goes out of scope.
  ///
  /// You will get the current ZDeviceStatusCallback immediately returned when adding the callback.
  ///
  /// Device status callbacks are asynchronous for the following events: login status change, new threats, mitigated threats, policy updates.
  ///
  /// [deviceStatusCallback] - handler to be called for ZDefend device status updates. See [ZDeviceStatusCallback].
  ///
  /// Returns the registration object that can be used for de-registering the handeler. See [ZDeviceStatusRegistration].
  static ZDeviceStatusRegistration addDeviceStatusCallback(ZDeviceStatusCallback callback) {
    ZDefend._initialize();
    return ZDefendEngine().addDeviceStatusCallback(callback);
  }

/// Register a handler that will be called for updates to the ZDefend device status.
/// You will get the current ZDeviceStatusJsonCallback immediately returned when adding the callback.
/// Device status callbacks are asynchronous for the following events: login status change, new threats, mitigated threats, policy updates.
/// [callback] - handler to be called for ZDefend device status json updates. See ZDeviceStatusJsonCallback.
/// @return the registration object that can be used for de-registering the handler. See ZDeviceStatusJsonRegistration.
  static ZDeviceStatusJsonRegistration addDeviceStatusJsonCallback(ZDeviceStatusJsonCallback callback){
    ZDefend._initialize();
    return ZDefendEngine().addDeviceStatusJsonCallback(callback);
  }

  /// Register a sdk linked function that will run when a linked function with the label string is triggered.
  ///
  /// Linked functions are triggered from ZDefend events, e.g. a new Threat. Registering a linked function allows
  /// custom actions to execute for triggered events.
  ///
  /// [label] The linked function trigger label.
  /// [callback] The custom action function to run for the triggered event.
  ///
  /// Returns the registration object that can be used for de-registering the linked function, see {@link ZLinkedFunctionRegistration}.
  @Deprecated("Use registerLinkedFunctionV2")
  static ZLinkedFunctionRegistration registerLinkedFunction(String label, ZLinkedFunctionCallback callback) {
    ZDefend._initialize();
    return ZDefendEngine().addUserEventListener(label, callback);
  }

/// Register a sdk linked function that will run when a linked function with the label string is triggered.
/// <p/>
/// Linked functions are triggered from ZDefend events, e.g. a new Threat. Registering a linked function allows
/// custom actions to execute for triggered events.
/// Each registered linked function is triggered only when a trigger event label matches the registered linked function label.
/// <p/>
/// The registered actionFunction will be called one-time only when the first trigger event with a matching label becomes active.
/// Later trigger events after the first will not invoke the actionFunction unless all trigger events with the matching label have
/// been mitigated. If there is an active trigger event with matching label at the time the liked function is registered, the
/// actionFunction will be immediately called.
/// <p/>
/// The registered mitigateFunction will be called one-time only after the mitigation of every trigger event with a matching label.
/// <p/>
/// [label] The linked function trigger label.
/// [linkedFunction] The custom action function to run when a triggered event first becomes active.
/// [mitigatedFunction] The custom action function to run for the triggered event.
/// @return the registration object that can be used for de-registering the linked function, see ZLinkedFunctionRegistrationV2.
  static Future<ZLinkedFunctionRegistrationV2> registerLinkedFunctionV2(String label, ZLinkedFunctionCallbackV2? linkedFunction, ZLinkedFunctionCallbackV2? mitigatedFunction) async { 
    ZDefend._initialize();
    return ZDefendEngine().addUserEventListenerV2(label, linkedFunction, mitigatedFunction);
  }

   /// Set the SDK nonce string.
   /// 
   /// If the nonce string is set, the value will be included in the json details for all {@link ZDeviceStatus} events
   /// with the json key "nonce". The nonce string can be cleared by setting an empty string.
   /// After the nonce string is set with a non-empty value, a new {@link ZDeviceStatus} event will automatically be generated,
   /// see {@link ZDefend#addDeviceStatusCallback}.
   /// 
   /// [nonceString] the nonce string value or an empty string.
  static Future<void> setNonce(String nonceString) async { 
      ZDefend._initialize();  
      var arguments = jsonEncode({"nonce": nonceString});
      await ZEvent.submit("com.zimperium.api.update_nonce", arguments: arguments);
  }


/// Set the SDK nonce string and register a device status json callback for this nonce.
/// The set nonce string will be included in the json details for all future ZDeviceStatus events
/// with the json key "nonce".
/// After the nonce string is set, a new ZDeviceStatus event will be generated and delivered via the callback.
/// <p/>
/// The provided callback will only be called for device status events that contain the set nonceString. If the nonceString is
/// later changed, then the future device status events will not be delivered to the callback.
/// [nonceString] the nonce string value.
/// [callback] the device status json callback to deliver any device status with nonceString.
/// @return the registration object that can be used for de-registering the handler. See {@link ZDeviceStatusJsonRegistration}.
/// @Throws ArgumentError  if the nonceString is empty.
  static ZDeviceStatusJsonRegistration setNonceWithCallback(String nonceString, ZDeviceStatusJsonCallback callback){
    if(nonceString.isEmpty){
      throw ArgumentError('nonceString is empty');
    }
    ZDefend._initialize();
    return ZDefendEngine().addDeviceStatusJsonCallback(callback, nonceString: nonceString);
  }
}
