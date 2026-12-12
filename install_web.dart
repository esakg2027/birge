import 'dart:js_interop';

@JS('birgeCanInstall')
external JSBoolean _canInstall();
@JS('birgeInstall')
external JSPromise<JSBoolean> _install();
@JS('birgeIsIOS')
external JSBoolean _isIOS();
@JS('birgeIsAndroid')
external JSBoolean _isAndroid();
@JS('birgeIsStandalone')
external JSBoolean _isStandalone();

/// Баскыч керекпи: колдонмо орнотулган режимде (standalone) ачылган болсо — көрсөтпөйбүз.
bool installSupported() {
  try {
    return !_isStandalone().toDart;
  } catch (_) {
    return false;
  }
}

bool canNativeInstall() {
  try {
    return _canInstall().toDart;
  } catch (_) {
    return false;
  }
}

/// Браузердин өз терезесин ачат («Орнотуу?»). true — терезе ачылды.
Future<bool> promptInstall() async {
  try {
    if (!_canInstall().toDart) return false;
    await _install().toDart;
    return true;
  } catch (_) {
    return false;
  }
}

bool isIOS() {
  try {
    return _isIOS().toDart;
  } catch (_) {
    return false;
  }
}

bool isAndroid() {
  try {
    return _isAndroid().toDart;
  } catch (_) {
    return false;
  }
}
