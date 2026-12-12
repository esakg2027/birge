// Веб эмес платформалар үчүн (Android/iOS/Windows): орнотуу баскычы жок.
bool installSupported() => false;
bool canNativeInstall() => false;
Future<bool> promptInstall() async => false;
bool isIOS() => false;
bool isAndroid() => false;
