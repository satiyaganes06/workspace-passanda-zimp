import 'package:zdefend_flutter/internal/zdefend_engine.dart';
import 'package:zdefend_flutter/zlinked_function_event.dart';

typedef ZLinkedFunctionCallbackV2 = void Function(ZLinkedFunctionEvent event);


/// The linked function registration object returned from {@link ZDefend#registerLinkedFunction(String, ZLinkedFunctionV2, ZLinkedFunctionV2)}.
/// This object can be used to de-register this function when the linked function is no longer required.
class ZLinkedFunctionRegistrationV2 {

  int? regId;

  /// The active callback for this registration. 
  final ZLinkedFunctionCallbackV2? linkedFunction;

  /// The mitigation callabck for this registration.
  final ZLinkedFunctionCallbackV2? mitgateFunction;

  // The label this linked function was registered with.
  final String label;

  ZLinkedFunctionRegistrationV2(this.regId, this.label, this.linkedFunction, this.mitgateFunction);

  /// Remove this linked function registration.
  void deregister() { 
    ZDefendEngine().removeUserEventListenerV2(this);
  }
}