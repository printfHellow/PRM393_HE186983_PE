import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/shopping/shopping_viewmodel.dart';
import '../widgets/shopping_item_widget.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  static const _primary = Color(0xFFE67E22);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShoppingViewModel>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShoppingViewModel>();
    final unchecked = vm.items.where((i) => !i.isChecked).toList();
    final checked = vm.items.where((i) => i.isChecked).toList();
    final total = vm.items.length;
    final doneRatio = total == 0 ? 0.0 : checked.length / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách mua đồ',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (vm.items.isNotEmpty)
            IconButton(
              onPressed: () => _confirmClearAll(context, vm),
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Xóa tất cả',
            ),
        ],
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.items.isEmpty
              ? _buildEmptyState()
              : CustomScrollView(
                  slivers: [
                    // ── Progress header ──
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  checked.isEmpty
                                      ? 'Chưa mua gì cả 🛒'
                                      : checked.length == total
                                          ? 'Mua xong rồi! 🎉'
                                          : 'Đã mua ${checked.length}/$total',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15),
                                ),
                                Text(
                                  '${(doneRatio * 100).toInt()}%',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: _primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: doneRatio,
                                minHeight: 8,
                                backgroundColor: _primary.withValues(alpha: 0.12),
                                valueColor: const AlwaysStoppedAnimation(_primary),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),

                    // ── Cần mua ──
                    if (unchecked.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                          child: _sectionHeader(
                              'CẦN MUA', unchecked.length, _primary),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => ShoppingItemWidget(
                              key: Key(unchecked[i].id),
                              item: unchecked[i],
                              onChanged: (v) =>
                                  vm.toggle(unchecked[i].id, v ?? false),
                              onDismissed: () => vm.delete(unchecked[i].id),
                            ),
                            childCount: unchecked.length,
                          ),
                        ),
                      ),
                    ],

                    // ── Đã mua ──
                    if (checked.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                          child: _sectionHeader(
                              'ĐÃ MUA', checked.length, const Color(0xFF27AE60)),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => ShoppingItemWidget(
                              key: Key(checked[i].id),
                              item: checked[i],
                              onChanged: (v) =>
                                  vm.toggle(checked[i].id, v ?? false),
                              onDismissed: () => vm.delete(checked[i].id),
                            ),
                            childCount: checked.length,
                          ),
                        ),
                      ),
                    ],

                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
    );
  }

  Widget _sectionHeader(String label, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 4, height: 16,
          decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.8)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('$count',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color)),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🛒', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Giỏ hàng trống rỗng',
              style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Thêm nguyên liệu từ mâm cỗ nhé!',
              style: TextStyle(color: Colors.grey[400], fontSize: 13)),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context, ShoppingViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Xóa danh sách'),
        content: const Text('Bạn có chắc muốn xóa tất cả nguyên liệu?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy')),
          TextButton(
            onPressed: () { vm.clearAll(); Navigator.pop(ctx); },
            child: const Text('Xóa', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
