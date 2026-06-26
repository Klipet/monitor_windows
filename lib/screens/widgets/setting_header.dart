import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:monitor_windows/enams/iris_status_enum.dart';
import 'package:monitor_windows/hive_db/hive_db_setting.dart';
import 'package:monitor_windows/services/iris_get_adb_service.dart';
import 'package:provider/provider.dart';
import 'package:sound_library/sound_library.dart';
import 'package:window_manager/window_manager.dart';
import 'package:filepicker_windows/filepicker_windows.dart';
import '../../providers/settings_header.dart';
import '../../services/device_info_collector.dart';
import '../../services/register_iris_service.dart';
import 'package:iris360_plugin/iris.dart';
import 'color_picker_button.dart';

class SettingHeader extends StatefulWidget {
  final VoidCallback? onRefreshIrisHeader; // ✅


  const SettingHeader({super.key, this.onRefreshIrisHeader});

  @override
  State<SettingHeader> createState() => _SettingHeaderState();
}

class _SettingHeaderState extends State<SettingHeader> {
  final _textController = TextEditingController();
  final _minuteController = TextEditingController();
  final _irisCode = TextEditingController();
  Sounds _selectedSound = Sounds.success;
  final _irisService =  IrisGetAdbService();

  static const _availableSounds = [
    Sounds.open, Sounds.orderComplete, Sounds.woodHit, Sounds.welcome,
    Sounds.intro, Sounds.drag, Sounds.deleted, Sounds.click,
    Sounds.cashingMachine, Sounds.addToCart, Sounds.action, Sounds.success,
  ];

