import '../consts/colors.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';

import 'settings_right.dart';

class SettingsLeft extends ChangeNotifier {
  String _textLeftTitle = 'În pregătire:';
  String _leftColumnColor = colorLeft;
  String _leftColorText = colorTextTitleLeft;
  String _titleColorBox = colorTitleLeftBox;
  String _leftColorBorder = boxBorderColor;
  double _leftSizeText = 15.0;
  double _leftSizeBorder = 0.0;
  String _styleColumnLeft = 'Roboto';



  String get leftColumnColor => _leftColumnColor;
  String get leftColorText => _leftColorText;
  String get leftColorBorder => _leftColorBorder;
  String get textLeftTitle => _textLeftTitle;
  String get titleColorBox => _titleColorBox;
  double get leftSizeText => _leftSizeText;
  double get leftSizeBorder => _leftSizeBorder;
  String get styleColumnLeft => _styleColumnLeft;




  SettingsLeft() {
    _loadSettings();
  }
  void _loadSettings() async {
    var box = Hive.box('settings');
    _leftColorText = box.get('leftColorText', defaultValue: colorTextTitleLeft);
    _leftColumnColor = box.get('leftColumnColor', defaultValue: colorLeft);
    _titleColorBox = box.get('titleColorBox', defaultValue: colorTitleLeftBox);
    _leftColorBorder = box.get('leftColorBorder', defaultValue: boxBorderColor);
    _leftSizeText = box.get('leftSizeText', defaultValue: 15.0);
    _leftSizeBorder = box.get('leftSizeBorder', defaultValue: 0.0);
    _textLeftTitle = box.get('textLeftTitle', defaultValue: 'În pregătire:');
    _styleColumnLeft = box.get('styleColumnLeft', defaultValue: 'Roboto');

    notifyListeners();
  }
  void _saveSettings() {
    var box = Hive.box('settings');
    box.put('leftColorText', _leftColorText);
    box.put('leftColumnColor', _leftColumnColor);
    box.put('titleColorBox', _titleColorBox);
    box.put('leftSizeText', _leftSizeText);
    box.put('textLeftTitle', _textLeftTitle);
    box.put('leftColorBorder', _leftColorBorder);
    box.put('leftSizeBorder', _leftSizeBorder);
    box.put('styleColumnLeft', _styleColumnLeft);

  }




  void updateLeftSizeText(double size) {
    _leftSizeText = size;
    _saveSettings();
    notifyListeners();
  }
  void updateLeftSizeBorder(double size) {
    _leftSizeBorder = size;
    _saveSettings();
    notifyListeners();
  }
  void updateLeftColumnColor(String color) {
    _leftColumnColor = color;
    _saveSettings();
    notifyListeners();
  }
  void updateLeftColorText(String color) {
    _leftColorText = color;
    _saveSettings();
    notifyListeners();
  }
  void updateTitleColorBox(String color) {
    _titleColorBox = color;
    _saveSettings();
    notifyListeners();
  }
  void updateLeftColorBorder(String color) {
    _leftColorBorder = color;
    _saveSettings();
    notifyListeners();
  }
  void updateLeftTitle(String text) {
    _textLeftTitle = text;
    _saveSettings();
    notifyListeners();
  }  void updateStyleColumnLeft(String text) {
    _styleColumnLeft = text;
    _saveSettings();
    notifyListeners();
  }
  void updateFromRight(SettingsRight rightSettings) {
    _leftColumnColor = rightSettings.rightColumnColor;
    _leftColorText = rightSettings.rightColorText;
    _leftColorBorder = rightSettings.rightColorBorder;
    _leftSizeText = rightSettings.rightSizeText;
    _leftSizeBorder = rightSettings.rightSizeBorder;
    _styleColumnLeft = rightSettings.styleColumnRight;
    _saveSettings();
    notifyListeners();
  }
  void updaateDefault(){
    _leftColumnColor = colorLeft;
    _leftColorText = colorTextTitleLeft;
    _titleColorBox = colorTitleLeftBox;
    _textLeftTitle = 'În pregătire:';
    _saveSettings();
    notifyListeners();
  }

}