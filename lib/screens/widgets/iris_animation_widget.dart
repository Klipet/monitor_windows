import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:iris360_plugin/iris/core/models/zone_geometry.dart';
import 'package:iris360_plugin/iris/core/services/server_data_parser.dart';
import 'package:iris360_plugin/iris/iris_root.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:iris360_plugin/iris.dart';
import '../../providers/settings_box_left.dart';
import '../../providers/settings_box_right.dart';
import '../../providers/settings_header.dart';
import '../../providers/settings_left.dart';
import '../../providers/settings_right.dart';
import '../../utils/file_logger.dart';

// ВАЖНО: убедитесь, что ZoneGeometry импортируется из правильного файла
// библиотеки (например, тот же layout_definition.dart, если он там объявлен).

class IrisAnimationWidget extends StatefulWidget {
  final List<dynamic> ordersListLeft;
  final List<int> ordersListRight;
  final SettingsLeft settingsLeft;
  final SettingsHeader settingsHeader;
  final SettingsRight settingsRight;
  final SettingsBoxLeft settingsBoxLeft;
  final SettingsBoxRight settingsBoxRight;
  final int numberRight;

  const IrisAnimationWidget({
    super.key,
    required this.ordersListLeft,
    required this.ordersListRight,
    required this.settingsLeft,
    required this.settingsHeader,
    required this.settingsRight,
    required this.settingsBoxLeft,
    required this.settingsBoxRight,
    required this.numberRight,
  });

  @override
  State<IrisAnimationWidget> createState() => _IrisAnimationWidgetState();
}

