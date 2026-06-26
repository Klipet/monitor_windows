import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../consts/colors.dart';
import '../../providers/settings_box_right.dart';
import 'color_picker_button.dart';

class SettingBoxRight extends StatelessWidget {
  const SettingBoxRight({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<SettingsBoxRight>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColorPickerButton(
          label: 'Background Box Color',
          defaultColor: colorRightBox,
          currentColor: s.backgroundBoxColorRight,
          onColorChanged: s.updateBackgroundBoxColor,
        ),
        ColorPickerButton(
          label: 'Text Box Color',
          defaultColor: colorTextBoxRight,
          currentColor: s.textBoxColorRight,
          onColorChanged: s.updateTextBoxColor,
        ),
      ],
    );
  }
}