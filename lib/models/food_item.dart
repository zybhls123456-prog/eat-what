class FoodItem {
  final int? id;
  final String name;
  final int categoryId;
  final double quantity;
  final String unit;
  final DateTime? expiryDate;
  final DateTime purchaseDate;
  final String notes;
  final bool isConsumed;
  final DateTime createdAt;

  FoodItem({
    this.id,
    required this.name,
    required this.categoryId,
    required this.quantity,
    this.unit = '个',
    this.expiryDate,
    DateTime? purchaseDate,
    this.notes = '',
    this.isConsumed = false,
    DateTime? createdAt,
  })  : purchaseDate = purchaseDate ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  int get daysUntilExpiry {
    if (expiryDate == null) return 999;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  ExpiryStatus get expiryStatus {
    if (expiryDate == null) return ExpiryStatus.normal;
    final days = daysUntilExpiry;
    if (days < 0) return ExpiryStatus.expired;
    if (days <= 3) return ExpiryStatus.critical;
    if (days <= 7) return ExpiryStatus.soon;
    return ExpiryStatus.normal;
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category_id': categoryId,
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String(),
      'purchase_date': purchaseDate.toIso8601String(),
      'notes': notes,
      'is_consumed': isConsumed ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      categoryId: map['category_id'] as int,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String? ?? '个',
      expiryDate: map['expiry_date'] != null
          ? DateTime.parse(map['expiry_date'] as String)
          : null,
      purchaseDate: DateTime.parse(map['purchase_date'] as String),
      notes: map['notes'] as String? ?? '',
      isConsumed: (map['is_consumed'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  FoodItem copyWith({
    int? id,
    String? name,
    int? categoryId,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    DateTime? purchaseDate,
    String? notes,
    bool? isConsumed,
    DateTime? createdAt,
    bool clearExpiry = false,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: clearExpiry ? null : (expiryDate ?? this.expiryDate),
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      isConsumed: isConsumed ?? this.isConsumed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum ExpiryStatus {
  normal,
  soon,
  critical,
  expired,
}
