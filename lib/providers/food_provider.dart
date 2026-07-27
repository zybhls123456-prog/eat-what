import 'package:flutter/foundation.dart';
import '../models/food_item.dart';
import '../models/food_category.dart';
import '../database/database_helper.dart';

class FoodProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<FoodCategory> _categories = [];
  List<FoodItem> _items = [];
  bool _isLoading = false;

  List<FoodCategory> get categories => _categories;
  List<FoodItem> get items => _items;
  bool get isLoading => _isLoading;

  List<FoodItem> get availableItems =>
      _items.where((i) => !i.isConsumed).toList();

  List<FoodItem> get nearExpiryItems {
    return _items
        .where((i) =>
            !i.isConsumed &&
            i.expiryDate != null &&
            i.daysUntilExpiry >= 0 &&
            i.daysUntilExpiry <= 7)
        .toList()
      ..sort((a, b) => a.daysUntilExpiry.compareTo(b.daysUntilExpiry));
  }

  List<FoodItem> get expiredItems {
    return _items
        .where((i) =>
            !i.isConsumed && i.expiryDate != null && i.daysUntilExpiry < 0)
        .toList()
      ..sort((a, b) => a.daysUntilExpiry.compareTo(b.daysUntilExpiry));
  }

  List<FoodItem> getItemsByCategory(int categoryId) {
    return _items
        .where((i) => !i.isConsumed && i.categoryId == categoryId)
        .toList();
  }

  FoodCategory? getCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    _categories = await _db.getCategories();
    _items = await _db.getFoodItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(FoodItem item) async {
    await _db.insertFoodItem(item);
    _items.insert(0, item);
    notifyListeners();
  }

  Future<void> updateItem(FoodItem item) async {
    await _db.updateFoodItem(item);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
    notifyListeners();
  }

  Future<void> consumeItem(int id) async {
    await _db.consumeFoodItem(id);
    final index = _items.indexWhere((i) => i.id == id);
    if (index != -1) {
      _items[index] = _items[index].copyWith(isConsumed: true);
    }
    notifyListeners();
  }

  Future<void> deleteItem(int id) async {
    await _db.deleteFoodItem(id);
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  int get expiringCount => nearExpiryItems.length + expiredItems.length;
}
