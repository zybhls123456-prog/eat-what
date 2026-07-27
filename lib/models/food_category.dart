class FoodCategory {
  final int? id;
  final String name;
  final String emoji;
  final int color;

  FoodCategory({
    this.id,
    required this.name,
    required this.emoji,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'emoji': emoji,
      'color': color,
    };
  }

  factory FoodCategory.fromMap(Map<String, dynamic> map) {
    return FoodCategory(
      id: map['id'] as int?,
      name: map['name'] as String,
      emoji: map['emoji'] as String,
      color: map['color'] as int,
    );
  }

  static List<FoodCategory> defaults() {
    return [
      FoodCategory(name: '蔬菜', emoji: '🥬', color: 0xFF6BCB77),
      FoodCategory(name: '水果', emoji: '🍎', color: 0xFFFF6B6B),
      FoodCategory(name: '肉类', emoji: '🥩', color: 0xFFE17055),
      FoodCategory(name: '海鲜', emoji: '🦐', color: 0xFF74B9FF),
      FoodCategory(name: '乳制品', emoji: '🥛', color: 0xFFDFE6E9),
      FoodCategory(name: '蛋类', emoji: '🥚', color: 0xFFFFEAA7),
      FoodCategory(name: '主食', emoji: '🍚', color: 0xFFFDCB6E),
      FoodCategory(name: '调味料', emoji: '🧂', color: 0xFFB2BEC3),
      FoodCategory(name: '饮料', emoji: '🧃', color: 0xFF81ECEC),
      FoodCategory(name: '零食', emoji: '🍪', color: 0xFFFDA7DF),
      FoodCategory(name: '冷冻食品', emoji: '🧊', color: 0xFF74B9FF),
      FoodCategory(name: '其他', emoji: '📦', color: 0xFFA29BFE),
    ];
  }
}