class _IrisAnimationWidgetState extends State<IrisAnimationWidget>
    with WindowListener {
  List<int> _displayedOrders = [];
  List<int> _previousList = [];
  bool _isFirstRun = true;
  bool _isRemoving = false;
  final _logger = FileLogger();

  // "Референсные" (design) размеры — считаются от sizeBox, как и раньше.
  // Реальный итоговый размер на экране получается умножением на _programScale,
  // который вычисляется от того, сколько места реально осталось свободным
  // после вычитания рекламных зон (см. _buildProgramOverlay).
  late int _sizeWidth;
  late int _sizeHeight;
  late int _sizeHeightBig;
  late int _sizeWidthBig;
  late int _countBox;
  late double _sizeText;
  late double _sizeTextBig;

  // Референсный размер, под который "нарисован" дизайн одной колонки.
  // Используется вместе с реальным свободным местом, чтобы посчитать scale
  // (см. _buildProgramOverlay). Подобраны по исходным .w/.h величинам
  // (328 title width, боксы ~148-203px и т.п.), которые были расчитаны
  // на колонку шириной ~960 и высотой ~1080.
  static const double _refColumnsWidth = 960;
  static const double _refColumnsHeight = 1080;

  double _programScale = 1;

  double _w = 1920;
  double _h = 1080;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    Timer.periodic(const Duration(seconds: 1), (_) => _response());
    ServerDataParser.contentSize.addListener(_onIrisContentSizeChanged);

    setIrisTransparent(true);
  }

  void _onIrisContentSizeChanged() {
    final size = ServerDataParser.contentSize.value;
    if (size == null) return;
    setState(() {
      _w = size.width;
      _h = size.height;
    });
    debugPrint('iris contentSize changed: $_w x $_h');
  }

  @override
  void dispose() {
    ServerDataParser.contentSize.removeListener(_onIrisContentSizeChanged);
    windowManager.removeListener(this);
    super.dispose();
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

  // --- Логика ---

  void _response() {
    final newItems = widget.ordersListRight
        .where((item) => !_previousList.contains(item))
        .toList();

    if (_isFirstRun) {
      _isFirstRun = false;
    } else if (newItems.isNotEmpty) {
      setState(() => _displayedOrders.addAll(newItems));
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
        _removeItemsWithDelay();
      });
    } else {
      _isRemoving = false;
    }
  }

  bool alignmentData() {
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

  @override
  Widget build(BuildContext context) {
    final settingsHeader = Provider.of<SettingsHeader>(context);
    _computeSizes(settingsHeader.sizeBox);
    return SizedBox.expand(
      child: Stack(
        children: [
          // Фоновый слой: IrisRoot на весь экран, сам рисует ролики
          // в своих зонах (contentZones).
          _buildIrisZonesArea(widget.settingsLeft, widget.settingsRight),
          // Программа поверх — только в области, свободной от рекламных зон,
          // с размерами, подстроенными под реально доступное место.
          _buildProgramOverlay(settingsHeader),
        ],
      ),
    );
  }

  Widget _buildLeftColumn(SettingsHeader settingsHeader, double scale) {
    final s = _programScale;
    return Container(
      width: double.maxFinite,
      color: HexColor(widget.settingsLeft.leftColumnColor),
      child: Padding(
        padding: EdgeInsets.only(left: 40 * s, top: 24 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumnTitle(
              text: widget.settingsLeft.textLeftTitle,
              bgColor: widget.settingsLeft.titleColorBox,
              textColor: widget.settingsLeft.leftColorText,
              minWidth: 328 * s,
            ),
            Expanded(child: _buildLeftOrders(scale)),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftOrders(double s) {
    if (widget.ordersListLeft.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final baseBoxW = _sizeWidth * s;
        final baseBoxH = _sizeHeight * s;
        const topPadding = 12.0;

        // Отступы, которые _buildOrderBox добавляет вокруг каждого бокса
        final cellExtraRight = 16 * s;
        final cellExtraTop = 12 * s;

        final availableHeight = (constraints.maxHeight - topPadding).clamp(
          0.0,
          double.infinity,
        );
        final availableWidth = constraints.maxWidth;

        // ВАЖНО: делим на полный размер ЯЧЕЙКИ (бокс + его собственный паддинг)
        final cellW = baseBoxW + cellExtraRight;
        final cellH = baseBoxH + cellExtraTop;

        final itemsPerRow = (availableWidth / cellW).floor().clamp(1, 999);
        final rows = availableHeight.isFinite
            ? (availableHeight / cellH).floor().clamp(1, 999)
            : 1;

        final maxFit = itemsPerRow * rows;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal ,
          child: Consumer<SettingsBoxLeft>(
            builder: (_, settingsBox, __) {
              final sorted = List.from(widget.ordersListLeft)
                ..sort((a, b) => a.compareTo(b));
              final count = sorted.length.clamp(0, maxFit);

              return Padding(
                padding: const EdgeInsets.only(top: topPadding),
                child: Wrap(
                  direction: Axis.vertical,
                  children: List.generate(count, (i) {
                    return _buildOrderBox(
                      value: sorted[i].toString(),
                      width: baseBoxW,
                      height: baseBoxH,
                      bgColor: settingsBox.backgroundBoxColorLeft,
                      textColor: settingsBox.textBoxColorLeft,
                      fontSize: _sizeText * s,
                      radius: 24 * s,
                    );
                  }),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // --- Правая колонка ---

  Widget _buildRightColumn(SettingsHeader settingsHeader, double scale) {
    final s = _programScale;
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
        padding: EdgeInsets.only(left: 40 * s, top: 24 * s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumnTitle(
              text: widget.settingsRight.textRightTitle,
              bgColor: widget.settingsRight.rightColorTitleBox,
              textColor: widget.settingsRight.rightColorText,
              minWidth: 271 * s,
            ),
            Expanded(child: _buildRightOrders(scale)),
          ],
        ),
      ),
    );
  }

  Widget _buildRightOrders(double s) {
    if (widget.ordersListRight.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final baseBoxW = _sizeWidth * s;
        final baseBoxH = _sizeHeight * s;
        const topPadding = 12.0;

        // Отступы, которые _buildOrderBox добавляет вокруг каждого бокса
        final cellExtraRight = 16 * s;
        final cellExtraTop = 12 * s;

        final availableHeight = (constraints.maxHeight - topPadding).clamp(
          0.0,
          double.infinity,
        );
        final availableWidth = constraints.maxWidth;

        // ВАЖНО: делим на полный размер ЯЧЕЙКИ (бокс + его собственный паддинг)
        final cellW = baseBoxW + cellExtraRight;
        final cellH = baseBoxH + cellExtraTop;

        final itemsPerRow = (availableWidth / cellW).floor().clamp(1, 999);
        final rows = availableHeight.isFinite
            ? (availableHeight / cellH).floor().clamp(1, 999)
            : 1;

        final maxFit = itemsPerRow * rows;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Consumer<SettingsBoxRight>(
            builder: (_, settingsBox, __) {
              final sorted = List.from(widget.ordersListRight)
                ..sort((a, b) => b.compareTo(a));
              final count = sorted.length.clamp(0, maxFit);

              return Padding(
                padding: const EdgeInsets.only(top: topPadding),
                child: Stack(
                  children: [
                    Wrap(
                      direction: Axis.vertical,
                      children: List.generate(count, (i) {
                        return _buildOrderBox(
                          value: sorted[i].toString(),
                          width: baseBoxW,
                          height: baseBoxH,
                          bgColor: settingsBox.backgroundBoxColorRight,
                          textColor: settingsBox.textBoxColorRight,
                          fontSize: _sizeText * s,
                          radius: 24 * s,
                        );
                      }),
                    ),
                    if (_displayedOrders.isNotEmpty)
                      _buildOrderBox(
                        value: _displayedOrders[0].toString(),
                        width: _sizeWidthBig * s,
                        height: _sizeHeightBig * s,
                        bgColor: settingsBox.backgroundBoxColorRight,
                        textColor: settingsBox.textBoxColorRight,
                        fontSize: _sizeTextBig * s,
                        radius: 34 * s,
                        padding: EdgeInsets.only(right: 23 * s, top: 24 * s),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // --- Общие виджеты ---

  Widget _buildColumnTitle({
    required String text,
    required String bgColor,
    required String textColor,
    required double minWidth,
  }) {
    final s = _programScale;
    return Container(
      height: 60 * s,
      constraints: BoxConstraints(minWidth: minWidth),
      //  alignment: Alignment.centerLeft,
      color: HexColor(bgColor),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.h * s, vertical: 8.w * s),
        child: FittedBox(
          fit: BoxFit.contain,
          child: Text(
            text,
            style: GoogleFonts.roboto(
              fontStyle: FontStyle.normal,
              fontSize: 40.sp,
              fontWeight: FontWeight.w400,
              height: 1.2,
              color: HexColor(textColor),
            ),
            textAlign: TextAlign.start,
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
    final s = _programScale;
    final box = Container(
      alignment: Alignment.center,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: HexColor(bgColor),
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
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
      padding: EdgeInsets.only(right: 16 * s, top: 12 * s),
      child: box,
    );
  }

  // --- Рекламная область ---
  //
  // IrisRoot — ОДИН виджет размером с весь холст (contentSize, 1920x1080).
  // Он сам, внутри себя, рисует ролики в нужных местах, ориентируясь на
  // contentZones. Зоны НЕ нужно рендерить вручную — они уже используются
  // библиотекой внутри IrisRoot.
  //
  // setIrisTransparent(true) (в initState) + своя цветная подложка под
  // IrisRoot нужны, чтобы пустые участки холста показывали ваш фон,
  // а не белый/чёрный по умолчанию.
  Widget _buildIrisZonesArea(SettingsLeft left, SettingsRight right) {
    return SizedBox(
      width: _w,
      height: _h,
      child: Stack(
        children: [
          // Подложка — замените Colors.black на нужный цвет фона программы
          Container(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment. centerLeft ,
              colors: [HexColor(left.leftColumnColor), HexColor(right.rightColumnColor)])), ),
          MediaQuery(
            data: MediaQuery.of(context).copyWith(size: Size(_w, _h)),
            child: const IrisRoot(),
          ),
        ],
      ),
    );
  }

  OverlayBounds _toBounds(_Rect r, double refW, double refH) {
    final scale = math.min(r.width / refW, r.height / refH).clamp(0.25, 2.0);
    return (
      left: r.left,
      top: r.top,
      width: r.width,
      height: r.height,
      scale: scale,
    );
  }

  Widget _buildProgramOverlay(SettingsHeader settingsHeader) {
    return ValueListenableBuilder<List<ZoneGeometry>>(
      valueListenable: ServerDataParser.contentZones,
      builder: (context, zones, _) {
        final finder = _FreeRectFinder(
          screenW: _w,
          screenH: _h,
          refW: _refColumnsWidth,
          refH: _refColumnsHeight,
        );
        final split = finder.findBestSplit(zones);

        final leftBounds = _toBounds(
          split.leftRect,
          _refColumnsWidth,
          _refColumnsHeight,
        );
        final rightBounds = _toBounds(
          split.rightRect,
          _refColumnsWidth,
          _refColumnsHeight,
        );

        return Stack(
          children: [
            Positioned(
              left: leftBounds.left,
              top: leftBounds.top,
              width: leftBounds.width,
              height: leftBounds.height,
              child: _buildLeftColumn(settingsHeader, leftBounds.scale),
            ),
            Positioned(
              left: rightBounds.left,
              top: rightBounds.top,
              width: rightBounds.width,
              height: rightBounds.height,
              child: _buildRightColumn(settingsHeader, rightBounds.scale),
            ),
          ],
        );
      },
    );
  }
}

typedef OverlayBounds = ({
  double left,
  double top,
  double width,
  double height,
  double scale,
});

typedef _Rect = ({double left, double top, double width, double height});

class _FreeRectFinder {
  final double screenW;
  final double screenH;
  final double refW;
  final double refH;

  _FreeRectFinder({
    required this.screenW,
    required this.screenH,
    required this.refW,
    required this.refH,
  });

  bool _overlaps(
    double ax1,
    double ay1,
    double ax2,
    double ay2,
    double bx1,
    double by1,
    double bx2,
    double by2, [
    double tol = 0.5,
  ]) {
    return ax1 < bx2 - tol &&
        ax2 > bx1 + tol &&
        ay1 < by2 - tol &&
        ay2 > by1 + tol;
  }

  /// Находит самый большой (по scale, при равенстве — по площади) свободный
  /// прямоугольник строго внутри [xMin,xMax] x [0,screenH], не пересекающий zones.
  _Rect _bestFreeRect(List<ZoneGeometry> zones, double xMin, double xMax) {
    if (xMax - xMin <= 0) {
      return (left: xMin, top: 0, width: 0, height: 0);
    }

    final xs = <double>{xMin, xMax};
    final ys = <double>{0, screenH};
    for (final z in zones) {
      final zx1 = z.x.clamp(xMin, xMax);
      final zx2 = (z.x + z.width).clamp(xMin, xMax);
      if (zx2 > zx1) {
        xs.add(zx1);
        xs.add(zx2);
      }
      ys.add(z.y.clamp(0, screenH));
      ys.add((z.y + z.height).clamp(0, screenH));
    }
    final xList = xs.toList()..sort();
    final yList = ys.toList()..sort();

    double bestScale = -1;
    double bestArea = -1;
    _Rect best = (left: xMin, top: 0, width: 0, height: 0);

    for (var i = 0; i < xList.length; i++) {
      for (var j = i + 1; j < xList.length; j++) {
        final x1 = xList[i];
        final x2 = xList[j];
        final w = x2 - x1;
        if (w <= 0) continue;

        for (var k = 0; k < yList.length; k++) {
          for (var l = k + 1; l < yList.length; l++) {
            final y1 = yList[k];
            final y2 = yList[l];
            final h = y2 - y1;
            if (h <= 0) continue;

            var blocked = false;
            for (final z in zones) {
              if (_overlaps(
                x1,
                y1,
                x2,
                y2,
                z.x,
                z.y,
                z.x + z.width,
                z.y + z.height,
              )) {
                blocked = true;
                break;
              }
            }
            if (blocked) continue;

            final scale = math.min(w / refW, h / refH);
            final area = w * h;
            if (scale > bestScale || (scale == bestScale && area > bestArea)) {
              bestScale = scale;
              bestArea = area;
              best = (left: x1, top: y1, width: w, height: h);
            }
          }
        }
      }
    }
    return best;
  }

  List<double> _generateSplitCandidates(List<ZoneGeometry> zones, double screenW) {
    var candidates = <double>{0, screenW};
    for (final z in zones) {
      candidates.add(z.x.clamp(0, screenW));
      candidates.add((z.x + z.width).clamp(0, screenW));
    }

    // Добавляем середины между соседними точками несколько раз подряд,
    // чтобы найти хорошую точку разреза даже там, где нет ни одной
    // границы рекламы (т.е. в чисто свободном пространстве).
    for (var pass = 0; pass < 5; pass++) {
      final sorted = candidates.toList()..sort();
      final midpoints = <double>{};
      for (var i = 0; i < sorted.length - 1; i++) {
        midpoints.add((sorted[i] + sorted[i + 1]) / 2);
      }
      candidates.addAll(midpoints);
    }

    final result = candidates.toList()..sort();
    return result;
  }

  ({_Rect leftRect, _Rect rightRect}) findBestSplit(List<ZoneGeometry> zones) {
    final splits = _generateSplitCandidates(zones, screenW);

    double bestScore = -1;
    _Rect bestLeft = (left: 0, top: 0, width: 0, height: 0);
    _Rect bestRight = (left: 0, top: 0, width: 0, height: 0);

    for (final splitX in splits) {
      if (splitX <= 0 || splitX >= screenW) continue;
  
      final leftRect = _bestFreeRect(zones, 0, splitX);
      final rightRect = _bestFreeRect(zones, splitX, screenW);
  
      final leftScale = math.min(leftRect.width / refW, leftRect.height / refH);
      final rightScale = math.min(rightRect.width / refW, rightRect.height / refH);
  
      final score = math.min(leftScale, rightScale);
  
      if (score > bestScore) {
        bestScore = score;
        bestLeft = leftRect;
        bestRight = rightRect;
      }
    }

    return (leftRect: bestLeft, rightRect: bestRight);
  }
}
