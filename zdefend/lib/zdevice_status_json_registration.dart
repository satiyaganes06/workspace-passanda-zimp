import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/types.dart';

/// The device status handler registration object returned from ZDefend#addDeviceStatusJsonCallback:ZDeviceStatusJsonCallback.
///
/// This object can be used to de-register the handler when device status json updates are no longer required.
///
class ZDeviceStatusJsonRegistration {
 /// [callback] -  the callback implementation block tracked by this registration. nil is returned after calling ZDeviceStatusJsonRegistration#deregister.
  final ZDeviceStatusJsonCallback callback;

  final String? nonceString;

  ZDeviceStatusJsonRegistration(this.callback, {this.nonceString});

  
/// Remove the device status handler from receiving device status change events.
  void deregister() {
    ZDefendEngine().removeDeviceStatusJsonCallback(this);
  }
}
