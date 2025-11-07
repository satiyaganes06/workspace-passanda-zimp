import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/types.dart';

/// The device status handler registration object returned from [ZDefend#addDeviceStatusCallback.ZDeviceStatusCallback].
///
/// This object can be used to de-register the handler when device status updates are no longer required.
///
class ZDeviceStatusRegistration {
  /// The [ZDeviceStatusCallback] for this registration.
  final ZDeviceStatusCallback callback;

  ZDeviceStatusRegistration(this.callback);

  /// Remove the device status handler from receiving device status change events.
  void deregister() {
    ZDefendEngine().removeDeviceStatusCallback(this);
  }
}
