import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:zdefend_flutter/types.dart';
import 'package:zdefend_flutter/internal/cmessage.dart';
import 'package:zdefend_flutter/internal/event_bus_registration.dart';
import 'package:zdefend_flutter/internal/listener_result.dart';
import 'package:zdefend_flutter/internal/zname.dart';

typedef StrPtrT = Pointer<Utf8>;
typedef CallbackT = Void Function(Int64, StrPtrT, StrPtrT, StrPtrT);
typedef ListenT = Void Function(Int64, StrPtrT, StrPtrT, Pointer<Void>);
typedef ExceptionT = Void Function(Int64, StrPtrT);
typedef NotifyListenerT = Void Function(Pointer<Void>, StrPtrT);

typedef EventSubmitT = Void Function(Int64, Int64, StrPtrT, StrPtrT, Pointer<NativeFunction<ExceptionT>>);
typedef EventSubmitForResponseT = Void Function(Int64, Int64, StrPtrT, StrPtrT, Pointer<NativeFunction<CallbackT>>);
typedef EventListenT = Int64 Function(Int64, Int64, StrPtrT, Pointer<NativeFunction<ListenT>>);
typedef EventUnlistenT = Void Function(Int64);
typedef EventExecuteJobT = Void Function(Pointer<Void>, Int64);
typedef EventDisposeJobT = Void Function(Pointer<Void>, Int64);

class ZEvent {
  static late final DynamicLibrary _lib;
  static late final int Function(Pointer<Void>) _dartInitialize;
  static late final void Function(int, int, StrPtrT, StrPtrT, Pointer<NativeFunction<ExceptionT>>) _submit;
  static late final void Function(int, int, StrPtrT, StrPtrT, Pointer<NativeFunction<CallbackT>>) _submitForResponse;
  static late final int Function(int, int, StrPtrT, Pointer<NativeFunction<ListenT>>) _listen;
  static late final void Function(int) _unlisten;
  static late final void Function(Pointer<Void>, int) _executeJob;

  static late final ReceivePort _listenPort;
  static late final ReceivePort _callbackPort;

  static final Map<int, void Function(String, String, ListenerResult)> _listenersMap = {};
  static final Map<int, int> _listenerRegId = {};

  static final Map<int, void Function(String, String, String)> _callbackMap = {};

  static final Map<int, ReceivePort> _exceptionPorts = {};

  static final Map<int, StreamSubscription<dynamic>> _exceptionPortSubscriptions = {};
  static final Map<int, Completer<dynamic>> _submitCompleters = {};

  static late final StreamSubscription<dynamic> _listenSubscription;
  static late final StreamSubscription<dynamic> _callbackSubscription;

  static late final void Function(Pointer<Void>, int) _disposeJob;

  static late final void Function(Pointer<Void>, StrPtrT) _notifyListener;

  static bool _initialized = false;

  static int _lid = 0;
  static int _cid = 10000;

  static void notifyListener(int address, String value) {
    //print("dartapi notifyListener:will notify: $address, $value");
    init();
    Pointer<Void> p = Pointer.fromAddress(address);
    Pointer<Utf8> s = value.toNativeUtf8();
    _notifyListener(p, s);
    calloc.free(s);
  }

  static void shutdown() {
    _listenSubscription.cancel();
    _callbackSubscription.cancel();
    _exceptionPortSubscriptions.forEach((key, sub) {
      sub.cancel();
    });
    _exceptionPorts.forEach((key, port) {
      port.close();
    });

    _listenerRegId.forEach((reg, id) {
      _listenersMap.remove(id);
      _unlisten(reg);
    });
    _listenPort.close();
    _callbackPort.close();
  }

  static void init({String? libraryPath}) {
    if (_initialized) {
      return;
    }

    DynamicLibrary? mylib;

    if (libraryPath != null) {
      mylib = DynamicLibrary.open(libraryPath);
    }

    developer.log("Going to load ZDefend ...");
    if (mylib == null) {
      if (Platform.isMacOS || Platform.isIOS) {
        mylib = DynamicLibrary.process();
      } else if (Platform.isAndroid) {
        mylib = DynamicLibrary.open(ZName.name);
      } else if (Platform.isWindows) {
        mylib = DynamicLibrary.open('ZDefend.dll');
      } else {
        throw Exception("cannot load ZDefend!");
      }
    }
    _lib = mylib;

    _dartInitialize =
        _lib.lookup<NativeFunction<Int64 Function(Pointer<Void>)>>('d_zdevice_event_initialize').asFunction();
    _submit = _lib.lookup<NativeFunction<EventSubmitT>>('d_zdevice_event_submit').asFunction();
    _submitForResponse =
        _lib.lookup<NativeFunction<EventSubmitForResponseT>>('d_zdevice_event_submit_for_response').asFunction();
    _listen = _lib.lookup<NativeFunction<EventListenT>>('d_zdevice_event_listen').asFunction();
    _unlisten = _lib.lookup<NativeFunction<EventUnlistenT>>('d_zdevice_event_unlisten').asFunction();
    _executeJob = _lib.lookup<NativeFunction<EventExecuteJobT>>('d_zdevice_event_execute_job').asFunction();
    _disposeJob = _lib.lookup<NativeFunction<EventDisposeJobT>>('d_zdevice_event_dispose_job').asFunction();

    _notifyListener = _lib.lookup<NativeFunction<NotifyListenerT>>('d_zdevice_event_notify_listener').asFunction();
    _listenPort = ReceivePort();
    _callbackPort = ReceivePort();

    _dartInitialize(NativeApi.initializeApiDLData);

    _listenSubscription = _listenPort.listen((message) {
      Pointer<CMessage> msg = Pointer<CMessage>.fromAddress(message);

      int id = msg.ref.id;
      Pointer<Void> pointer = Pointer.fromAddress(msg.ref.pointer);
      _executeJob(pointer, id);
      _disposeJob(Pointer<Void>.fromAddress(message), id);
    });

    _callbackSubscription = _callbackPort.listen((message) {
      Pointer<CMessage> msg = Pointer<CMessage>.fromAddress(message);
      int id = msg.ref.id;
      Pointer<Void> pointer = Pointer.fromAddress(msg.ref.pointer);
      _executeJob(pointer, id);
      _disposeJob(Pointer<Void>.fromAddress(message), id);
    });

    _initialized = true;
  }

