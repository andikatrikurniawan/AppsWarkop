import 'model_menu.dart';

class CartModel {
  final MenuModel menu;
  int qty;
  String variant; // Panas / Dingin
  String sugarLevel; // Normal / Less Sugar / No Sugar
  String notes; // Catatan tambahan barista

  CartModel({
    required this.menu,
    this.qty = 1,
    this.variant = 'Dingin',
    this.sugarLevel = 'Normal',
    this.notes = '',
  });

  int get totalPrice => menu.price * qty;

  // Custom key to group items with identical customizations
  String get itemKey => '${menu.id}_${variant}_$sugarLevel';

  Map<String, dynamic> toJson() {
    return {
      'menu': {
        'id': menu.id,
        'name': menu.name,
        'price': menu.price,
        'image': menu.image,
        'category': menu.category.name,
        'description': menu.description,
        'rating': menu.rating,
      },
      'qty': qty,
      'variant': variant,
      'sugarLevel': sugarLevel,
      'notes': notes,
    };
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final menuJson = json['menu'] as Map<String, dynamic>;
    final categoryStr = menuJson['category'] as String? ?? 'minuman';
    final category = categoryStr == 'makanan' ? MenuCategory.makanan : MenuCategory.minuman;

    final menu = MenuModel(
      id: menuJson['id'] as String?,
      name: menuJson['name'] as String,
      price: (menuJson['price'] as num).toInt(),
      image: menuJson['image'] as String,
      category: category,
      description: menuJson['description'] as String? ?? '',
      rating: (menuJson['rating'] as num?)?.toDouble() ?? 4.8,
    );

    return CartModel(
      menu: menu,
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      variant: json['variant'] as String? ?? 'Dingin',
      sugarLevel: json['sugarLevel'] as String? ?? 'Normal',
      notes: json['notes'] as String? ?? '',
    );
  }
}