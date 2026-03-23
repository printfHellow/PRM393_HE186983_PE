import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/entities/cooking_step.dart';
import '../../viewmodels/recipes/recipe_viewmodel.dart';

class CreateRecipeScreen extends StatefulWidget {
  final Recipe? recipe;
  const CreateRecipeScreen({super.key, this.recipe});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xFFE67E22);
  final _formKey = GlobalKey<FormState>();
  late TabController _tabs;
  bool get _isEdit => widget.recipe != null;

  // Tab 1: Thông tin
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  RecipeCategory _category = RecipeCategory.monMan;

  // Tab 2: Nguyên liệu
  final List<_IngRow> _ingredients = [];

  // Tab 3: Bước nấu
  final List<_StepRow> _steps = [];

  static const _catLabels = {
    RecipeCategory.monMan:        '🍖 Món mặn',
    RecipeCategory.monCanh:       '🥣 Canh',
    RecipeCategory.monXao:        '🥬 Xào',
    RecipeCategory.monTrangMieng: '🍮 Tráng miệng',
  };

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _nameCtrl = TextEditingController(text: widget.recipe?.name ?? '');
    _descCtrl = TextEditingController(text: widget.recipe?.description ?? '');
    _category = widget.recipe?.category ?? RecipeCategory.monMan;
    for (var ing in widget.recipe?.ingredients ?? []) {
      _ingredients.add(_IngRow.fromEntity(ing));
    }
    for (var step in widget.recipe?.steps ?? []) {
      _steps.add(_StepRow.fromEntity(step));
    }
  }

  @override
  void dispose() {
    _tabs.dispose(); _nameCtrl.dispose(); _descCtrl.dispose();
    for (var r in _ingredients) r.dispose();
    for (var r in _steps) r.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // Validate tab 1
    if (!_formKey.currentState!.validate()) {
      _tabs.animateTo(0); return;
    }
    // Validate nguyên liệu
    for (var ing in _ingredients) {
      if (ing.nameCtrl.text.trim().isEmpty) {
        _tabs.animateTo(1);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Vui lòng nhập tên cho tất cả nguyên liệu'),
          backgroundColor: Colors.red));
        return;
      }
    }
    // Validate bước nấu
    for (var step in _steps) {
      if (step.descCtrl.text.trim().isEmpty) {
        _tabs.animateTo(2);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Vui lòng nhập mô tả cho tất cả bước nấu'),
          backgroundColor: Colors.red));
        return;
      }
    }

    final vm = context.read<RecipeViewModel>();
    final id = widget.recipe?.id ?? DateTime.now().millisecondsSinceEpoch.toString();

    final recipe = Recipe(
      id: id,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? _catLabels[_category]!.substring(3)
          : _descCtrl.text.trim(),
      category: _category,
      ingredients: _ingredients.map((r) => Ingredient(
        name: r.nameCtrl.text.trim(),
        quantity: double.tryParse(r.qtyCtrl.text) ?? 1,
        unit: r.unitCtrl.text.trim().isEmpty ? 'g' : r.unitCtrl.text.trim(),
      )).toList(),
      steps: _steps.asMap().entries.map((e) => CookingStep(
        description: e.value.descCtrl.text.trim(),
        timerMinutes: int.tryParse(e.value.timerCtrl.text),
      )).toList(),
    );

    if (_isEdit) {
      await vm.update(id, recipe);
    } else {
      await vm.add(recipe);
    }

    if (!mounted) return;
    Navigator.pop(context, recipe);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_isEdit ? 'Đã cập nhật món ăn ✅' : 'Đã tạo món ăn mới 🎉'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Chỉnh sửa món ăn' : 'Tạo món ăn mới',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Lưu', style: TextStyle(
              color: _primary, fontWeight: FontWeight.w700, fontSize: 16))),
        ],
        bottom: TabBar(
          controller: _tabs,
          labelColor: _primary,
          indicatorColor: _primary,
          tabs: const [
            Tab(text: 'Thông tin'),
            Tab(text: 'Nguyên liệu'),
            Tab(text: 'Cách làm'),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: TabBarView(
          controller: _tabs,
          children: [
            _buildInfoTab(),
            _buildIngredientsTab(),
            _buildStepsTab(),
          ],
        ),
      ),
    );
  }

  // ──────────────────── TAB 1: Thông tin ────────────────────
  Widget _buildInfoTab() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      _label('Tên món ăn *'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _nameCtrl,
        decoration: _deco('VD: Thịt kho tàu, Canh chua...'),
        textCapitalization: TextCapitalization.sentences,
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên món' : null,
      ),
      const SizedBox(height: 20),
      _label('Danh mục *'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 10, runSpacing: 10,
        children: RecipeCategory.values.map((cat) {
          final on = _category == cat;
          return GestureDetector(
            onTap: () => setState(() => _category = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: on ? _primary : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: on ? _primary : Colors.transparent, width: 2),
              ),
              child: Text(_catLabels[cat]!,
                style: TextStyle(
                  color: on ? Colors.white : null,
                  fontWeight: on ? FontWeight.w700 : FontWeight.normal,
                  fontSize: 14,
                )),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 20),
      _label('Mô tả ngắn'),
      const SizedBox(height: 8),
      TextFormField(
        controller: _descCtrl,
        maxLines: 3,
        decoration: _deco('Mô tả sơ lược về món ăn...'),
        textCapitalization: TextCapitalization.sentences,
      ),
    ],
  );

  // ──────────────────── TAB 2: Nguyên liệu ────────────────────
  Widget _buildIngredientsTab() => Column(
    children: [
      Expanded(
        child: _ingredients.isEmpty
            ? _emptyTabHint('🧅', 'Chưa có nguyên liệu', 'Nhấn + để thêm nguyên liệu')
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                itemCount: _ingredients.length,
                onReorder: (o, n) => setState(() {
                  if (n > o) n--;
                  final item = _ingredients.removeAt(o);
                  _ingredients.insert(n, item);
                }),
                itemBuilder: (_, i) => _ingRow(_ingredients[i], i,
                    key: ValueKey(_ingredients[i].id)),
              ),
      ),
      _addButton('Thêm nguyên liệu', () => setState(() => _ingredients.add(_IngRow()))),
    ],
  );

  Widget _ingRow(_IngRow row, int i, {required Key key}) => Dismissible(
    key: key,
    direction: DismissDirection.endToStart,
    onDismissed: (_) => setState(() => _ingredients.removeAt(i)),
    background: Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 16),
      color: Colors.red.withValues(alpha: 0.1),
      child: const Icon(Icons.delete_outline, color: Colors.red)),
    child: Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Text('${i + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[500])),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: row.nameCtrl,
                    decoration: _deco('Tên nguyên liệu').copyWith(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.drag_handle, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const SizedBox(width: 26),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: row.qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: _deco('Số lượng').copyWith(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: row.unitCtrl,
                    decoration: _deco('Đơn vị (g, ml, quả...)').copyWith(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  // ──────────────────── TAB 3: Bước nấu ────────────────────
  Widget _buildStepsTab() => Column(
    children: [
      Expanded(
        child: _steps.isEmpty
            ? _emptyTabHint('👨‍🍳', 'Chưa có bước nấu', 'Nhấn + để thêm bước')
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                itemCount: _steps.length,
                onReorder: (o, n) => setState(() {
                  if (n > o) n--;
                  final item = _steps.removeAt(o);
                  _steps.insert(n, item);
                }),
                itemBuilder: (_, i) => _stepRow(_steps[i], i,
                    key: ValueKey(_steps[i].id)),
              ),
      ),
      _addButton('Thêm bước nấu', () => setState(() => _steps.add(_StepRow()))),
    ],
  );

  Widget _stepRow(_StepRow row, int i, {required Key key}) => Dismissible(
    key: key,
    direction: DismissDirection.endToStart,
    onDismissed: (_) => setState(() => _steps.removeAt(i)),
    background: Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 16),
      color: Colors.red.withValues(alpha: 0.1),
      child: const Icon(Icons.delete_outline, color: Colors.red)),
    child: Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: _primary,
                  child: Text('${i + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 12,
                        fontWeight: FontWeight.w700))),
                const SizedBox(width: 10),
                const Text('Mô tả bước',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const Spacer(),
                const Icon(Icons.drag_handle, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: row.descCtrl,
              maxLines: 3,
              decoration: _deco('VD: Ướp thịt với nước mắm, đường, hành tím trong 30 phút...').copyWith(
                contentPadding: const EdgeInsets.all(12)),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 18, color: _primary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: row.timerCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _deco('Thời gian (phút) — để trống nếu không cần').copyWith(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      prefixText: '⏱ ',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _addButton(String label, VoidCallback onTap) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    child: OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.add_circle_outline, color: _primary),
      label: Text(label, style: const TextStyle(color: _primary)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: _primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );

  Widget _emptyTabHint(String emoji, String title, String sub) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(emoji, style: const TextStyle(fontSize: 48)),
      const SizedBox(height: 16),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
      const SizedBox(height: 4),
      Text(sub, style: TextStyle(color: Colors.grey[500])),
    ]),
  );

  Widget _label(String t) =>
      Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15));

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint, filled: true,
    hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Theme.of(context).dividerColor)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primary, width: 2)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 2)),
  );
}

