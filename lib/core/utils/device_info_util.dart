import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceInfoUtil {
  static Future<String> getDeviceName() async {
    final deviceInfo = DeviceInfoPlugin();

    if (kIsWeb) {
      final webInfo = await deviceInfo.webBrowserInfo;
      return 'Web: ${webInfo.browserName.name}';
    }

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return '${androidInfo.manufacturer} ${androidInfo.model}';
    }

    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return '${iosInfo.name} (${iosInfo.model})';
    }

    if (Platform.isMacOS) {
      final macInfo = await deviceInfo.macOsInfo;
      return 'Mac: ${macInfo.model}';
    }

    if (Platform.isWindows) {
      final windowsInfo = await deviceInfo.windowsInfo;
      return 'Windows: ${windowsInfo.computerName}';
    }

    if (Platform.isLinux) {
      final linuxInfo = await deviceInfo.linuxInfo;
      return 'Linux: ${linuxInfo.name}';
    }

    return 'Unknown Device';
  }
}
