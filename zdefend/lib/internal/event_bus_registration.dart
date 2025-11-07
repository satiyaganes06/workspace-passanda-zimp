import 'package:zdefend_flutter/internal/zevent.dart';

class EventBusRegistration {
  static final Finalizer<int> _finalizer = Finalizer((regid) => ZEvent.unlistenToId(regid));

  final int _regid;

  EventBusRegistration(this._regid) {
    _finalizer.attach(this, _regid, detach: this);
  }

  void unlisten() {
    ZEvent.unlistenToId(_regid);
    _finalizer.detach(this);
  }
}
