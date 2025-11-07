import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:zdefend_flutter/zdefend.dart';
import 'package:intl/intl.dart';
import 'package:zdefend_flutter/zdefend_license_key_names.dart';
import 'package:zdefend_flutter/zdefend_license_keys.dart';
import 'package:zdefend_flutter/zdevice_status_json_registration.dart';
import 'package:zdefend_showcase_sample/alerts/nonce_alert.dart';
import 'package:zdefend_flutter/zdevice_status_compression_type.dart';

class ZDefendView extends StatefulWidget {
  const ZDefendView({super.key});

  @override
  State<ZDefendView> createState() => _ZDefendViewState();
}

class _ZDefendViewState extends State<ZDefendView> {
  // listener..
  ZDeviceStatus? lastDeviceStatus;
  ZDeviceStatusRegistration? deviceStatusRegistration;

  ZDeviceStatusJsonRegistration? deviceStatusJsonRegistration;
  String? lastNonce;

  String message = '';
  final ScrollController _scrollController = ScrollController();

  final List<ZDefendLicenseKeyNames> licenseKeys = [];
  int selectedLicenseKey = 0;

  @override
  void initState() {
    licenseKeys.clear();
    for(final s in ZDefendLicenseKeyNames.values) {
      licenseKeys.add(s);
    }

    ZDefend.addDeviceStatusCallback(onDeviceStatusChange);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton(onPressed: () => ZDefend.checkForUpdates(), child: const Text('Check For Updates')),
            TextButton(onPressed: () => _showLogs(), child: const Text('Show Logs')),
            TextButton(onPressed: () => _onEnterNonce(context), child: const Text("Set nonce")),
            DropdownButton<String>(
              value: licenseKeys[selectedLicenseKey].value,
              icon: const Icon(Icons.arrow_downward),
              elevation: 16,
              style: const TextStyle(color: Colors.deepPurple),
              underline: Container(height: 2, color: Colors.deepPurpleAccent),
              onChanged: (String? value) {
                // This is called when the user selects an item.
                setState(() {
                  ZDefendLicenseKeyNames name = ZDefendLicenseKeyNames.values.first;

                  for(final n in licenseKeys) {
                    if(n.value == value!) {
                      name = n;
                      break;
                    }
                  }
                  int ix = licenseKeys.indexOf(name);
                  if(ix != selectedLicenseKey) {
                    selectedLicenseKey = ix;
                    ZDefendLicenseKeys.selectLicenseKey(name);
                  }
                });
              },
              items:
                licenseKeys.map<DropdownMenuItem<String>>((ZDefendLicenseKeyNames value) {
                  String name = value.value;
                  return DropdownMenuItem<String>(value: name, child: Text(name));
                }).toList(),
            )
          ],
        )),
        const SizedBox(width: 8),
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton(onPressed: () => _showPolicies(), child: const Text('Show Policies')),
            TextButton(onPressed: () => _troubleshoot(), child: const Text('Troubleshoot')),
            TextButton(onPressed: () => _toggleCompression(), child: _hasCompression() ? const Text('Disable Compression') : const Text('Enable Compression'))
          ],
        ))
      ]),
      Expanded(child: SingleChildScrollView(controller: _scrollController, child: Text(message)))
    ]);
  }

  void _onEnterNonce(BuildContext context) async { 
    var string = await showDialog<String>(context: context, builder: (context) => const NonceInputAlert());
    
    if (string != null) { 
      setSDKNonce(string);
    }
  }

  void setSDKNonce(String sdkNonce){
    if(deviceStatusJsonRegistration != null){
      deviceStatusJsonRegistration?.deregister();
      deviceStatusJsonRegistration = null;
    }

    lastNonce = sdkNonce;
    deviceStatusJsonRegistration = ZDefend.setNonceWithCallback(sdkNonce, (String deviceStatusJsonBase64, String base64Signature) {
        Uint8List decodedBytes = base64Decode(deviceStatusJsonBase64);
        String decodedString = utf8.decode(decodedBytes);
        JSONObject status = jsonDecode(decodedString);
        String nonceString = status["nonce"] ?? "";

        String updatedMessage = '****** nonce deviceStatusJson callback: ******\n';
        updatedMessage += 'nonceString: $nonceString \n';
        if(nonceString.isNotEmpty && nonceString == lastNonce){
          updatedMessage += 'deviceStatus nonce: matches the last session nonce!\n';
        }
        updatedMessage += '************';
      _addMessage(updatedMessage);
    });
  }

  void onDeviceStatusChange(ZDeviceStatus deviceStatus) {
    String time = DateFormat('y-MM-dd HH:mm:ss').format(deviceStatus.statusDate);

    String updatedMessage = 'onDeviceeStatus -> ${deviceStatus.loginStatus.name}';

    updatedMessage += '\ndate/time $time';
    // updatedMessage += '\nverification: ';
    // updatedMessage += verifySignature(deviceStatus.base64Signature, deviceStatus.base64Signature) ? 'true' : 'false';

    if (deviceStatus.loginStatus == ZLoginStatus.loggedIn) {
      updatedMessage += '\nscan progress %: ${deviceStatus.initialScanProgressPercentage}';
    } else {
      updatedMessage += '\nlast login error: ${deviceStatus.lastLoginError.name}';
    }
    
    updatedMessage += "\nnonce: ${deviceStatus.nonce}";

    updatedMessage += "\ndata size base64: ${deviceStatus.base64Data.length}";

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
      summary += _buildThreatSummary(threat);
    }

    return summary;
  }

  String _buildThreatSummary(ZDefendThreat threat) {
    String time = DateFormat('y-MM-dd HH:mm:ss').format(threat.attackTime);
    String details = '';

    details += threat.isMitigated ? '--- mitigated' : '+++';
    details += ' Threat: ';
    details += '$time >> ${threat.severity.name} >> ${threat.localizedName}';

    if (threat.url.isNotEmpty) {
      details += " >> url: ${threat.url}";
    }

    return details;
  }

  void _showLogs() async {
    var logs = await ZDefendTroubleshoot.getZLog();
    var unescape = HtmlUnescape();

    _addMessage('ZLogCallback ->\n${unescape.convert(logs)}');
  }

  void _showPolicies() {
    String policies = 'Device policies ->';

    if (lastDeviceStatus == null) {
      policies += '\n    Device status is not available to show policies';
    } else {
      for (var policy in lastDeviceStatus!.policies) {
        policies += '\n    ';
        policies += policy.toString();
      }
    }

    _addMessage(policies);
  }

  void _troubleshoot() async {
    JSONList logs = await ZDefendTroubleshoot.getTroubleShootDetails();
    var message = '';

    for (var log in logs) {
      message += log.toString();
    }

    _addMessage(message);
  }

  bool _hasCompression() {
    return (lastDeviceStatus?.compressionType != ZDeviceStatusCompressionType.compressionTypeNone);
  }
  
  void _toggleCompression() async {

    if (!_hasCompression()) {
      await ZDeviceStatus.excludePolicyStatus(true);
      await ZDeviceStatus.excludeThreatText(true);
      await ZDeviceStatus.setCompressionType(ZDeviceStatusCompressionType.compressionTypeDeflate);
      _addMessage('Compression enabled with policy status and threat text excluded.');
    } else {
      await ZDeviceStatus.excludePolicyStatus(false);
      await ZDeviceStatus.excludeThreatText(false);
      await ZDeviceStatus.setCompressionType(ZDeviceStatusCompressionType.compressionTypeNone);
      _addMessage('Compression disabled with policy status and threat text included.');
    }
  }
}



