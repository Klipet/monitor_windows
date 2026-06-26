import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:lottie/lottie.dart';
import 'package:monitor_windows/models/order_model.dart';
import 'package:monitor_windows/screens/license_screen.dart';
import 'package:monitor_windows/screens/widgets/animation_widget.dart';
import 'package:monitor_windows/screens/widgets/iris_animation_widget.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:provider/provider.dart';
import 'package:synchronized_keyboard_listener/synchronized_keyboard_listener.dart';
import 'package:window_manager/window_manager.dart';

import '../enams/iris_status_enum.dart';
import '../enams/order_result_enum.dart';
import '../models/device_assignment_response_model.dart';
import '../providers/settings_box_left.dart';
import '../providers/settings_box_right.dart';
import '../providers/settings_header.dart';
import '../providers/settings_left.dart';
import '../providers/settings_right.dart';
import '../services/get_url_service.dart';
import '../services/iris_get_adb_service.dart';
import '../services/order_service.dart';
import '../utils/file_logger.dart';
import '../utils/keyboard_service.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late Timer _timer;
  late Timer _timerServer;


  List<OrderModel> _ordersList = [];
  List<int> _ordersListRight = [];
  List<dynamic> _ordersListLeft = [];
  DeviceAssignmentResponse? _assignments;

  bool? _isFetching;
  double? _currentPixelRatio;

  final _orderService = OrderService();
  final _dataAdb = IrisGetAdbService();
  final _logger = FileLogger();

  @override
  void initState() {
    super.initState();
    _currentPixelRatio =
        WidgetsBinding.instance.window.devicePixelRatio;

    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showHints());

    _startPolling();
    _startServerRefresh();
    _startPollingAdb();
  }

  @override
  void dispose() {
    _timer.cancel();
    _timerServer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // --- Timers ---

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchOrders());
    _fetchOrders();
  }

  void _startPollingAdb() {
    _timer = Timer.periodic(const Duration(hours: 1), (_) => _fetchAdbContent());
    _fetchAdbContent();
  }

  void _startServerRefresh() {
    _timerServer = Timer.periodic(
      const Duration(hours: 1),
          (_) => GetUrlService().refreshUrl(),
    );
  }

  // --- Metrics ---

  @override
  Future<void> didChangeMetrics() async {
    super.didChangeMetrics();
    final newRatio = WidgetsBinding.instance.window.devicePixelRatio;
    if (newRatio == _currentPixelRatio) return;

    await WindowManager.instance.setFullScreen(true);
    await WindowManager.instance.show();
    await WindowManager.instance.focus();

    if (!mounted) return;
    setState(() => _currentPixelRatio = newRatio);
  }

  // --- Data ---

  Future<void> _fetchOrders() async {
    if (!mounted) return;
    final settingsHeader =
    Provider.of<SettingsHeader>(context, listen: false);

    final (result, orders) =
    await _orderService.fetchOrders(settingsHeader.deleteHours);

    if (!mounted) return;

    switch (result) {
      case OrderResultEnum.noUrl:
        _navigateTo(const LicenseScreen());
      case OrderResultEnum.success:
        setState(() {
          _ordersList = orders;
          _isFetching = true;
          _updateOrderLists();
        });
      case OrderResultEnum.error:
        setState(() => _isFetching = false);
    }
  }


  Future<void> _fetchAdbContent() async {
    final (status, data) = await _dataAdb.fetchAdb();
    if (!mounted) return;

    switch (status) {
      case IrisStatusEnum.success:
      // работаем с данными
        _assignments = data ?? null;
        setState(() {
          // обновляем стейт
        });
      case IrisStatusEnum.error:
        _logger.logError('fetchAdbContent error');
      default:
        break;
    }
  }

  void _updateOrderLists() {
    final List<int> right = [];
    final List<dynamic> left = [];

    for (final order in _ordersList) {
      try {
        if (order.state == 2 || order.state == 3) {
          left.add(order.number);
        } else if (order.state == 6) {
          if (!right.contains(order.number)) right.add(order.number);
        } else if (order.state == 4) {
          right.remove(order.number);
        }
      } catch (e) {
        _logger.logError('_updateOrderLists: $e');
      }
    }

    _ordersListLeft = left;
    _ordersListRight = right;
  }

  // --- UI helpers ---

  void _showHints() {
    showSimpleNotification(
      const Text(
        'F10 - Setting\nESC - Exit',
        style: TextStyle(color: Colors.black),
      ),
      background: Colors.white10.withOpacity(0.9),
      duration: const Duration(seconds: 3),
    );
  }

  void _navigateTo(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
          (_) => false,
    );
  }
  void _handleEscapeKey() {
    print('Escape pressed');
    // Закрыть приложение
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      exit(0);
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        backgroundColor: HexColor('#F1f1f1').withOpacity(0.9),
      shape:  RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
        content: SizedBox(
          width: 720,
          height: 560, // фиксированная высота
          child: Column(
            children: [
               Expanded(child: SettingScreen(
                onRefreshIris: ()=> _fetchAdbContent(),
              )),
              const Divider(height: 1),
              Container(
                decoration: BoxDecoration(
                  color: HexColor('#F1f1f1').withOpacity(0.9),
                  borderRadius:  BorderRadius.only(bottomLeft: Radius.circular(25),bottomRight: Radius.circular(25)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _dialogButton('Default', () {
                      Provider.of<SettingsLeft>(context, listen: false).updaateDefault();
                      Provider.of<SettingsRight>(context, listen: false).updateDefault();
                      Provider.of<SettingsBoxRight>(context, listen: false).updateDefault();
                      Provider.of<SettingsBoxLeft>(context, listen: false).updateDefault();
                    }),
                    const SizedBox(width: 8),
                    _dialogButton('Save', () => Navigator.of(context).pop()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: 150,
      height: 50,
      child: TextButton(
        onPressed: onPressed,
        child: Text(label, style: TextStyle(color: HexColor('#7AB207')),),
      ),
    );
  }

  // --- Build ---

  @override
  Widget build(BuildContext context) {
    final settingsHeader = Provider.of<SettingsHeader>(context);
    return Scaffold(
      body: SynchronizedKeyboardListener(
        keyEvents: <LogicalKeyboardKey, Function()> {
          LogicalKeyboardKey.escape: () {
            _handleEscapeKey();
          },
          LogicalKeyboardKey.f10: () {
            _showSettingsDialog();
          },
        },
        child: Stack(
          children: [
            settingsHeader.irisActive ?
            IrisAnimationWidget(
              ordersListLeft: _ordersListLeft,
              ordersListRight: _ordersListRight,
              settingsLeft: Provider.of<SettingsLeft>(context),
              settingsHeader: settingsHeader,
              settingsRight: Provider.of<SettingsRight>(context),
              settingsBoxLeft: Provider.of<SettingsBoxLeft>(context),
              settingsBoxRight: Provider.of<SettingsBoxRight>(context),
              numberRight: 0,
            ):
            _buildAnimation(),
            if (_isFetching == false) _buildWifiError(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimation() {
    final settingsHeader =
    Provider.of<SettingsHeader>(context);
    if (settingsHeader.animatie != 'Default') return const SizedBox.shrink();

    return AnimationWidget(
      ordersListLeft: _ordersListLeft,
      ordersListRight: _ordersListRight,
      settingsLeft: Provider.of<SettingsLeft>(context),
      settingsHeader: settingsHeader,
      settingsRight: Provider.of<SettingsRight>(context),
      settingsBoxLeft: Provider.of<SettingsBoxLeft>(context),
      settingsBoxRight: Provider.of<SettingsBoxRight>(context),
      numberRight: 0,
    );
  }

  Widget _buildWifiError() {
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 50.0),
        child: Lottie.asset(
          'assets/lotti/errorWifi.json',
          width: 200,
          height: 200,
          reverse: true,
          fit: BoxFit.fill,
        ),
      ),
    );
  }
}