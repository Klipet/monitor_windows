import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:monitor_windows/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:synchronized_keyboard_listener/synchronized_keyboard_listener.dart';

import '../enams/register_result_enum.dart';
import '../providers/settings_box_left.dart';
import '../providers/settings_box_right.dart';
import '../providers/settings_left.dart';
import '../providers/settings_right.dart';
import '../services/register_service.dart';
import 'package:pinput/pinput.dart';

import '../utils/keyboard_service.dart';
import 'setting_screen.dart';

class LicenseScreen extends StatefulWidget {
  const LicenseScreen({super.key});

  @override
  State<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends State<LicenseScreen> {

  bool _hasError = false;
  bool _isLoading = false;
  final _service = RegisterService();
  late final KeyboardService _keyboard;
  static const _pinTheme = PinTheme(
    width: 56,
    height: 56,
    textStyle: TextStyle(
      fontSize: 20,
      color: Color.fromRGBO(30, 60, 87, 1),
      fontWeight: FontWeight.w600,
    ),
    decoration: BoxDecoration(
      border: Border.fromBorderSide(BorderSide(color: Colors.black)),
      borderRadius: BorderRadius.all(Radius.circular(3)),
    ),
  );

  Future<void> _onCodeCompleted(String code) async {
    setState(() {
      _hasError = false;
      _isLoading = true;
    });

    final result = await _service.register(code);
    if (!mounted) return;

    setState(() => _isLoading = false);

    switch (result) {
      case RegisterResultEnum.success:
        _navigateTo(const HomeScreen());
      case RegisterResultEnum.invalidLicense:
      case RegisterResultEnum.serverError:
        setState(() => _hasError = true);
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
  void initState() {
    super.initState();
    _keyboard = KeyboardService(context);
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body:  SynchronizedKeyboardListener(
        keyEvents: {
          LogicalKeyboardKey.escape: _keyboard.handleEscapeKey,
          LogicalKeyboardKey.f10: _showSettingsDialog,
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Введите код лицензий',
                style: TextStyle(
                  fontFamily: 'RobotoBlack',
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Код лицензий состоит из 8 цифр',
                style: TextStyle(
                  fontFamily: 'RobotoRegular',
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 32),
              Pinput(
                length: 8,
                autofocus: true,
                closeKeyboardWhenCompleted: true,
                keyboardAppearance: Brightness.dark,
                showCursor: false,
                defaultPinTheme: _pinTheme,
                submittedPinTheme: _pinTheme,
                pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                forceErrorState: _hasError,
                onCompleted: _isLoading ? null : _onCodeCompleted,
              ),
              const SizedBox(height: 64),
              if (_isLoading)
                const CircularProgressIndicator()
              else if (_hasError)
                const Text(
                  'Неверный код лицензий',
                  style: TextStyle(
                    fontFamily: 'RobotoRegular',
                    fontSize: 48,
                    color: Colors.red,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  void _showSettingsDialog() {
    final settingsLeft =
    Provider.of<SettingsLeft>(context, listen: false);
    final settingsRight =
    Provider.of<SettingsRight>(context, listen: false);
    final settingsBoxLeft =
    Provider.of<SettingsBoxLeft>(context, listen: false);
    final settingsBoxRight =
    Provider.of<SettingsBoxRight>(context, listen: false);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: const SettingScreen(),
        actions: [
          _dialogButton('Default', () {
            settingsLeft.updaateDefault();
            settingsRight.updateDefault();
            settingsBoxRight.updateDefault();
            settingsBoxLeft.updateDefault();
          }),
          _dialogButton('Save', () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
  Widget _dialogButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: 150,
      height: 50,
      child: TextButton(
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
