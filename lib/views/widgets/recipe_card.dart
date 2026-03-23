import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../viewmodels/feasts/feast_list_viewmodel.dart';

class FeastCard extends StatelessWidget {
  final Feast feast;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const FeastCard({
    super.key,
    required this.feast,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFE67E22);
    const heartRed = Color(0xFFE74C3C);
    const blueColor = Color(0xFF3498DB);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/recipe_detail', arguments: feast),
      onLongPress: () => _showContextMenu(context),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image + actions ──
            Expanded(
              flex: 4,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor.withValues(alpha: 0.1), primaryColor.withValues(alpha: 0.2)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
                    child: Center(
                      child: Text(feast.imageEmoji, style: const TextStyle(fontSize: 56))),
                  ),
                  // Favorite button
                  Positioned(
                    top: 8, right: 8,
                    child: GestureDetector(
                      onTap: () => context.read<FeastListViewModel>().toggleFavorite(feast),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)]),
                        child: Icon(
                          feast.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: feast.isFavorite ? heartRed : Colors.grey,
                          size: 18),
                      ),
                    ),
                  ),
                  // Edit button (nếu có callback)
                  if (onEdit != null)
                    Positioned(
                      top: 8, left: 8,
                      child: GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)]),
                          child: const Icon(Icons.edit_outlined, color: Colors.grey, size: 16)),
                      ),
                    ),
                ],
              ),
            ),

            // ── Info ──
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(feast.name,
                          style: const TextStyle(fontWeight: FontWeight.w800,
                              fontSize: 14, letterSpacing: -0.2),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text(feast.description,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                            fontSize: 11),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    Row(
                      children: [
                        _badge(context, Icons.restaurant_menu_rounded,
                            '${feast.recipes.length} món', primaryColor),
                        const SizedBox(width: 6),
                        _badge(context, Icons.access_time_rounded,
                            feast.totalTimeInMinutes > 0
                                ? '${feast.totalTimeInMinutes}p'
                                : '--',
                            blueColor),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Color(0xFFE67E22)),
              title: const Text('Chỉnh sửa mâm cỗ'),
              onTap: () { Navigator.pop(context); onEdit?.call(); },
            ),
            if (onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Xóa mâm cỗ', style: TextStyle(color: Colors.red)),
                onTap: () { Navigator.pop(context); onDelete?.call(); },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _badge(BuildContext context, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
