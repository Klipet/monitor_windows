import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:monitor_windows/screens/widgets/iris_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:sound_library/sound_library.dart';
import 'package:window_manager/window_manager.dart';
import '../../enams/content_type_enum.dart';
import '../../models/device_assignment_response_model.dart';
import '../../providers/settings_box_left.dart';
import '../../providers/settings_box_right.dart';
import '../../providers/settings_header.dart';
import '../../providers/settings_left.dart';
import '../../providers/settings_right.dart';
import '../../utils/file_logger.dart';

class AnimationWidget extends StatefulWidget {
  final List<dynamic> ordersListLeft;
  final List<int> ordersListRight;
  final SettingsLeft settingsLeft;
  final SettingsHeader settingsHeader;
  final SettingsRight settingsRight;
  final SettingsBoxLeft settingsBoxLeft;
  final SettingsBoxRight settingsBoxRight;
  final int numberRight;
  const AnimationWidget({
    super.key,
    required this.numberRight,
    required this.ordersListLeft,
    required this.ordersListRight,
    required this.settingsLeft,
    required this.settingsHeader,
    required this.settingsRight,
    required this.settingsBoxLeft,
    required this.settingsBoxRight,
  });

  @override
  State<AnimationWidget> createState() => _AnimationWidgetState();
}

class _AnimationWidgetState extends State<AnimationWidget> with WindowListener {
  List<int> _displayedOrders = [];
  List<int> _previousList = [];
  bool _isFirstRun = true;
  bool _isRemoving = false;
  final _logger = FileLogger();
  final Map<String, GlobalKey> _zoneKeys = {};

  // Размеры — вычисляются в build
  late int _sizeWidth;
  late int _sizeHeight;
  late int _sizeHeightBig;
  late int _sizeWidthBig;
  late int _countBox;
  late double _sizeText;
  late double _sizeTextBig;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    Timer.periodic(const Duration(seconds: 1), (_) => _response());
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  // --- Логика ---

  void _response() {
    final newItems = widget.ordersListRight
        .where((item) => !_previousList.contains(item))
        .toList();

    if (_isFirstRun) {
      _isFirstRun = false;
    } else if (newItems.isNotEmpty) {
      setState(() => _displayedOrders.addAll(newItems));
      _playSound();
      if (!_isRemoving) _removeItemsWithDelay();
    }

    _previousList = List.from(widget.ordersListRight);
  }

  void _removeItemsWithDelay() {
    if (_displayedOrders.isNotEmpty) {
      _isRemoving = true;
      Future.delayed(const Duration(seconds: 5), () {
        if (!mounted) return;
        setState(() => _displayedOrders.removeAt(0));
        if (kDebugMode) print('displayedOrders: $_displayedOrders');
        _removeItemsWithDelay();
      });
    } else {
      _isRemoving = false;
    }
  }

  void _playSound() {
    final s = Provider.of<SettingsHeader>(context, listen: false);
    if (s.soundActive) {
      SoundPlayer.play(
        s.sounds as Sounds,
        volume: 3,
        position: const Duration(microseconds: 500),
      );
    }
  }

  void _computeSizes(int sizeBox) {
    _sizeWidth = (203 * 4) ~/ sizeBox;
    _sizeHeight = (148 * 4) ~/ sizeBox;
    _sizeHeightBig = (320 * 4) ~/ sizeBox;
    _sizeWidthBig = (429 * 4) ~/ sizeBox;
    _sizeText = 84 * (_sizeWidth / 203);
    _sizeTextBig = 148 * (_sizeWidthBig / 429);
    _countBox = switch (sizeBox) {
      3 => 12,
      4 => 20,
      5 => 30,
      _ => 4,
    };
  }

  // --- Build ---

