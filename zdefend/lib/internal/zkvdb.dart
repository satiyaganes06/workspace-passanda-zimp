import 'dart:convert';

import 'package:zdefend_flutter/internal/zevent.dart';
import 'package:zdefend_flutter/types.dart';

class ZKVDB {
  static setValue<T>(String key, T value, {String? db}) async {
    JSONObject params = {key: value};

    if (db != null) {
      params['_db'] = db;
    }

    await ZEvent.submit('com.zimperium.zdefendx.stat.update', arguments: jsonEncode(params));
  }

  static Future<T> getValue<T>(String key, T defaultValue, {String? db}) async {
    JSONObject params = {'stat_id': key};

    if (db != null) {
      params["_db"] = db;
    }

    var result = await ZEvent.submitForResponseAsync('com.zimperium.zdefendx.stat.retrieve',
        arguments: jsonEncode(params), parse: true);

    return result['stat_value'] ?? defaultValue;
  }
}
