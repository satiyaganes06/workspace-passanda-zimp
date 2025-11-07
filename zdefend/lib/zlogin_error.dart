import 'package:collection/collection.dart';
import 'package:zdefend_flutter/zlogin_status.dart';

/// The possible login errors returned from [ZDeviceStatus.getLoginLastError()].
enum ZLoginError {
  none('SUCCEDED'),
  clientError('CLIENT_ERROR'),
  licenseExpired('LICENSE_EXPIRED'),
  licenseInvalid('LICENSE_INVALID'),
  connectionError('CONNECTION_ERROR'),
  licenseLimited('LICENSE_LIMITED'),
  serverError('UNAUTH'),
  ;

  const ZLoginError(this.error);
  final String error;

  static ZLoginError fromStatus(ZLoginStatus status, String rawError) {
    if (status == ZLoginStatus.loggedOut) {
      return ZLoginError.none;
    } else {
      var errorValue = rawError.toUpperCase();
      return ZLoginError.values.firstWhereOrNull((element) => element.error == errorValue) ?? ZLoginError.serverError;
    }
  }
}
