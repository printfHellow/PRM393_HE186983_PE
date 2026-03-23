import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../viewmodels/feasts/feast_list_viewmodel.dart';
import '../widgets/recipe_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _confirmDelete(BuildContext context, Feast feast) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Xóa mâm cỗ?'),
        content: Text('Bạn có chắc muốn xóa "${feast.name}"?\nHành động này không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<FeastListViewModel>().delete(feast.id);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FeastListViewModel>();
    final favoriteFeasts = viewModel.feasts.where((f) => f.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mâm cỗ đã lưu',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: favoriteFeasts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('❤️', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text('Chưa có mâm cỗ nào được lưu',
                      style: TextStyle(color: Colors.grey[500], fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text('Hãy thả tim cho những mâm cỗ bạn thích nhé!'),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: favoriteFeasts.length,
              itemBuilder: (context, index) {
                final feast = favoriteFeasts[index];
                return FeastCard(
                  feast: feast,
                  // FIX: Thêm onEdit và onDelete để context menu hoạt động đầy đủ
                  onEdit: () => Navigator.pushNamed(
                    context, '/create_feast', arguments: feast),
                  onDelete: () => _confirmDelete(context, feast),
                );
              },
            ),
    );
  }
}
