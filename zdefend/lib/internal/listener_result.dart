import 'package:zdefend_flutter/internal/zevent.dart';

class ListenerResult {
  final int _pointer;
  ListenerResult(this._pointer);
  void notify(String value) {
    //print("dartapi ListenerResult:will notify: $_pointer, $value");
    ZEvent.notifyListener(_pointer, value);
  }
}
