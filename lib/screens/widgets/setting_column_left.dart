import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../consts/colors.dart';
import '../../providers/settings_left.dart';
import 'color_picker_button.dart';

class SettingColumnLeft extends StatefulWidget {
  const SettingColumnLeft({super.key});

  @override
  State<SettingColumnLeft> createState() => _SettingColumnLeftState();
}

class _SettingColumnLeftState extends State<SettingColumnLeft> {
  final _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = Provider.of<SettingsLeft>(context, listen: false);
      _titleController.text = s.textLeftTitle;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<SettingsLeft>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Left column title'),
          onChanged: s.updateLeftTitle,
        ),
        ColorPickerButton(
          label: 'Column Color',
          defaultColor: colorLeft,
          currentColor: s.leftColumnColor,
          onColorChanged: s.updateLeftColumnColor,
        ),
        ColorPickerButton(
          label: 'Title Color',
          defaultColor: colorLeftBox,
          currentColor: s.titleColorBox,
          onColorChanged: s.updateTitleColorBox,
        ),
        ColorPickerButton(
          label: 'Text Color',
          defaultColor: colorTextTitleLeft,
          currentColor: s.leftColorText,
          onColorChanged: s.updateLeftColorText,
        ),
      ],
    );
  }
}