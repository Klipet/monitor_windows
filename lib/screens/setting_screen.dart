import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

import 'widgets/setting_box_left.dart';
import 'widgets/setting_box_right.dart';
import 'widgets/setting_column_left.dart';
import 'widgets/setting_column_right.dart';
import 'widgets/setting_header.dart';

class SettingScreen extends StatefulWidget {
  final VoidCallback? onRefreshIris; // ✅
  const SettingScreen({super.key, this.onRefreshIris});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  int _selectedIndex = 0;
  late List<Widget> _pages;
  static const _sections = [
    (icon: Icons.tune, label: 'Header'),
    (icon: Icons.view_column_outlined, label: 'Column Left'),
    (icon: Icons.view_column, label: 'Column Right'),
    (icon: Icons.crop_square, label: 'Box Left'),
    (icon: Icons.square_outlined, label: 'Box Right'),
  ];
  @override
  void initState() {
    _pages = <Widget>[
      SettingHeader(onRefreshIrisHeader: widget.onRefreshIris,),
      SettingColumnLeft(),
      SettingColumnRight(),
      SettingBoxLeft(),
      SettingBoxRight(),
    ];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 720,
      height: 560,
      padding: EdgeInsets.only(top: 5, left: 5),
      decoration: BoxDecoration(
        color: Colors.transparent,
      //  borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // --- Левая панель ---
          Container(
            width: 200,
            decoration: BoxDecoration(
              color: HexColor('#F1f1f1'),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(25)),
              border: Border(
                right: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Material(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _sections.length,
                itemBuilder: (_, i) {
                  final section = _sections[i];
                  final selected = i == _selectedIndex;
                  return ListTile(
                    leading: Icon(
                      section.icon,
                      color: selected
                          ? HexColor('#7AB207')
                          : HexColor('#919791'),
                    ),
                    title: Text(
                      section.label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: selected
                            ? HexColor('#7AB207')
                            : HexColor('#919791'),
                      ),
                    ),
                    selected: selected,
                    selectedTileColor:
                    Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onTap: () => setState(() => _selectedIndex = i),
                  );
                },
              ),
            ),
          ),

          // --- Правая область ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _pages[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }
}