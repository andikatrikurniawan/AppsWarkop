class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String? photoUrl;
  final int balance;
  final int points;
  final String memberTier;
  final bool isEmailVerified;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    this.photoUrl,
    this.balance = 25000, // Bonus saldo pembuka untuk member baru
    this.points = 100, // Bonus poin pembuka
    this.memberTier = 'Silver',
    this.isEmailVerified = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Mengembalikan URL avatar aktual atau avatar inisial bergradien kopi otomatis
  String get effectiveAvatarUrl {
    if (photoUrl != null && photoUrl!.trim().isNotEmpty) {
      return photoUrl!.trim();
    }
    final cleanName = name.trim().isNotEmpty ? name.trim() : 'Warkop';
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(cleanName)}&background=4E342E&color=FFFFFF&size=256&bold=true&font-size=0.4';
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? password,
    String? photoUrl,
    int? balance,
    int? points,
    String? memberTier,
    bool? isEmailVerified,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      photoUrl: photoUrl ?? this.photoUrl,
      balance: balance ?? this.balance,
      points: points ?? this.points,
      memberTier: memberTier ?? this.memberTier,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'photoUrl': photoUrl,
      'balance': balance,
      'points': points,
      'memberTier': memberTier,
      'isEmailVerified': isEmailVerified,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
      password: json['password'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      memberTier: json['memberTier'] as String? ?? 'Silver',
      isEmailVerified: (json['isEmailVerified'] as bool?) ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
