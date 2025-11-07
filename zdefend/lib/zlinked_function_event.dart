import 'package:zdefend_flutter/zdefend.dart';

enum ZLinkedFunctionEventType { 
  activatedLinkFunction,
  mitigatedLinkFunction
}
  
class ZLinkedFunctionEvent { 
  final String label;
  final ZLinkedFunctionEventType eventType;
  final ZDeviceStatus deviceStatus;
  late final List<ZDefendThreat> relatedThreats;

  ZLinkedFunctionEvent(this.label, this.eventType, this.deviceStatus, JSONList threats) { 
    relatedThreats = threats.map((e) => ZDefendThreat(e)).toList();
  }
}