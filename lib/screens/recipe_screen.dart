import 'dart:async';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../models/food_category.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';

class RecipeScreen extends StatefulWidget {
  final List<FoodItem> items;
  final List<FoodCategory> categories;

  const RecipeScreen({
    super.key,
    required this.items,
    required this.categories,
  });

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  String? _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _getRecommendation();
  }

  Future<void> _getRecommendation() async {
    setState(() {
      _loading = true;
      _result = null;
    });

    final result = await AiService.getRecipeRecommendation(
      items: widget.items,
      categories: widget.categories,
    );

    if (mounted) {
      setState(() {
        _result = result;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 推荐菜谱'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _getRecommendation,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppTheme.primary),
                  SizedBox(height: 20),
                  Text(
                    'AI 正在根据你的库存构思菜谱...',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : _result != null
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInventorySummary(),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.cardShadow,
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.auto_awesome,
                                    color: AppTheme.primary, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  '推荐结果',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildRecipeContent(_result!),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
    );
  }

  Widget _buildInventorySummary() {
    final categoryMap = {for (var c in widget.categories) c.id!: c};
    final summary = <String, List<String>>{};
    for (final item in widget.items) {
      final catName = categoryMap[item.categoryId]?.name ?? '未知';
      summary.putIfAbsent(catName, () => []);
      summary[catName]!.add('${item.name} ${item.quantity}${item.unit}');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '当前库存',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...summary.entries.map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 60,
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value.join('、'),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildRecipeContent(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        height: 1.8,
        color: AppTheme.textPrimary,
      ),
    );
  }
}
