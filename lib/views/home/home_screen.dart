import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../viewmodels/feasts/feast_list_viewmodel.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeastListViewModel>().init();
    });
  }

  Future<void> _openCreateFeast([Feast? existing]) async {
    await Navigator.pushNamed(
      context,
      '/create_feast',
      arguments: existing,
    );
  }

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
    final displayed = _searchQuery.isEmpty
        ? viewModel.feasts
        : viewModel.feasts.where((f) =>
            f.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            f.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Xin chào! 👋',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                              const SizedBox(height: 4),
                              Text('Hôm nay làm cỗ gì?',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFE67E22),
                          child: Text('🍲', style: TextStyle(fontSize: 24)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: const InputDecoration(
                        hintText: 'Tìm kiếm mâm cỗ...',
                        prefixIcon: Icon(Icons.search_rounded),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Banner ──
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 20),
                child: BannerCarousel())),

            // ── Section header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _searchQuery.isEmpty
                          ? 'Danh sách Mâm cỗ'
                          : 'Kết quả (${displayed.length})',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                    if (viewModel.loading)
                      const SizedBox(width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ],
                ),
              ),
            ),

            // ── Grid ──
            if (viewModel.error != null)
              SliverToBoxAdapter(
                child: Center(child: Text('Lỗi: ${viewModel.error}')))
            else if (displayed.isEmpty && !viewModel.loading)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      const Text('🍽️', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty
                            ? 'Chưa có mâm cỗ nào\nNhấn + để tạo mới!'
                            : 'Không tìm thấy kết quả',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                ))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 0.72,
                    crossAxisSpacing: 14, mainAxisSpacing: 14),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => FeastCard(
                      feast: displayed[i],
                      onEdit: () => _openCreateFeast(displayed[i]),
                      onDelete: () => _confirmDelete(ctx, displayed[i]),
                    ),
                    childCount: displayed.length),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateFeast(),
        backgroundColor: const Color(0xFFE67E22),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tạo mâm cỗ',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