// ── Row state helpers ──────────────────────────────────────
class _IngRow {
  final String id; // unique key — không đổi khi reorder/dismiss
  final TextEditingController nameCtrl;
  final TextEditingController qtyCtrl;
  final TextEditingController unitCtrl;

  _IngRow()
      : id = DateTime.now().microsecondsSinceEpoch.toString() +
             (Object()).hashCode.toString(),
        nameCtrl = TextEditingController(),
        qtyCtrl = TextEditingController(),
        unitCtrl = TextEditingController();

  _IngRow.fromEntity(Ingredient ing)
      : id = DateTime.now().microsecondsSinceEpoch.toString() +
             ing.name.hashCode.toString(),
        nameCtrl = TextEditingController(text: ing.name),
        qtyCtrl = TextEditingController(
            text: ing.quantity % 1 == 0
                ? ing.quantity.toInt().toString()
                : ing.quantity.toString()),
        unitCtrl = TextEditingController(text: ing.unit);

  void dispose() { nameCtrl.dispose(); qtyCtrl.dispose(); unitCtrl.dispose(); }
}

class _StepRow {
  final String id; // unique key — không đổi khi reorder/dismiss
  final TextEditingController descCtrl;
  final TextEditingController timerCtrl;

  _StepRow()
      : id = DateTime.now().microsecondsSinceEpoch.toString() +
             (Object()).hashCode.toString(),
        descCtrl = TextEditingController(),
        timerCtrl = TextEditingController();

  _StepRow.fromEntity(CookingStep step)
      : id = DateTime.now().microsecondsSinceEpoch.toString() +
             step.description.hashCode.toString(),
        descCtrl = TextEditingController(text: step.description),
        timerCtrl = TextEditingController(
            text: step.timerMinutes?.toString() ?? '');

  void dispose() { descCtrl.dispose(); timerCtrl.dispose(); }
}
