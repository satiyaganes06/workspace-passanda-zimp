import 'dart:convert';
import 'dart:developer';

import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/internal/zkvdb.dart';
import 'package:zdefend_flutter/types.dart';

/// The possible setRuleLevel values, see {@link #setRuleLevel(ZDefendRuleLevel)}.
enum ZDefendRuleLevel {
  beta('beta'),
  prodocution('production');

  const ZDefendRuleLevel(this.level);
  final String level;
}

/// ZDefendDeveloper is the developer assist api to aid in development and debugging.
class ZDefendDeveloper {

  /// Simulate a threat for testing. Refer to ZDefend documentation for details.
  ///
  /// [threatID] the threat identifier to simulate.
  /// [forensics] the threat forensic details.
  static Future<void> simulateTestThreat(int threatID, JSONObject forensics) async {
    try {
      JSONObject details = {'legacyThreatId': threatID};

      details['forensicJson'] = jsonEncode(forensics);
 
      await ZEvent.submit('com.zimperium.api.internal.simulate_threat', arguments: jsonEncode(details));
      // ignore: empty_catches
    } catch (e) {
      log(e.toString());
    }
  }

  /// Remove all active simulated test threats.
  static Future<void> mititgateSimulatedThreats() async {
    await ZEvent.submit('com.zimperium.api.internal.remove_simulated_threats');
  }

  /// Set the rule run level to production or beta rules. This developer API allows testing using beta
  /// run rules. Setting the rule level is persistent across application restarts.
  ///
  /// [level] the rule level to in effect.
  static Future<void> setRuleLevel(ZDefendRuleLevel ruleLevel) async {
    ZKVDB.setValue('com.zimperium.zdd.rule_level', ruleLevel.level, db: 'advcfg');
  }
}
