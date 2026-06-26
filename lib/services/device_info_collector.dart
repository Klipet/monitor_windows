

import 'package:flutter/material.dart';

import '../models/iris_register_model.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:system_info2/system_info2.dart';
import 'dart:io';


class DeviceInfoCollector {
  static Future<RegisterDeviceRequest> collect({
    required String pairingCode,
  }) async {
    // OS Type
    final osType = _getOsType();

    // Разрешение экрана
    final window = WidgetsBinding.instance.platformDispatcher.views.first;
    final physicalSize = window.physicalSize;
    final dpr = window.devicePixelRatio;
    final resWidth  = (physicalSize.width  / dpr).round();
    final resHeight = (physicalSize.height / dpr).round();

    // RAM (в MB)
    final ramMb = SysInfo.getTotalPhysicalMemory() ~/ (1024 * 1024);

    // Storage (в MB)
    final diskSpace = _getDiskSpaceMb();

    // CPU cores
    final cpuCores = SysInfo.cores.length;

    return RegisterDeviceRequest(
      pairingCode: pairingCode,
      osType: osType,
      resolutionWidth: resWidth,
      resolutionHeight: resHeight,
      recommendedResolutionWidth: resWidth,
      recommendedResolutionHeight: resHeight,
      ramMb: ramMb,
      storageMb: diskSpace,
      cpuCores: cpuCores,
    );
  }

  static OsType _getOsType() {
    if (Platform.isAndroid) return OsType.android;
    if (Platform.isIOS)     return OsType.ios;
    if (Platform.isWindows) return OsType.windows;
    if (Platform.isLinux)   return OsType.linux;
    if (Platform.isMacOS)   return OsType.macOS;
    return OsType.unknown;
  }

  static int _getDiskSpaceMb() {
    try {
      // На Windows берём диск где лежит exe
      final exePath = File(Platform.resolvedExecutable).parent.path;
      final driveLetter = exePath.substring(0, 3); // например "C:\"

      final result = Process.runSync(
        'wmic',
        ['logicaldisk', 'where', 'DeviceID="$driveLetter"', 'get', 'Size'],
        runInShell: true,
      );

      final lines = result.stdout.toString().trim().split('\n');
      final sizeStr = lines.lastWhere((l) => l.trim().isNotEmpty, orElse: () => '0');
      final bytes = int.tryParse(sizeStr.trim()) ?? 0;
      return bytes ~/ (1024 * 1024);
    } catch (_) {
      return 0;
    }
  }
}