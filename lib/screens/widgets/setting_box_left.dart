import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../consts/colors.dart';
import '../../providers/settings_box_left.dart';
import 'color_picker_button.dart';

class SettingBoxLeft extends StatelessWidget {
  const SettingBoxLeft({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<SettingsBoxLeft>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColorPickerButton(
          label: 'Background Box Color',
          defaultColor: colorLeftBox,
          currentColor: s.backgroundBoxColorLeft,
          onColorChanged: s.updateBackgroundBoxColor,
        ),
        ColorPickerButton(
          label: 'Text Box Color',
          defaultColor: colorTextBoxLeft,
          currentColor: s.textBoxColorLeft,
          onColorChanged: s.updateTextBoxColor,
        ),
      ],
    );
  }
}