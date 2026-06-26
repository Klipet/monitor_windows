import 'dart:async';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:webview_windows/webview_windows.dart';
import '../../enams/content_type_enum.dart';
import '../../models/device_assignment_response_model.dart';
import 'package:flutter/material.dart';


class ZonePlaylistWidget extends StatefulWidget {
  final BindingEntry entry;

  const ZonePlaylistWidget({super.key, required this.entry});

  @override
  State<ZonePlaylistWidget> createState() => _ZonePlaylistWidgetState();
}

class _ZonePlaylistWidgetState extends State<ZonePlaylistWidget> {
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    final items = widget.entry.items;
    if (items.isEmpty) return;

    final duration = items[_currentIndex].durationSec;
    _timer = Timer(Duration(seconds: duration), () {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % items.length;
      });
      _startTimer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.entry.items;
    if (items.isEmpty) return const SizedBox.shrink();

    final item = items[_currentIndex];

    return Container(
      color: Colors.transparent,
        child: _buildItem(item));
  }

  Widget _buildItem(ContentItem item) {
    switch (item.type) {
      case ContentTypeEnum.image:
        return Image.network(
          item.src ?? '',
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
        );
      case ContentTypeEnum.video:
      // TODO: заменить на video_player
        return  _VideoZoneWidget(src: item.src ?? '');
      case ContentTypeEnum.html:
      // TODO: заменить на webview
        return _WebViewZoneWidget(src: item.src ?? '');
      case ContentTypeEnum.url:
        return _WebViewZoneWidget(src: item.src ?? '');
      case ContentTypeEnum.ticker:
        return Container(
          alignment: Alignment.center,
          child: Text(
            item.src ?? '',
          //  style: const TextStyle(color: Colors.white, fontSize: 24),
            textAlign: TextAlign.center,
          ),
        );
      case ContentTypeEnum.none:
        return const SizedBox.shrink();
    }
  }
}

class _VideoZoneWidget extends StatefulWidget {
  final String src;
  const _VideoZoneWidget({required this.src});

  @override
  State<_VideoZoneWidget> createState() => _VideoZoneWidgetState();
}

class _VideoZoneWidgetState extends State<_VideoZoneWidget> {
    Player? _player;
    VideoController? _controller;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _player = Player();
    await _player!.setVolume(0);
    _controller = VideoController(_player!);
    await _player!.open(Media(widget.src));
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _disposed = true;
    Future.microtask(() async {
      try {
        await _player?.dispose();
      } catch (e) {
        debugPrint('Player dispose error: $e');
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) {
      return const ColoredBox(color: Colors.black);
    }
    return Video(controller: _controller!);
  }
}

class _WebViewZoneWidget extends StatefulWidget {
  final String src;
  const _WebViewZoneWidget({required this.src});

  @override
  State<_WebViewZoneWidget> createState() => _WebViewZoneWidgetState();
}

class _WebViewZoneWidgetState extends State<_WebViewZoneWidget> {
  final _controller = WebviewController();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _controller.initialize();
    await _controller.loadUrl(widget.src);
    if (mounted) setState(() => _isInitialized = true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) return const ColoredBox(color: Colors.black);
    return Webview(_controller);
  }
}