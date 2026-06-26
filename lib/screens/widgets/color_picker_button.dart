import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:hexcolor/hexcolor.dart';

class ColorPickerButton extends StatefulWidget {
  final String label;
  final String defaultColor;
  final String currentColor;
  final ValueChanged<String> onColorChanged;

  const ColorPickerButton({
    super.key,
    required this.label,
    required this.defaultColor,
    required this.currentColor,
    required this.onColorChanged,
  });

  @override
  State<ColorPickerButton> createState() => _ColorPickerButtonState();
}

class _ColorPickerButtonState extends State<ColorPickerButton> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Select Color', style: TextStyle(color: HexColor('#7AB207')),),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: HexColor(widget.currentColor),
            onColorChanged: (color) =>
                widget.onColorChanged(colorToHex(color)),
            hexInputBar: true,
            hexInputController: _controller,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                setState(() => _controller.text = widget.defaultColor),
            child: Text('Default', style: TextStyle(color: HexColor('#7AB207'))),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child:  Text('Done', style: TextStyle(color: HexColor('#7AB207'))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 5.0),
      child: ElevatedButton(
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
        onPressed: _open,
        child: Text(widget.label,  style: TextStyle(color: Colors.white)),
      ),
    );
  }
}