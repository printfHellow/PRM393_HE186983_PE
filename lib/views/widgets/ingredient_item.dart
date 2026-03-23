import 'package:flutter/material.dart';
import '../../domain/entities/ingredient.dart';

class IngredientItem extends StatelessWidget {
  final Ingredient ingredient;
  final bool isChecked;
  final bool showCheckbox;
  final ValueChanged<bool?>? onChanged;

  const IngredientItem({
    super.key,
    required this.ingredient,
    this.isChecked = false,
    this.showCheckbox = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFE67E22);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        children: [
          if (showCheckbox)
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: isChecked,
                onChanged: onChanged,
                activeColor: primaryColor,
              ),
            ),
          if (showCheckbox) const SizedBox(width: 12),
          Expanded(
            child: Text(
              ingredient.name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    decoration: isChecked ? TextDecoration.lineThrough : null,
                    // BUG FIX: Dùng withValues() thay cho withOpacity() (deprecated)
                    color: isChecked
                        ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)
                        : null,
                  ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              // BUG FIX: withOpacity() → withValues()
              color: primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${ingredient.quantity % 1 == 0 ? ingredient.quantity.toInt() : ingredient.quantity} ${ingredient.unit}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
