import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:media_kit/media_kit.dart';
import 'package:monitor_windows/providers/window_state_monitor.dart';
import 'package:monitor_windows/screens/splash_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:win32_registry/win32_registry.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:provider/provider.dart';

import 'hive_db/my_aligment_db.dart';
import 'providers/settings_box_left.dart';
import 'providers/settings_box_right.dart';
import 'providers/settings_header.dart';
import 'providers/settings_left.dart';
import 'providers/settings_right.dart';
import 'utils/file_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await FileLogger().init();
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  await WindowManager.instance.ensureInitialized();
  await WindowManager.instance.setFullScreen(true);
  await WindowManager.instance.setAlwaysOnTop(true);
  await WindowManager.instance.setResizable(false);
  //  launchAtStartup.setup(
  //    appName: packageInfo.appName,
  //    appPath: Platform.resolvedExecutable,
  //    packageName: 'com.example.monitor_windows',
  //  );
  //  await launchAtStartup.enable();

  enableAutoStart(packageInfo.appName, Platform.resolvedExecutable);

  final exeDir = File(Platform.resolvedExecutable).parent.path;
  Hive.init('$exeDir/data');
  //await Hive.initFlutter();
  //  Hive.registerAdapter(MySoundModelAdapter());
  Hive.registerAdapter(AlignmentAdapter());
  await Hive.openBox('settings');
  await Hive.openBox('setting_app');

  print('Hive is initialized at: ${exeDir}');
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => SettingsLeft()),
        ChangeNotifierProvider(create: (context) => SettingsRight()),
        ChangeNotifierProvider(create: (context) => SettingsHeader()),
        ChangeNotifierProvider(create: (context) => SettingsBoxLeft()),
        ChangeNotifierProvider(create: (context) => SettingsBoxRight()),
        ChangeNotifierProvider(create: (context) => WindowStateMonitor()),
        // Добавьте другие провайдеры здесь
      ],
      child: MyApp(),
    ),
  );
}

void enableAutoStart(String appName, String appPath) {
  final key = CURRENT_USER.create(
    r'Software\Microsoft\Windows\CurrentVersion\Run',
  );
  key.setValue(appName, StringValue(appPath));
  key.close();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    FileLogger().logInfo("App Started");
    return OverlaySupport.global(
      child: ScreenUtilInit(
        designSize: const Size(1920, 1080), // Твой базовый размер дизайна
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            home: SplashScreen(), // Твой стартовый экран
          );
        },
      ),
    );
  }
}