  static void _onListen(int id, Pointer<Utf8> eventName, Pointer<Utf8> eventDetails, Pointer<Void> notif) {
    final func = _listenersMap[id];
    if (func != null) {
      String en = eventName.toDartString();
      String ed = eventDetails.toDartString();
      //print("dartapi _onListen: $en, $ed");

      final ListenerResult lr = ListenerResult(notif.address);
      //print("DART: onListen: $en, $ed");
      func(en, ed, lr);
    } else {
      //print("dartapi _onListen: null func");
      final ListenerResult lr = ListenerResult(notif.address);
      lr.notify('');
    }
  }

  static void _onComplete(int id, Pointer<Utf8> value) {
    String error = value.toDartString();
    //print("dartapi _onComplete: $error");
    final comp = _submitCompleters[id];
    if (comp != null) {
      if (error.isEmpty) {
        comp.complete();
      } else {
        comp.completeError("error: $error");
      }
    }
  }

  static Future<void> submit(String name, {String arguments = '{}'}) async {
    init();
    Pointer<Utf8> sname = name.toNativeUtf8();
    Pointer<Utf8> sdetails = arguments.toNativeUtf8();

    int id = _cid;
    _cid++;

    Completer<dynamic> comp = Completer();
    _submitCompleters[id] = comp;

    ReceivePort port = ReceivePort();
    _exceptionPorts[id] = port;

    StreamSubscription<dynamic> sub = port.listen((message) {
      Pointer<CMessage> msg = Pointer<CMessage>.fromAddress(message);
      int id = msg.ref.id;
      Pointer<Void> pointer = Pointer.fromAddress(msg.ref.pointer);
      _executeJob(pointer, id);

      final sub = _exceptionPortSubscriptions[id];
      if (sub != null) {
        sub.cancel();
      }
      _exceptionPortSubscriptions.remove(id);
      final port = _exceptionPorts[id];
      if (port != null) {
        port.close();
      }
      _exceptionPorts.remove(id);

      _disposeJob(Pointer<Void>.fromAddress(message), id);
    });
    _exceptionPortSubscriptions[id] = sub;
    //print("Calling _submit($id, $sname, $sdetails)");
    _submit(port.sendPort.nativePort, id, sname, sdetails, Pointer.fromFunction(_onComplete));
    calloc.free(sname);
    calloc.free(sdetails);
    return comp.future;
  }

  static void unlisten(EventBusRegistration? reg) {
    reg?.unlisten();
  }

  static void unlistenToId(int reg) {
    //print("dartapi dart unlisten $reg");
    init();
    int? id = _listenerRegId[reg];
    if (id != null) {
      _listenersMap.remove(id);
      _listenerRegId.remove(reg);
      _unlisten(reg);
    }
  }

  static EventBusRegistration listen(String name, void Function(String, String, ListenerResult) listener) {
    //print("dartapi dart listen $name");
    init();
    Pointer<Utf8> pname = name.toNativeUtf8();

    int id = _lid;
    _lid++;
    int reg = _listen(_listenPort.sendPort.nativePort, id, pname, Pointer.fromFunction(_onListen));
    _listenersMap[id] = listener;
    _listenerRegId[reg] = id;

    calloc.free(pname);

    return EventBusRegistration(reg);
  }

  static void _onCallback(int id, Pointer<Utf8> eventName, Pointer<Utf8> eventDetails, Pointer<Utf8> response) {
    final func = _callbackMap[id];
    String a = eventName.toDartString();
    String b = eventDetails.toDartString();
    String c = response.toDartString();
    if (func != null) {
      func(a, b, c);
    }
    _callbackMap.remove(id);
  }

  static void submitForResponse(String name, String details, void Function(String, String, String) callback) {
    init();
    Pointer<Utf8> pname = name.toNativeUtf8();
    Pointer<Utf8> pdetails = details.toNativeUtf8();
    int id = _cid;
    _cid++;
    _callbackMap[id] = callback;

    _submitForResponse(_callbackPort.sendPort.nativePort, id, pname, pdetails, Pointer.fromFunction(_onCallback));
    calloc.free(pname);
    calloc.free(pdetails);
  }

  static Future<dynamic> submitForResponseAsync(String name, {String arguments = '{}', bool parse = false}) async {
    final Completer<dynamic> comp = Completer();

    submitForResponse(name, arguments, (String eventName, String eventDetails, String jResponse) {
      if ((eventName == "0e0r0r0o0r") && (eventDetails == "0e0x0c0e0p0t0i0o0n") && (jResponse[0] != '{')) {
        comp.completeError(jResponse);
      } else {
        if (parse == true) {
          if (jResponse.isEmpty) {
            comp.complete([]);
          } else {
            if (jResponse[0] == '[') {
              JSONList a = jsonDecode(jResponse);
              comp.complete(a);
            } else if (jResponse[0] == '{') {
              JSONObject o = jsonDecode(jResponse);
              comp.complete(o);
            } else {
              comp.completeError("non-parseable");
            }
          }
        } else {
          comp.complete(jResponse);
        }
      }
    });
    return comp.future;
  }
}
