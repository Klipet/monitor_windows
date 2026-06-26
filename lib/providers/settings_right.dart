import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';

import '../consts/colors.dart';
import 'settings_left.dart';


class SettingsRight extends ChangeNotifier {

  String _textRightTitle = 'Pregătite:';
  String _rightColumnColor = colorRight;
  String _rightColorText = colorTextTitleLeft;
  String _rightColorTitleBox = colorTitleRightBox;
  String _rightColorBorder = boxBorderColor;
  double _rightSizeText = 15.0;
  double _rightSizeBorder = 0.0;
  String _styleColumnRight = 'Roboto';
  Alignment _alignment = Alignment.bottomRight;




  String get rightColumnColor => _rightColumnColor;
  String get rightColorText => _rightColorText;
  String get rightColorTitleBox => _rightColorTitleBox;
  String get rightColorBorder => _rightColorBorder;
  String get textRightTitle => _textRightTitle;
  double get rightSizeText => _rightSizeText;
  double get rightSizeBorder => _rightSizeBorder;
  String get styleColumnRight => _styleColumnRight;
  Alignment get alignment => _alignment;



  SettingsRight() {
    _loadSettings();
  }
  void _loadSettings() async {
    var box = Hive.box('settings');
    _rightColorText = box.get('rightColorText', defaultValue: colorTextTitleLeft);
    _rightColumnColor = box.get('rightColumnColor', defaultValue: colorRight);
    _rightColorTitleBox = box.get('rightColorBox', defaultValue: colorTitleRightBox);
    _rightColorBorder = box.get('rightColorBorder', defaultValue: boxBorderColor);
    _rightSizeText = box.get('rightSizeText', defaultValue: 15.0);
    _rightSizeBorder = box.get('rightSizeBorder', defaultValue: 0.0);
    _textRightTitle = box.get('textRightTitle', defaultValue: 'Pregătite:');
    _styleColumnRight = box.get('styleColumnRight', defaultValue: 'Roboto');
    _alignment = box.get('alignment', defaultValue: Alignment.bottomRight);


    notifyListeners();
  }
  void _saveSettings() {
    var box = Hive.box('settings');
    box.put('rightColorText', _rightColorText);
    box.put('rightColumnColor', _rightColumnColor);
    box.put('rightColorBox', _rightColorTitleBox);
    box.put('rightColorBorder', _rightColorBorder);
    box.put('rightSizeText', _rightSizeText);
    box.put('textRightTitle', _textRightTitle);
    box.put('rightSizeBorder', _rightSizeBorder);
    box.put('styleColumnRight', _styleColumnRight);
    box.put('alignment', _alignment);

  }


  void updateRightSizeText(double size) {
    _rightSizeText = size;
    _saveSettings();
    notifyListeners();
  }
  void updateRightSizeBorder(double size) {
    _rightSizeBorder = size;
    _saveSettings();
    notifyListeners();
  }

  void updateRightColumnColor(String color) {
    _rightColumnColor = color;
    _saveSettings();
    notifyListeners();
  }
  void updateRightTitleBoxColor(String color) {
    _rightColorTitleBox = color;
    _saveSettings();
    notifyListeners();
  }
  void updateRightColorText(String color) {
    _rightColorText = color;
    _saveSettings();
    notifyListeners();
  }
  void updateRightColorBorder(String color) {
    _rightColorBorder = color;
    _saveSettings();
    notifyListeners();
  }

  void updateRightTitle(String text) {
    _textRightTitle = text;
    _saveSettings();
    notifyListeners();
  }
  void updateStyleColumnRight(String text) {
    _styleColumnRight = text;
    _saveSettings();
    notifyListeners();
  }
  void updateAlignment(Alignment aligmantRight){
    _alignment = aligmantRight;
    _saveSettings();
    notifyListeners();
  }


  void updateFromLeft(SettingsLeft leftSettings) {
    _rightColorText = leftSettings.leftColorText;
    _rightColorBorder = leftSettings.leftColorBorder;
    _rightSizeText = leftSettings.leftSizeText;
    _rightSizeBorder = leftSettings.leftSizeBorder;
    _styleColumnRight = leftSettings.styleColumnLeft;

    _saveSettings();
    notifyListeners();
  }

  void updateDefault(){
    _rightColumnColor = colorRight;
    _rightColorText = colorTextTitleLeft;
    _rightColorTitleBox = colorTitleRightBox;
    _textRightTitle = 'Pregătite:';
    _saveSettings();
    notifyListeners();
  }
}