  static const _sizeBoxVariants = [2, 3, 4, 5];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = Provider.of<SettingsHeader>(context, listen: false);
      _textController.text = s.textTitle;
      _minuteController.text = s.deleteHours.toString();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _minuteController.dispose();
    _irisCode.dispose();
    super.dispose();
  }

  Future<void> _pickImage(SettingsHeader s) async {
    await WindowManager.instance.setAlwaysOnTop(false);
    final file = OpenFilePicker()
      ..filterSpecification = {
        'image (*.jpg)': '*.jpg',
        'image (*.png)': '*.png',
        'image(*.jpeg)': '*.jpeg'
      };
    final result = file.getFile();
    if (result != null) await s.updateSelectedImage(File(result.path));
    await WindowManager.instance.setAlwaysOnTop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<SettingsHeader>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sound
        Row(
          children: [
            DropdownButton<Sounds>(
              value: s.sounds,
              items: _availableSounds
                  .map((v) => DropdownMenuItem(value: v, child: Text(v.toString())))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _selectedSound = v);
                s.updateSounds(v);
              },
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                  HexColor('#919791'),
                ),
                foregroundColor: WidgetStateProperty.all(
                  Colors.white,
                ),
                elevation: WidgetStateProperty.all(8),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              onPressed: () => SoundPlayer.play(
                _selectedSound,
                volume: 3,
                position: const Duration(microseconds: 500),
              ),
              child: const Text('Play Sound'),
            ),
          ],
        ),

        // Checkboxes
        _LabeledCheckbox(
          label: s.soundActive ? 'Sound: Enable' : 'Sound: Disable',
          value: s.soundActive,
          onChanged: s.updateSoundsActive,
        ),
        _LabeledCheckbox(
          label: s.videoPlayer ? 'Video: Enable' : 'Video: Disable',
          value: s.videoPlayer,
          onChanged: s.updateShowVideoPlayer,
        ),
        _LabeledCheckbox(
          label: s.dopMenu ? 'Фото на пол экрана' : 'Не на пол экрана',
          value: s.dopMenu,
          onChanged: s.updateDopMenu,
        ),

        _LabeledCheckbox(label: s.irisActive ? 'Iris активен': 'Iris не активен',
            value: s.irisActive,
            onChanged: s.updateIris
        ),

        // Заменить одиночный TextField на Row с кнопкой:
        s.irisActive ? Row(
          children: [
            const SizedBox(width: 12),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                  switch (s.irisStatus) {
                  IrisStatusEnum.success       => Colors.green,
                  IrisStatusEnum.licenseDenied => Colors.orange,
                  IrisStatusEnum.error         => Colors.red,
                  _                        => HexColor('#919791'),
                },
                ),
                foregroundColor: WidgetStateProperty.all(Colors.white),
                elevation: WidgetStateProperty.all(8),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
              onPressed:() => openIrisSettings(context),
              child: const Text('Активировать'),
            ),
            const SizedBox(width: 5),
          ],
        ) : Container(),
        const SizedBox(height: 15),
        // Hours
        TextField(
          controller: _minuteController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
          ],
          decoration: const InputDecoration(
            labelText: 'Receipt visibility time (Hours)',
          ),
          onChanged: (v) {
            final parsed = int.tryParse(v);
            if (parsed != null) s.updateDeleteHours(parsed);
          },
        ),

        // Size box
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              const Text('Setting Size Box'),
              const SizedBox(width: 12),
              DropdownButton<int>(
                value: s.sizeBox,
                items: _sizeBoxVariants
                    .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) s.updateSizeBox(v);
                },
              ),
            ],
          ),
        ),

        // Image
        Row(
          children: [
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                  HexColor('#919791'),
                ),
                foregroundColor: WidgetStateProperty.all(
                  Colors.white,
                ),
                elevation: WidgetStateProperty.all(8),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              onPressed: () => _pickImage(s),
              child: const Text('Select Image'),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                  HexColor('#919791'),
                ),
                foregroundColor: WidgetStateProperty.all(
                  Colors.white,
                ),
                elevation: WidgetStateProperty.all(8),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              onPressed: () => s.updateSelectedImage(null),
              child: const Text('Delete Image'),
            ),
          ],

        ),
        const SizedBox(height: 15),
        Row(
          children: [
            _AlignButtonIcon(Icons.border_right_outlined,
                    () => s.updateAgnmentHeader(Alignment.centerRight),
                isActive: s.alignment == Alignment.centerRight),
            _AlignButtonIcon(Icons.border_bottom_outlined,
                    () => s.updateAgnmentHeader(Alignment.bottomCenter),
                isActive: s.alignment == Alignment.bottomCenter),
            _AlignButtonIcon(Icons.border_left_outlined,
                    () => s.updateAgnmentHeader(Alignment.centerLeft),
                isActive: s.alignment == Alignment.centerLeft),
            _AlignButtonIcon(Icons.border_top_outlined,
                    () => s.updateAgnmentHeader(Alignment.topCenter),
                isActive: s.alignment == Alignment.topCenter),
          ],
        ),
      ],
    );
  }






  Future<IrisStatusEnum> _activateIris() async {
    final request = await DeviceInfoCollector.collect(
      pairingCode: _irisCode.text.trim(),
    );
    try {
      final result = await RegisterIrisService().registerDevice(request);

      if (result.errorCode == 0 && result.data != null) {
        final data = result.data!;
        await HiveDBSetting.setIrisApi(data.deviceKey ?? '');
        return IrisStatusEnum.success;
      }
    } catch (e) {
      debugPrint('Ошибка: $e');
      return IrisStatusEnum.error;
    }
    return IrisStatusEnum.loading;
  }
}

class _LabeledCheckbox extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _LabeledCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label),
        Checkbox(
          value: value,
          onChanged: (v) => onChanged(v!),
        ),
      ],
    );
  }
}


class _AlignButtonIcon extends StatelessWidget {
  final IconData asset;
  final VoidCallback onPressed;
  final bool isActive;

  const _AlignButtonIcon(this.asset, this.onPressed, {this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive ? Colors.green.withOpacity(0.2) : null,
        side: BorderSide(
          color: isActive ? Colors.green : Colors.grey,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Icon(asset, size: 40, color: isActive ? Colors.green : Colors.black),
    );
  }
}