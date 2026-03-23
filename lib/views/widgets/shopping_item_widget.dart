import 'package:flutter/material.dart';
import '../../domain/entities/shopping_item.dart';

class ShoppingItemWidget extends StatelessWidget {
  final ShoppingItem item;
  final ValueChanged<bool?>? onChanged;
  final VoidCallback? onDismissed;

  const ShoppingItemWidget({
    super.key,
    required this.item,
    this.onChanged,
    this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checked = item.isChecked;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline_rounded,
                color: Colors.red[400], size: 22),
            const SizedBox(height: 3),
            Text('Xóa',
                style: TextStyle(
                    color: Colors.red[400],
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      child: GestureDetector(
        onTap: () => onChanged?.call(!checked),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: checked
                ? (isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.grey.withValues(alpha: 0.06))
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: checked
                  ? Colors.transparent
                  : Theme.of(context).dividerColor.withValues(alpha: 0.6),
              width: 1,
            ),
            boxShadow: checked
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ],
          ),
          child: Row(
            children: [
              // ── Custom circular checkbox ──
              _CircleCheck(
                checked: checked,
                onTap: () => onChanged?.call(!checked),
              ),
              const SizedBox(width: 14),

              // ── Name + quantity ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: checked ? FontWeight.normal : FontWeight.w600,
                        color: checked
                            ? Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.35)
                            : Theme.of(context).colorScheme.onSurface,
                        decoration:
                            checked ? TextDecoration.lineThrough : TextDecoration.none,
                        decorationColor: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.35),
                      ),
                      child: Text(item.name),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_fmtQty(item.quantity)} ${item.unit}',
                      style: TextStyle(
                        fontSize: 12,
                        color: checked
                            ? Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.25)
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Quantity badge (chỉ hiện khi chưa mua) ──
              if (!checked)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE67E22).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_fmtQty(item.quantity)} ${item.unit}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE67E22),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmtQty(double q) =>
      q % 1 == 0 ? q.toInt().toString() : q.toString();
}

// ── Animated circular checkbox ──────────────────────────
class _CircleCheck extends StatelessWidget {
  final bool checked;
  final VoidCallback onTap;

  const _CircleCheck({required this.checked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? const Color(0xFFE67E22) : Colors.transparent,
          border: Border.all(
            color: checked
                ? const Color(0xFFE67E22)
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25),
            width: 2,
          ),
          boxShadow: checked
              ? [
                  BoxShadow(
                    color: const Color(0xFFE67E22).withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: checked
              ? const Icon(Icons.check_rounded,
                  key: ValueKey('check'), size: 15, color: Colors.white)
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ),
    );
  }
}
