import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/shopping_item.dart';
import '../../viewmodels/feasts/feast_list_viewmodel.dart';
import '../../viewmodels/recipes/recipe_viewmodel.dart';
import '../../viewmodels/shopping/shopping_viewmodel.dart';
import '../widgets/ingredient_item.dart';

String _enumName(dynamic e) => e.toString().split('.').last;


class RecipeDetailScreen extends StatefulWidget {
  final Feast feast;
  const RecipeDetailScreen({super.key, required this.feast});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const _primary = Color(0xFFE67E22);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Load danh sách recipe để màn hình "thêm món" biết cái nào chưa có
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeViewModel>().init();
    });
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  String _toKey(String name) => name.toLowerCase().replaceAll(' ', '_');

  // ── Thêm tất cả nguyên liệu vào giỏ hàng ──
  Future<void> _addToShoppingList(Feast feast) async {
    final shoppingVM = context.read<ShoppingViewModel>();
    final existingNames = shoppingVM.items.map((i) => _toKey(i.name)).toSet();
    int addedCount = 0;

    for (final recipe in feast.recipes) {
      for (final ing in recipe.ingredients) {
        final key = _toKey(ing.name);
        if (!existingNames.contains(key)) {
          await shoppingVM.add(ShoppingItem(
            id: 'ing-$key',
            name: ing.name,
            quantity: ing.quantity,
            unit: ing.unit,
            feastName: feast.name,
          ));
          existingNames.add(key);
          addedCount++;
        }
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(addedCount > 0
            ? 'Đã thêm $addedCount nguyên liệu vào danh sách mua 🛒'
            : 'Tất cả nguyên liệu đã có trong danh sách'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: addedCount > 0 ? const Color(0xFF3498DB) : const Color(0xFF7F8C8D),
      ));
    }
  }

  // ── Xóa món khỏi mâm cỗ (unlink, không xóa recipe) ──
  Future<void> _removeRecipeFromFeast(Feast feast, Recipe recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Xóa món khỏi mâm cỗ?'),
        content: Text('Bỏ "${recipe.name}" khỏi "${feast.name}"?\n\nMón ăn vẫn được giữ lại trong thư viện.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa khỏi mâm cỗ', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final updatedRecipes = feast.recipes.where((r) => r.id != recipe.id).toList();
    final updated = feast.copyWith(recipes: updatedRecipes);
    await context.read<FeastListViewModel>().updateFeast(feast.id, updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Đã xóa "${recipe.name}" khỏi mâm cỗ'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.red[400],
      ));
    }
  }

  // ── Bottom sheet thêm món vào mâm cỗ ──
  Future<void> _showAddRecipeSheet(Feast feast) async {
    final recipeVM = context.read<RecipeViewModel>();
    await recipeVM.init();

    if (!mounted) return;

    // Những món chưa có trong mâm cỗ
    final existingIds = feast.recipes.map((r) => r.id).toSet();
    final available = recipeVM.recipes.where((r) => !existingIds.contains(r.id)).toList();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _AddRecipeSheet(
        feast: feast,
        availableRecipes: available,
        onAdd: (recipe) async {
          final updatedRecipes = [...feast.recipes, recipe];
          final updated = feast.copyWith(recipes: updatedRecipes);
          await context.read<FeastListViewModel>().updateFeast(feast.id, updated);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Đã thêm "${recipe.name}" vào mâm cỗ 🎉'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: _primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ));
          }
        },
        onCreateNew: () async {
          Navigator.pop(ctx);
          final result = await Navigator.pushNamed(context, '/create_recipe');
          if (result is Recipe && mounted) {
            final updatedRecipes = [...feast.recipes, result];
            final updated = feast.copyWith(recipes: updatedRecipes);
            await context.read<FeastListViewModel>().updateFeast(feast.id, updated);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Đã thêm "${result.name}" vào mâm cỗ 🎉'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: _primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ));
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feastVM = context.watch<FeastListViewModel>();
    final feast = feastVM.feasts.firstWhere(
      (f) => f.id == widget.feast.id,
      orElse: () => widget.feast,
    );

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 200, pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(feast.name,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              background: Container(
                color: _primary,
                child: Center(
                  child: Text(feast.imageEmoji, style: const TextStyle(fontSize: 80)))),
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/create_feast', arguments: feast),
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                tooltip: 'Chỉnh sửa mâm cỗ'),
              IconButton(
                onPressed: () => context.read<FeastListViewModel>().toggleFavorite(feast),
                icon: Icon(
                  feast.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: feast.isFavorite ? const Color(0xFFE74C3C) : Colors.white)),
            ],
          ),
        ],
        body: Column(
          children: [
            // ── Info chips + CTA ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(feast.description,
                    style: TextStyle(color: Colors.grey[600], height: 1.5)),
                  const SizedBox(height: 10),
                  Row(children: [
                    _chip(Icons.restaurant_menu_rounded, '${feast.recipes.length} món', _primary),
                    const SizedBox(width: 8),
                    _chip(Icons.access_time_rounded,
                      feast.totalTimeInMinutes > 0 ? '${feast.totalTimeInMinutes} phút' : 'Không rõ',
                      const Color(0xFF3498DB)),
                    const SizedBox(width: 8),
                    _chip(Icons.shopping_basket_outlined,
                      '${feast.totalIngredients} NL', const Color(0xFF2ECC71)),
                  ]),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(
                          context, '/cooking_mode', arguments: feast),
                      icon: const Icon(Icons.restaurant),
                      label: const Text('Bắt đầu làm cỗ'))),
                ],
              ),
            ),

            // ── Tabs ──
            TabBar(
              controller: _tabController,
              labelColor: _primary, indicatorColor: _primary,
              tabs: const [
                Tab(text: 'Món ăn'),
                Tab(text: 'Nguyên liệu'),
                Tab(text: 'Ghi chú'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildRecipesTab(feast),
                  _buildIngredientsTab(feast),
                  _buildNotesTab(feast),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────── TAB: Món ăn ────────────────
  Widget _buildRecipesTab(Feast feast) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Danh sách món hiện có
        ...feast.recipes.map((recipe) => _recipeListTile(feast, recipe)),

        const SizedBox(height: 12),

        // Nút thêm món
        OutlinedButton.icon(
          onPressed: () => _showAddRecipeSheet(feast),
          icon: const Icon(Icons.add_circle_outline, color: _primary),
          label: const Text('Thêm món vào mâm cỗ',
              style: TextStyle(color: _primary)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: const BorderSide(color: _primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }

  Widget _recipeListTile(Feast feast, Recipe recipe) {
    const cats = {
      'monMan':'Món mặn','monCanh':'Canh',
      'monXao':'Xào','monTrangMieng':'Tráng miệng',
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: _primary.withValues(alpha: 0.15),
          child: const Icon(Icons.restaurant_rounded, size: 18, color: _primary)),
        title: Text(recipe.name,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(
          '${cats[_enumName(recipe.category)] ?? _enumName(recipe.category)}  ·  '
          '${recipe.ingredients.length} NL  ·  ${recipe.steps.length} bước',
          style: const TextStyle(fontSize: 12)),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, size: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onSelected: (val) async {
            if (val == 'edit') {
              final result = await Navigator.pushNamed(
                  context, '/create_recipe', arguments: recipe);
              if (result is Recipe && mounted) {
                // Update recipe trong feast
                final updatedRecipes = feast.recipes
                    .map((r) => r.id == result.id ? result : r).toList();
                await context.read<FeastListViewModel>()
                    .updateFeast(feast.id, feast.copyWith(recipes: updatedRecipes));
              }
            } else if (val == 'remove') {
              await _removeRecipeFromFeast(feast, recipe);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(children: [
                Icon(Icons.edit_outlined, size: 18, color: Color(0xFFE67E22)),
                SizedBox(width: 10),
                Text('Chỉnh sửa món'),
              ])),
            const PopupMenuItem(
              value: 'remove',
              child: Row(children: [
                Icon(Icons.remove_circle_outline, size: 18, color: Colors.red),
                SizedBox(width: 10),
                Text('Xóa khỏi mâm cỗ', style: TextStyle(color: Colors.red)),
              ])),
          ],
        ),
      ),
    );
  }

  // ──────────────── TAB: Nguyên liệu ────────────────
  Widget _buildIngredientsTab(Feast feast) {
    final allIngredients = feast.recipes.expand((r) => r.ingredients).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        OutlinedButton.icon(
          onPressed: () async => await _addToShoppingList(feast),
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Thêm tất cả vào danh sách mua'),
        ),
        const SizedBox(height: 16),
        if (allIngredients.isEmpty)
          Center(child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text('Chưa có nguyên liệu nào',
                style: TextStyle(color: Colors.grey[500]))))
        else
          ...allIngredients.map((i) => IngredientItem(ingredient: i)),
      ],
    );
  }

  // ──────────────── TAB: Ghi chú ────────────────
  Widget _buildNotesTab(Feast feast) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📝', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          const Text('Ghi lại bí kíp gia truyền của bạn'),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, '/personal_notes', arguments: feast),
            icon: const Icon(Icons.edit),
            label: const Text('Xem & Thêm ghi chú')),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(10)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    ]),
  );
}

