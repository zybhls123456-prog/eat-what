import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/food_item.dart';
import '../models/food_category.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';
import 'category_icon.dart';

class FoodCard extends StatelessWidget {
  final FoodItem item;
  final FoodCategory category;
  final VoidCallback? onTap;
  final VoidCallback? onConsume;
  final VoidCallback? onDelete;

  const FoodCard({
    super.key,
    required this.item,
    required this.category,
    this.onTap,
    this.onConsume,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CategoryIcon(
                category: category,
                size: 50,
                showLabel: false,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        StatusBadge(status: item.expiryStatus),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _infoChip(
                          Icons.inventory_2_outlined,
                          '${item.quantity} ${item.unit}',
                        ),
                        const SizedBox(width: 12),
                        if (item.expiryDate != null)
                          _infoChip(
                            Icons.calendar_today_outlined,
                            DateFormat('MM/dd').format(item.expiryDate!),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onConsume != null)
                IconButton(
                  icon: const Icon(Icons.check_circle_outline,
                      color: AppTheme.secondary),
                  onPressed: onConsume,
                  tooltip: '已消耗',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