  @override
  Widget build(BuildContext context) {
    final settingsHeader = Provider.of<SettingsHeader>(context);
    _computeSizes(settingsHeader.sizeBox);

    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      minTextAdapt: true,
      ensureScreenSize: true,
      useInheritedMediaQuery: true,
      builder: (context, _) => Scaffold(
        body: settingsHeader.dopMenu
            ? generalDopPhotoWidget(settingsHeader)
            : generalWidget(settingsHeader),
      ),
    );
  }

  Widget generalWidget(SettingsHeader settingsHeader) {
    return Stack(
      children: [
        Row(
          children: [
            Expanded(child: _buildLeftColumn(settingsHeader)),
            Expanded(child: _buildRightColumn(settingsHeader)),
            if (settingsHeader.dopMenu && settingsHeader.selectedImage != null)
              Expanded(
                child: Image(
                  fit: BoxFit.fill,
                  image: FileImage(settingsHeader.selectedImage!),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget generalDopPhotoWidget(SettingsHeader settingsHeader) {

    switch (settingsHeader.alignment) {
      case Alignment.centerRight:
        return Stack(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Expanded(child: _buildLeftColumn(settingsHeader)),
                      Expanded(child: _buildRightColumn(settingsHeader)),
                    ],
                  ),
                ),
                if (settingsHeader.dopMenu &&
                    settingsHeader.selectedImage != null)
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: double.infinity, // ✅ заполняет всю ширину
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                            colors: [
                          HexColor(widget.settingsLeft.leftColumnColor),
                          HexColor(widget.settingsRight.rightColumnColor),
                        ]),
                        image: DecorationImage(
                          image: FileImage(settingsHeader.selectedImage!),
                          fit: BoxFit.contain, // ✅ заполняет весь фон
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      case Alignment.bottomCenter:
         return Stack(
          children: [
            Column(
              children: [
                Expanded(
                  flex:1,
                  child: Row(
                    children: [
                      Expanded(child: _buildLeftColumn(settingsHeader)),
                      Expanded(child: _buildRightColumn(settingsHeader)),
                    ],
                  ),
                ),
                if (settingsHeader.dopMenu &&
                    settingsHeader.selectedImage != null)
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: double.infinity, // ✅ заполняет всю ширину
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                          HexColor(widget.settingsLeft.leftColumnColor),
                          HexColor(widget.settingsRight.rightColumnColor),

                        ]),
                        image: DecorationImage(
                          image: FileImage(settingsHeader.selectedImage!),
                          fit: BoxFit.contain, // ✅ заполняет весь фон
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      case Alignment.centerLeft:
        return Stack(
          children: [
            Row(
              children: [
                if (settingsHeader.dopMenu &&
                    settingsHeader.selectedImage != null)
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: double.infinity, // ✅ заполняет всю ширину
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              HexColor(widget.settingsLeft.leftColumnColor),
                              HexColor(widget.settingsRight.rightColumnColor),
                            ]),
                        image: DecorationImage(
                          image: FileImage(settingsHeader.selectedImage!),
                          fit: BoxFit.contain, // ✅ заполняет весь фон
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Expanded(child: _buildLeftColumn(settingsHeader)),
                      Expanded(child: _buildRightColumn(settingsHeader)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      case Alignment.topCenter:
      return Stack(
        children: [
          Column(
            children: [
              if (settingsHeader.dopMenu &&
                  settingsHeader.selectedImage != null)
                Expanded(
                  flex: 1,
                  child: Container(
                    width: double.infinity, // ✅ заполняет всю ширину
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            HexColor(widget.settingsLeft.leftColumnColor),
                            HexColor(widget.settingsRight.rightColumnColor),

                          ]),
                      image: DecorationImage(
                        image: FileImage(settingsHeader.selectedImage!),
                        fit: BoxFit.contain, // ✅ заполняет весь фон
                      ),
                    ),
                  ),
                ),
              Expanded(
                flex:1,
                child: Row(
                  children: [
                    Expanded(child: _buildLeftColumn(settingsHeader)),
                    Expanded(child: _buildRightColumn(settingsHeader)),
                  ],
                ),
              ),

            ],
          ),
        ],
      );
         default:
           return Stack(
           children: [
             Column(
               children: [
                 Expanded(
                   flex: 1,
                   child: Column(
                     children: [
                       Expanded(child: _buildLeftColumn(settingsHeader)),
                       Expanded(child: _buildRightColumn(settingsHeader)),
                     ],
                   ),
                 ),
                 if (settingsHeader.dopMenu &&
                     settingsHeader.selectedImage != null)
                   Expanded(
                     child: Image(
                       fit: BoxFit.contain,
                       image: FileImage(settingsHeader.selectedImage!),
                     ),
                   ),
               ],
             ),
           ],
         );
    }
  }
  // --- Левая колонка ---

  Widget _buildLeftColumn(SettingsHeader settingsHeader) {
    return Container(
      width: double.maxFinite,
      color: HexColor(widget.settingsLeft.leftColumnColor),
      child: Padding(
        padding: EdgeInsets.only(left: 40.w, top: 56.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumnTitle(
              text: widget.settingsLeft.textLeftTitle,
              bgColor: widget.settingsLeft.titleColorBox,
              textColor: widget.settingsLeft.leftColorText,
              minWidth: 328.w,
            ),
            Expanded(child: _buildLeftOrders()),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftOrders() {
    if (widget.ordersListLeft.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: !alignmentData()
          ? Axis.vertical
          : Axis.horizontal,
      child: Consumer<SettingsBoxLeft>(
        builder: (_, settingsBox, __) {
          final sorted = List.from(widget.ordersListLeft)
            ..sort((a, b) => a.compareTo(b));
          final count = sorted.length.clamp(0, _countBox);

          return Padding(
            padding: EdgeInsets.only(top: 26.h),
            child: Wrap(
              direction: alignmentData()
                  ? Axis.vertical
                  : Axis.horizontal,
              children: List.generate(count, (i) {
                return _buildOrderBox(
                  value: sorted[i].toString(),
                  width: _sizeWidth.w,
                  height: _sizeHeight.h,
                  bgColor: settingsBox.backgroundBoxColorLeft,
                  textColor: settingsBox.textBoxColorLeft,
                  fontSize: _sizeText.sp,
                  radius: 24.r,
                );
              }),
            ),
          );
        },
      ),
    );
  }

  // --- Правая колонка ---

  Widget _buildRightColumn(SettingsHeader settingsHeader) {
    return Container(
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: HexColor(widget.settingsRight.rightColumnColor),
        image: !settingsHeader.dopMenu && settingsHeader.selectedImage != null
            ? DecorationImage(
                image: FileImage(settingsHeader.selectedImage!),
                alignment: widget.settingsRight.alignment,
              )
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 40.w, top: 56.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumnTitle(
              text: widget.settingsRight.textRightTitle,
              bgColor: widget.settingsRight.rightColorTitleBox,
              textColor: widget.settingsRight.rightColorText,
              minWidth: 271.w,
            ),
            Expanded(child: _buildRightOrders()),
          ],
        ),
      ),
    );
  }

  Widget _buildRightOrders() {
    if (widget.ordersListRight.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: !alignmentData()
          ? Axis.horizontal
          : Axis.vertical,
      child: Consumer<SettingsBoxRight>(
        builder: (_, settingsBox, __) {
          final sorted = List.from(widget.ordersListRight)
            ..sort((a, b) => b.compareTo(a));
          final count = sorted.length.clamp(0, 20);

          return Padding(
            padding: EdgeInsets.only(top: 26.h),
            child: Stack(
              children: [
                Wrap(
                  direction: alignmentData()
                      ? Axis.horizontal
                      : Axis.vertical,
                  children: List.generate(count, (i) {
                    return _buildOrderBox(
                      value: sorted[i].toString(),
                      width: _sizeWidth.w,
                      height: _sizeHeight.h,
                      bgColor: settingsBox.backgroundBoxColorRight,
                      textColor: settingsBox.textBoxColorRight,
                      fontSize: _sizeText.sp,
                      radius: 24.r,
                    );
                  }),
                ),
                if (_displayedOrders.isNotEmpty)
                  _buildOrderBox(
                    value: _displayedOrders[0].toString(),
                    width: _sizeWidthBig.w,
                    height: _sizeHeightBig.h,
                    bgColor: settingsBox.backgroundBoxColorRight,
                    textColor: settingsBox.textBoxColorRight,
                    fontSize: _sizeTextBig.sp,
                    radius: 34.r,
                    padding: EdgeInsets.only(right: 23.w, top: 24.h),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- Общие виджеты ---

  Widget _buildColumnTitle({
    required String text,
    required String bgColor,
    required String textColor,
    required double minWidth,
  }) {
    return Container(
      height: 83.h,
      constraints: BoxConstraints(minWidth: minWidth),
      color: HexColor(bgColor),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: FittedBox(
          fit: BoxFit.fill,
          child: Text(
            text,
            style: GoogleFonts.roboto(
              fontStyle: FontStyle.normal,
              fontSize: 56.sp,
              fontWeight: FontWeight.w400,
              height: 1.2,
              color: HexColor(textColor),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderBox({
    required String value,
    required double width,
    required double height,
    required String bgColor,
    required String textColor,
    required double fontSize,
    required double radius,
    EdgeInsets? padding,
  }) {
    final box = Container(
      alignment: Alignment.center,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: HexColor(bgColor),
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
      child: FittedBox(
        fit: BoxFit.fill,
        child: Text(
          value,
          maxLines: 1,
          style: GoogleFonts.roboto(
            fontSize: fontSize,
            fontWeight: FontWeight.w400,
            color: HexColor(textColor),
          ),
        ),
      ),
    );

    if (padding != null) {
      return Padding(padding: padding, child: box);
    }

    return Padding(
      padding: EdgeInsets.only(right: 23.w, top: 24.h),
      child: box,
    );
  }


  bool alignmentData()  {
    final alignment = widget.settingsHeader.alignment;
    final dopMenu = widget.settingsHeader.dopMenu;

    if (dopMenu == true) {
      switch (alignment) {
        case Alignment.centerRight:
          return true;
        case Alignment.bottomCenter:
          return false;
        case Alignment.centerLeft:
          return true;
        case Alignment.topCenter:
          return false;
        default:
          return false;
      }
    }
    return false;
  }
}
