import 'package:flutter/material.dart';
import '../models/food_category.dart';
import '../theme/app_theme.dart';

class CategoryIcon extends StatelessWidget {
  final FoodCategory category;
  final double size;
  final bool showLabel;

  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 60,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Color(category.color).withOpacity(0.2),
            borderRadius: BorderRadius.circular(size * 0.3),
            border: Border.all(
              color: Color(category.color).withOpacity(0.4),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              category.emoji,
              style: TextStyle(fontSize: size * 0.5),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 6),
          Text(
            category.name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
        ],
      ],
    );
  }
}