// ══════════════════════════════════════════════════════
// Bottom Sheet: Thêm món vào mâm cỗ
// ══════════════════════════════════════════════════════
class _AddRecipeSheet extends StatefulWidget {
  final Feast feast;
  final List<Recipe> availableRecipes;
  final Future<void> Function(Recipe) onAdd;
  final VoidCallback onCreateNew;

  const _AddRecipeSheet({
    required this.feast,
    required this.availableRecipes,
    required this.onAdd,
    required this.onCreateNew,
  });

  @override
  State<_AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<_AddRecipeSheet> {
  static const _primary = Color(0xFFE67E22);
  String _search = '';
  final Set<String> _adding = {};

  @override
  Widget build(BuildContext context) {
    final filtered = _search.isEmpty
        ? widget.availableRecipes
        : widget.availableRecipes.where((r) =>
            r.name.toLowerCase().contains(_search.toLowerCase())).toList();

    const cats = {
      'monMan':'Món mặn','monCanh':'Canh',
      'monXao':'Xào','monTrangMieng':'Tráng miệng',
    };

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scroll) => Column(
        children: [
          // Handle + header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(children: [
              Container(width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Thêm món vào mâm cỗ',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                  TextButton.icon(
                    onPressed: widget.onCreateNew,
                    icon: const Icon(Icons.add, size: 18, color: _primary),
                    label: const Text('Tạo món mới',
                        style: TextStyle(color: _primary))),
                ],
              ),
              const SizedBox(height: 12),
              // Search
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(
                  hintText: 'Tìm món ăn...',
                  prefixIcon: Icon(Icons.search_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 8),
            ]),
          ),

          // List
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🍽️', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 12),
                      Text(
                        widget.availableRecipes.isEmpty
                            ? 'Tất cả món đã có trong mâm cỗ này\nNhấn "Tạo món mới" để thêm!'
                            : 'Không tìm thấy kết quả',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[500])),
                    ]))
                : ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final recipe = filtered[i];
                      final isAdding = _adding.contains(recipe.id);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Theme.of(context).dividerColor)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _primary.withValues(alpha: 0.15),
                            child: const Icon(Icons.restaurant_rounded,
                                size: 18, color: _primary)),
                          title: Text(recipe.name,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${cats[_enumName(recipe.category)] ?? _enumName(recipe.category)}  ·  '
                            '${recipe.ingredients.length} nguyên liệu',
                            style: const TextStyle(fontSize: 12)),
                          trailing: isAdding
                              ? const SizedBox(width: 24, height: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: _primary))
                              : FilledButton(
                                  onPressed: () async {
                                    setState(() => _adding.add(recipe.id));
                                    await widget.onAdd(recipe);
                                    if (mounted) {
                                      setState(() => _adding.remove(recipe.id));
                                      Navigator.pop(context);
                                    }
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _primary,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Thêm',
                                      style: TextStyle(fontSize: 13))),
                        ),
                      );
                    }),
          ),
        ],
      ),
    );
  }
}
