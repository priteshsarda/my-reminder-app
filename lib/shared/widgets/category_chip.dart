import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';

class CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool compact;

  const CategoryChip({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseBg = isSelected
        ? category.color.withValues(alpha: 0.18)
        : (isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight);

    final borderColor = isSelected
        ? category.color
        : (isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight);

    final textColor = isSelected
        ? category.color
        : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);

    final iconColor = isSelected ? category.color : category.color.withValues(alpha: 0.85);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 4 : 7,
        ),
        decoration: BoxDecoration(
          color: baseBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: compact ? 13 : 15,
              color: iconColor,
            ),
            const SizedBox(width: 5),
            Text(
              category.name,
              style: TextStyle(
                color: textColor,
                fontSize: compact ? 11 : 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
