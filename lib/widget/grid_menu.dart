import 'package:flutter/material.dart';
import '../models/model_menu.dart';
import 'menu_card.dart';

class MenuGrid extends StatelessWidget {
  final List<MenuModel> menus;

  const MenuGrid({
    super.key,
    required this.menus,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: menus.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return MenuCard(menu: menus[index]);
      },
    );
  }
}

class GridMinuman extends StatelessWidget {
  final List<MenuModel> menuMinuman;

  const GridMinuman({
    super.key,
    required this.menuMinuman,
  });

  @override
  Widget build(BuildContext context) {
    return MenuGrid(menus: menuMinuman);
  }
}

class GridMakanan extends StatelessWidget {
  final List<MenuModel> menuMakanan;

  const GridMakanan({
    super.key,
    required this.menuMakanan,
  });

  @override
  Widget build(BuildContext context) {
    return MenuGrid(menus: menuMakanan);
  }
}