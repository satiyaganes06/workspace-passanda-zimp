import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zdefend_flutter/zdefend.dart';
import 'package:zdefend_flutter/zlinked_function_event.dart';
import 'package:zdefend_flutter/zlinked_function_registration_v2.dart';
import 'package:zdefend_showcase_sample/alerts/simulate_threat_alert.dart';
import 'package:zdefend_showcase_sample/helpers.dart';

class LinkedFunctionsView extends StatefulWidget {
  const LinkedFunctionsView({super.key});

  @override
  State<StatefulWidget> createState() => _LinkedFunctionsViewState();
}

class _LinkedFunctionsViewState extends State<LinkedFunctionsView> {
  String message = '';
  ZLinkedFunctionRegistrationV2? linkedFunction;
  
  final ScrollController _scrollController = ScrollController();

  @override void dispose() {
    linkedFunction?.deregister();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(onPressed: () => _onRegisterLinkedFunction(context), child: const Text('Regstier Linked Function')),
        TextButton(onPressed: () => _onSimulateThreat(context), child: const Text('Simulate Threat')),
        TextButton(onPressed: () => _onMitigateThreat(), child: const Text('Mitigate Threat')),
        Expanded(child: SingleChildScrollView(controller: _scrollController, child: Text(message)))
      ],
    );
  }

  void _onRegisterLinkedFunction(BuildContext context) async {
    _addMessage('registering linked function: LINKED FUNCTION');
    // lets go register a function.
    await ZDefend.registerLinkedFunctionV2("LINKED FUNCTION", _onLinkedFunction, _onMitigatedFunction);
  }

  void _onSimulateThreat(BuildContext context) async {
    var threatID = await showDialog<int>(context: context, builder: (context) => const SimulateThreatAlert());

    if (threatID != null) {
      await ZDefendDeveloper.simulateTestThreat(threatID, buildForensics(threatID));
      _addMessage('simulateThreat: >> threat id $threatID submitted');
    }
  }

  void _onMitigateThreat() {
    _addMessage('mitigating simulated threats');
    ZDefendDeveloper.mititgateSimulatedThreats();
  }

  void _addMessage(String newMessage) {
    String updatedMessage = '\n<=====================>\n';
    updatedMessage += newMessage;

    setState(() {
      message += updatedMessage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      });
    });
  }

  String _buildThreatDetails(ZDefendThreat threat) {
    String time = DateFormat('y-MM-dd HH:mm:ss').format(threat.attackTime);
    String details = '';

    details += threat.isMitigated ? '--- mitigated threat' : '+++ new threat';
    details += '  $time >> ${threat.severity.name} >> ${threat.localizedName}';
    details += '\n    uuid:${threat.uuid}';

    if (threat.isSimulated) {
      details += '\n    simulated threat: YES';
    }

    if (threat.url.isNotEmpty) {
      details += '\n    url: ${threat.url}';
    }

    details += '\n    vector: ${threat.vector}';

    if (threat.appName.isNotEmpty) {
      details += '\n    app: ${threat.appName}';
    }

    if (threat.packageName.isNotEmpty) {
      details += '\n    pkg: ${threat.appName}';
    }

    if (threat.profileName.isNotEmpty) {
      details += '\n    profileName: ${threat.profileName}';
    }

    details += '\n    sum: ${threat.localizedDetails()}';
    details += '\n    alert: ${threat.localizedAlertText()}';
    details += '\n    localized Resolution: ${threat.localizedResolution}';
    details += '\n    localized getResolution(false): ${threat.getLocalizedResolution(false)}';
    details += '\n    localized getResolution(true): ${threat.getLocalizedResolution(true)}';

    return details;
  }

  String _buildEventMessage(ZLinkedFunctionEvent event) {
    var message = "";
    String time = DateFormat('y-MM-dd HH:mm:ss').format(event.deviceStatus.statusDate);

    message += ' label: ${event.label}\n';
    message +=
        ' eventType: ${event.eventType == ZLinkedFunctionEventType.activatedLinkFunction ? "linked function" : "mitgated function"}\n';
    message += ' deviceStatus: \n';
    message += '   date: $time\n';
    message += ' relatedThreats: ';

    for (var threat in event.relatedThreats) {
      message += _buildThreatDetails(threat);
    }

    return message;
  }

  void _onLinkedFunction(ZLinkedFunctionEvent event) {
    var message = 'onLinkedFunction callback:\n';
    message += _buildEventMessage(event);

    _addMessage(message);
  }

  void _onMitigatedFunction(ZLinkedFunctionEvent event) {
    var message = 'onMitigatedFunction callback:\n';
    message += _buildEventMessage(event);

    _addMessage(message);
  }
}
