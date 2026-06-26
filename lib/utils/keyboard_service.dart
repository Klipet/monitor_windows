import 'dart:io';
import 'package:flutter/material.dart';

import 'file_logger.dart';

class KeyboardService {
   final BuildContext context;
    final FileLogger? logger;
  const KeyboardService(this.context, {this.logger});

  void handleEscapeKey() {
    logger?.logInfo('Escape pressed');
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      exit(0);
    }
  }

 // void handleF10Key() {
 //   _showSettingsDialog();
 // }

//  void _showSettingsDialog() {
//    showDialog(
//      context: context,
//      builder: (_) => const SettingsDialog(),
//    );
//  }
}