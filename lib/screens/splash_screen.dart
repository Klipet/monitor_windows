import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:monitor_windows/screens/home_screen.dart';
import 'package:monitor_windows/screens/license_screen.dart';
import '../enams/get_url_result_enum.dart';
import '../services/get_url_service.dart';
import '../utils/file_logger.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _colorizeColors = [
    Colors.green,
    Colors.blue,
    Colors.white,
    Colors.red,
    Colors.orangeAccent,
  ];
  static const _colorizeTextStyle = TextStyle(
    fontSize: 90.0,
    fontFamily: 'RobotoBolt',
    fontWeight: FontWeight.bold,
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), _init);
  }

  Future<void> _init() async {
    final result = await GetUrlService().getUrl();
    if (!mounted) return;

    switch (result) {
      case GetUrlResultEnum.success:
        _navigateTo(const HomeScreen());
      case GetUrlResultEnum.serverError:
        _navigateTo(const HomeScreen());
      //  _navigateTo(const LicenseScreen());
      case GetUrlResultEnum.licenseRequired:
        _navigateTo(const LicenseScreen());
    }
  }

  void _navigateTo(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedTextKit(
          animatedTexts: [
            ColorizeAnimatedText(
              'Monitor Asteptare',
              textStyle: _colorizeTextStyle,
              colors: _colorizeColors,
            ),
          ],
          isRepeatingAnimation: true,
          pause: const Duration(milliseconds: 900),
        ),
      ),
    );
  }
}
