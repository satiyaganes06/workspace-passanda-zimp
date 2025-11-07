import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zdefend_flutter/zdefend.dart';
import 'package:zdefend_showcase_sample/alerts/clasify_url_alert.dart';
import 'package:zdefend_showcase_sample/alerts/simulate_threat_alert.dart';
import 'package:zdefend_showcase_sample/alerts/tracking_id_alert.dart';
import 'package:zdefend_showcase_sample/helpers.dart';

class ThreatsView extends StatefulWidget {
  const ThreatsView({super.key});

  @override
  State<StatefulWidget> createState() => _ThreatsViewState();
}

class _ThreatsViewState extends State<ThreatsView> {
  String message = '';
  ZDeviceStatus? lastDeviceStatus;
  ZDeviceStatusRegistration? deviceStatusRegistration;

  final ScrollController _scrollController = ScrollController();

  @override void dispose() {
    deviceStatusRegistration?.deregister();

    super.dispose();
  }

  @override
  void initState() {
    ZDefend.addDeviceStatusCallback(onDeviceStatusChange);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.start, children: [
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton(onPressed: () => _onShowThreats(), child: const Text('Show Threats')),
            TextButton(onPressed: () => _onClassifyURL(context), child: const Text('Classify URL')),
            TextButton(onPressed: () => _onSimulate(context), child: const Text('Simulate'))
          ],
        )),
        const SizedBox(width: 8),
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton(onPressed: () => _setTrackingIDs(context), child: const Text('Set Tracking IDs')),
            TextButton(onPressed: () => _onMediateWebThreats(), child: const Text('Mitigate Web Threats')),
            TextButton(onPressed: () => _onMediateSimulatedThreats(), child: const Text('Mitigate Simulated')),
          ],
        ))
      ]),
      Expanded(child: SingleChildScrollView(controller: _scrollController, child: Text(message)))
    ]);
  }

  void onDeviceStatusChange(ZDeviceStatus deviceStatus) {
    String time = DateFormat('y-MM-dd HH:mm:ss').format(deviceStatus.statusDate);

    String updatedMessage = 'onDeviceStatus -> ${deviceStatus.loginStatus.name}';

    updatedMessage += '\ndate/time $time';

    if (deviceStatus.loginStatus == ZLoginStatus.loggedIn) {
      updatedMessage += '\nscan progress %: ${deviceStatus.initialScanProgressPercentage}';
    } else if (deviceStatus.loginStatus != ZLoginStatus.authenticating) {
      updatedMessage += '\nlast login error: ${deviceStatus.lastLoginError.name}';
    }

    if (lastDeviceStatus != null) {
      updatedMessage += _summarizeThreats(deviceStatus.activeNewThreats);
      updatedMessage += _summarizeThreats(deviceStatus.mitigatedNewThreats);
    } else {
      updatedMessage += _summarizeThreats(deviceStatus.allThreats);
    }

    lastDeviceStatus = deviceStatus;

    _addMessage(updatedMessage);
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

  String _summarizeThreats(List<ZDefendThreat> threats) {
    String summary = '';

    for (var threat in threats) {
      summary += '\n';
      summary += _buildThreatDetails(threat);
    }

    return summary;
  }

  String _buildThreatDetails(ZDefendThreat threat) {
    String time = DateFormat('y-MM-dd HH:mm:ss').format(threat.attackTime);
    String details = '';

    details += threat.isMitigated ? '--- mitigated threat' : '+++ new threat';
    details += ' $time >> ${threat.severity.name} >> ${threat.localizedName}';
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

  void _onShowThreats() {
    String message = 'onShowThreats ->';

    if (lastDeviceStatus != null) {
      for (var threat in lastDeviceStatus!.allThreats) {
        message += '\n';
        message += _buildThreatDetails(threat);
      }
    }

    return _addMessage(message);
  }

  void _setTrackingIDs(BuildContext context) async {
    var results = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) {
          return const TrackingIDAlert();
        });

    if (results != null && results.containsKey('ids')) {
      await ZDefend.setTrackingIds(results['ids'][0], results['ids'][1]);
      _addMessage('setTrackingIds: "${results['ids'][0]}, "${results['ids'][1]}"');
    }
  }

  void _onClassifyURL(BuildContext context) async {
    var url = await showDialog<String>(context: context, builder: (context) => const ClassifyURLAlert());

    _addMessage('classifyUrl: >> submitted');

    if (url != null) {
      var message = 'classifyURLResult:';

      try {
        var classification = await ZDefendURLClassification.classifyURL(url);
        message += classification.isSafe ? ' SAFE' : ' TRIGGERED';
        message += '\n   Content inspection mode: ${classification.contentInspectionMode.name}';

        if (!classification.isSafe) {
          if (classification.contentInspectionMode == ZContentInspectionMode.phishing) {
            message += '\n    isPhishing: ${classification.isPhising ? "YES" : "NO"}';
          } else {
            message += '\n    Category: ${classification.contentCategory}';
          }
        }

        message += '\n    ${classification.url}';

        if (!classification.isSafe) {
          message += _buildThreatDetails(classification.threat!);
        }
      } catch (error) {
        message += '\n    error: ${error.toString()}';
      }

      _addMessage(message);
    }
  }

  void _onSimulate(BuildContext context) async {
    var threatID = await showDialog<int>(context: context, builder: (context) => const SimulateThreatAlert());
    

    if (threatID != null) {
      await ZDefendDeveloper.simulateTestThreat(threatID, buildForensics(threatID));
      _addMessage('simulateThreat: >> threat id $threatID submitted');
    }
  }

  void _onMediateWebThreats() async {
    await ZDefendURLClassification.mitigateWebThreats();
    _addMessage('mitigateWebThreats: >> submitted');
  }

  void _onMediateSimulatedThreats() async {
    await ZDefendDeveloper.mititgateSimulatedThreats();
    _addMessage('mitigateSimulatedThreats: sent...');
  }
}

