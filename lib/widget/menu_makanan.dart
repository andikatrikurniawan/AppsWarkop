import 'package:flutter/material.dart';
import '../models/model_menu.dart';
import 'menu_card.dart';

class MenuMakanan extends StatelessWidget {
  final MenuModel menu;

  const MenuMakanan({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return MenuCard(menu: menu);
  }
}