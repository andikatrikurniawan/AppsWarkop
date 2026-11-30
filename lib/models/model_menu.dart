enum MenuCategory {
  semua,
  minuman,
  makanan,
}

class MenuModel {
  final String id;
  final String name;
  final int price;
  final String image;
  final MenuCategory category;
  final String description;
  final double rating;
  final bool isFavorite;
  final bool isAvailable;

  MenuModel({
    String? id,
    required this.name,
    required this.price,
    required this.image,
    this.category = MenuCategory.minuman,
    this.description = 'Menu lezat pilihan khas Warung Dayat disajikan segar untuk Anda.',
    this.rating = 4.8,
    this.isFavorite = false,
    this.isAvailable = true,
  }) : id = id ?? name.toLowerCase().replaceAll(' ', '_');
}

final List<MenuModel> menuMinuman = [
  MenuModel(
    name: "Kopi Susu Gula Aren",
    price: 18000,
    image: "images/gula_aren.jpg",
    category: MenuCategory.minuman,
    description: "Espresso robusta mantap dipadukan susu creamy dan gula aren murni.",
    rating: 4.9,
    isFavorite: true,
  ),
  MenuModel(
    name: "Cappuccino",
    price: 18000,
    image: "images/capucino.jpg",
    category: MenuCategory.minuman,
    description: "Kombinasi seimbang espresso, susu steamed, dan foam lembut bertabur cokelat.",
    rating: 4.8,
    isFavorite: true,
  ),
  MenuModel(
    name: "Caffe Latte",
    price: 20000,
    image: "images/latte.jpg",
    category: MenuCategory.minuman,
    description: "Espresso lembut berpadu susu segar gurih dengan latte art istimewa.",
    rating: 4.7,
  ),
  MenuModel(
    name: "Americano",
    price: 17000,
    image: "images/americano.jpg",
    category: MenuCategory.minuman,
    description: "Ekstraksi kopi murni dengan aroma kuat dan rasa khas tanpa pemanis.",
    rating: 4.6,
  ),
  MenuModel(
    name: "Kopi Susu Tradisional",
    price: 15000,
    image: "images/coffe_susu.jpg",
    category: MenuCategory.minuman,
    description: "Racikan kopi tubruk warkop legendaris dengan susu kental manis.",
    rating: 4.9,
    isFavorite: true,
  ),
  MenuModel(
    name: "Matcha Latte",
    price: 20000,
    image: "images/matcha_latte.jpg",
    category: MenuCategory.minuman,
    description: "Bubuk teh hijau Jepang premium berpadu susu segar creamy yang harum.",
    rating: 4.8,
  ),
  MenuModel(
    name: "Matcha Pure",
    price: 20000,
    image: "images/matcha.jpg",
    category: MenuCategory.minuman,
    description: "Teh hijau matcha otentik dengan kesegaran alami menyegarkan.",
    rating: 4.6,
  ),
  MenuModel(
    name: "Carabian Espresso",
    price: 17000,
    image: "images/carabian_espresso.jpg",
    category: MenuCategory.minuman,
    description: "Sensasi espresso pekat dengan sentuhan karamel hangat ala Karibia.",
    rating: 4.7,
  ),
  MenuModel(
    name: "Teh Tarik Warkop",
    price: 12000,
    image: "images/tehTarik.jpg",
    category: MenuCategory.minuman,
    description: "Teh pekat ditarik dengan susu khas warkop, menghasilkan buih yang nikmat.",
    rating: 4.8,
    isFavorite: true,
  ),
  MenuModel(
    name: "Chocolatos Float",
    price: 30000,
    image: "images/chocolatos.jpg",
    category: MenuCategory.minuman,
    description: "Minuman cokelat kental kaya rasa dengan topping cokelat leleh.",
    rating: 4.8,
  ),
];

final List<MenuModel> menuMakanan = [
  MenuModel(
    name: "Croissant Butter",
    price: 28000,
    image: "images/crossaint.jpg",
    category: MenuCategory.makanan,
    description: "Pastry renyah berlapis khas Prancis dengan mentega wangi gurih.",
    rating: 4.9,
    isFavorite: true,
  ),
  MenuModel(
    name: "Pain au Chocolat",
    price: 29000,
    image: "images/pain_choco.jpg",
    category: MenuCategory.makanan,
    description: "Roti pastry renyah dengan isian cokelat couverture lumer di tengah.",
    rating: 4.9,
  ),
  MenuModel(
    name: "Chicken Sandwich",
    price: 30000,
    image: "images/chicken.jpg",
    category: MenuCategory.makanan,
    description: "Roti panggang isi ayam krispi lembut, selada segar, dan saus spesial.",
    rating: 4.7,
  ),
  MenuModel(
    name: "Burger Beef Special",
    price: 35000,
    image: "images/burger.jpg",
    category: MenuCategory.makanan,
    description: "Daging sapi juicy dipanggang sempurna dengan keju leleh dan sayuran.",
    rating: 4.8,
    isFavorite: true,
  ),
  MenuModel(
    name: "Classic Cheesecake",
    price: 20000,
    image: "images/cheesscake.jpg",
    category: MenuCategory.makanan,
    description: "Kue keju lembut manis gurih dengan tekstur creamy memanjakan lidah.",
    rating: 4.8,
  ),
  MenuModel(
    name: "Rich Chocolate Cake",
    price: 20000,
    image: "images/chococake.jpg",
    category: MenuCategory.makanan,
    description: "Kue cokelat padat dan legit dengan ganache cokelat premium.",
    rating: 4.8,
  ),
  MenuModel(
    name: "Spaghetti Carbonara",
    price: 37000,
    image: "images/spageheti.jpg",
    category: MenuCategory.makanan,
    description: "Pasta kenyal dengan balutan saus krim keju gurih dan potongan daging gurih.",
    rating: 4.9,
    isFavorite: true,
  ),
  MenuModel(
    name: "Crispy French Fries",
    price: 15000,
    image: "images/kentang.jpg",
    category: MenuCategory.makanan,
    description: "Kentang goreng renyah bumbu gurih, cemilan pas untuk teman ngopi.",
    rating: 4.7,
  ),
  MenuModel(
    name: "Fried Crispy Shrimp",
    price: 20000,
    image: "images/udang.jpg",
    category: MenuCategory.makanan,
    description: "Udang goreng tepung krispi renyah dengan cocolan saus pedas manis.",
    rating: 4.6,
  ),
  MenuModel(
    name: "Scrambled Egg Toast",
    price: 20000,
    image: "images/omelete.jpg",
    category: MenuCategory.makanan,
    description: "Telur orak-arik lembut bumbu butter disajikan dengan roti panggang hangat.",
    rating: 4.7,
  ),
];

List<MenuModel> get allMenus => [...menuMinuman, ...menuMakanan];