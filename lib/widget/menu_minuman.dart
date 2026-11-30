import 'package:flutter/material.dart';
import '../models/model_menu.dart';
import 'menu_card.dart';

class MenuMinuman extends StatelessWidget {
  final MenuModel menu;

  const MenuMinuman({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return MenuCard(menu: menu);
  }
}