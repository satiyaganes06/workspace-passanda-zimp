import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/types.dart';

/// The linked function registration object returned from {@link ZDefend#registerLinkedFunction(String, ZLinkedFunction)}.
///
/// This object can be used to de-register this function when the linked function is no longer required.
///
class ZLinkedFunctionRegistration {
  /// The [ZLinkedFunction] for this registration.
  final ZLinkedFunctionCallback function;

  /// The label for this registration.
  final String label;

  ZLinkedFunctionRegistration(this.label, this.function);

  /// Remove this linked function registration.
  void deregister() {
    ZDefendEngine().removeUserEventListener(this);
  }
}
