import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final ExpiryStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: config.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 12, color: config.color),
          const SizedBox(width: 4),
          Text(
            config.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: config.color,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeConfig _getConfig() {
    switch (status) {
      case ExpiryStatus.expired:
        return _BadgeConfig(AppTheme.error, Icons.warning_amber_rounded, '已过期');
      case ExpiryStatus.critical:
        return _BadgeConfig(AppTheme.error, Icons.alarm, '紧急');
      case ExpiryStatus.soon:
        return _BadgeConfig(AppTheme.warning, Icons.access_time, '临期');
      case ExpiryStatus.normal:
        return _BadgeConfig(AppTheme.secondary, Icons.check_circle, '正常');
    }
  }
}

class _BadgeConfig {
  final Color color;
  final IconData icon;
  final String label;
  _BadgeConfig(this.color, this.icon, this.label);
}
