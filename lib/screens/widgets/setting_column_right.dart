import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../consts/colors.dart';
import '../../providers/settings_right.dart';
import 'color_picker_button.dart';

class SettingColumnRight extends StatefulWidget {
  const SettingColumnRight({super.key});

  @override
  State<SettingColumnRight> createState() => _SettingColumnRightState();
}

class _SettingColumnRightState extends State<SettingColumnRight> {
  final _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = Provider.of<SettingsRight>(context, listen: false);
      _titleController.text = s.textRightTitle;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<SettingsRight>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Right column title'),
          onChanged: s.updateRightTitle,
        ),
        ColorPickerButton(
          label: 'Column Color',
          defaultColor: colorRight,
          currentColor: s.rightColumnColor,
          onColorChanged: s.updateRightColumnColor,
        ),
        ColorPickerButton(
          label: 'Title Color',
          defaultColor: colorTitleRightBox,
          currentColor: s.rightColorText,
          onColorChanged: s.updateRightTitleBoxColor,
        ),
        ColorPickerButton(
          label: 'Text Color',
          defaultColor: colorTextTitleRight,
          currentColor: s.rightColorText,
          onColorChanged: s.updateRightColorText,
        ),

        // Alignment
        const SizedBox(height: 12),
        const Text('Alignment'),
        const SizedBox(height: 8),
        Row(
          children: [
            _AlignButton(Icons.border_right_outlined,
                    () => s.updateAlignment(Alignment.centerRight),
                isActive: s.alignment == Alignment.centerRight),
            SizedBox(height: 5.w,),
            _AlignButton(Icons.border_bottom_outlined,
                    () => s.updateAlignment(Alignment.bottomCenter),
                isActive: s.alignment == Alignment.bottomCenter),
            SizedBox(height: 5.w,),
            _AlignButton(Icons.border_left_outlined,
                    () => s.updateAlignment(Alignment.centerLeft),
                isActive: s.alignment == Alignment.centerLeft),
            SizedBox(height: 5.w,),
            _AlignButton(Icons.border_top_outlined,
                    () => s.updateAlignment(Alignment.topCenter),
                isActive: s.alignment == Alignment.topCenter),
          ],
        ),
      ],
    );
  }
}

class _AlignButton extends StatelessWidget {
  final IconData asset;
  final VoidCallback onPressed;
  final bool isActive;

  const _AlignButton(this.asset, this.onPressed, {this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return  OutlinedButton(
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

