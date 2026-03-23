import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../domain/entities/recipe.dart';
import '../../viewmodels/feasts/feast_list_viewmodel.dart';
import '../../viewmodels/recipes/recipe_viewmodel.dart';

String _enumName(dynamic e) => e.toString().split('.').last;


class CreateFeastScreen extends StatefulWidget {
  final Feast? feast;
  const CreateFeastScreen({super.key, this.feast});

  @override
  State<CreateFeastScreen> createState() => _CreateFeastScreenState();
}

class _CreateFeastScreenState extends State<CreateFeastScreen> {
  static const _primary = Color(0xFFE67E22);
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  String _emoji = '🍽️';
  List<Recipe> _pickedRecipes = [];
  bool get _isEdit => widget.feast != null;

  final _emojis = ['🍽️','🧧','🕯️','🌸','🎋','🏮','🍁','🥢',
                   '🍜','🍲','🥗','🍱','🎂','🫕','🥘','🍛'];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.feast?.name ?? '');
    _descCtrl = TextEditingController(text: widget.feast?.description ?? '');
    _emoji = widget.feast?.imageEmoji ?? '🍽️';
    _pickedRecipes = List.from(widget.feast?.recipes ?? []);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeViewModel>().init();
    });
  }

  @override
  void dispose() { _nameCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<FeastListViewModel>();
    final id = widget.feast?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final feast = Feast(
      id: id,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? 'Mâm cỗ của ${_nameCtrl.text.trim()}'
          : _descCtrl.text.trim(),
      imageEmoji: _emoji,
      recipes: _pickedRecipes,
      isFavorite: widget.feast?.isFavorite ?? false,
    );
    final result = _isEdit ? await vm.updateFeast(id, feast) : await vm.create(feast);
    if (!mounted) return;
    if (result != null) {
      Navigator.pop(context, result);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Đã cập nhật mâm cỗ ✅' : 'Đã tạo mâm cỗ mới 🎉'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  void _toggle(Recipe r) => setState(() {
    final i = _pickedRecipes.indexWhere((x) => x.id == r.id);
    i >= 0 ? _pickedRecipes.removeAt(i) : _pickedRecipes.add(r);
  });

  @override
  Widget build(BuildContext context) {
    final recipeVM = context.watch<RecipeViewModel>();
    final saving = context.watch<FeastListViewModel>().saving;

    // Hợp nhất: món từ VM + món vừa tạo mới chưa có trong VM
    final allRecipes = [
      ...recipeVM.recipes,
      ..._pickedRecipes.where((r) => !recipeVM.recipes.any((v) => v.id == r.id)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Chỉnh sửa Mâm cỗ' : 'Tạo Mâm cỗ mới',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          saving
              ? const Padding(padding: EdgeInsets.all(16),
                  child: SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2)))
              : TextButton(
                  onPressed: _save,
                  child: const Text('Lưu', style: TextStyle(
                    color: _primary, fontWeight: FontWeight.w700, fontSize: 16))),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Emoji picker ──
            _label('Hình đại diện'),
            const SizedBox(height: 10),
            SizedBox(
              height: 60,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _emojis.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final e = _emojis[i];
                  final on = e == _emoji;
                  return GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: on ? _primary.withValues(alpha: 0.12) : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: on ? _primary : Colors.transparent, width: 2),
                      ),
                      child: Center(child: Text(e, style: const TextStyle(fontSize: 28))),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // ── Tên ──
            _label('Tên mâm cỗ *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              decoration: _deco('VD: Mâm cỗ Tết Nguyên Đán'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên' : null,
            ),
            const SizedBox(height: 20),

            // ── Mô tả ──
            _label('Mô tả'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: _deco('Mô tả ngắn về mâm cỗ này...'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 28),

            // ── Chọn món ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label('Món ăn trong mâm cỗ'),
                TextButton.icon(
                  onPressed: () async {
                    final r = await Navigator.pushNamed(context, '/create_recipe');
                    if (r is Recipe) setState(() => _pickedRecipes.add(r));
                  },
                  icon: const Icon(Icons.add, size: 18, color: _primary),
                  label: const Text('Tạo món mới',
                      style: TextStyle(color: _primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (recipeVM.loading)
              const Center(child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator()))
            else if (allRecipes.isEmpty)
              _emptyHint()
            else
              ...allRecipes.map((r) {
                final on = _pickedRecipes.any((x) => x.id == r.id);
                return _recipeTile(r, on);
              }),

            const SizedBox(height: 120),
          ],
        ),
      ),
      floatingActionButton: _pickedRecipes.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: saving ? null : _save,
              backgroundColor: _primary,
              icon: saving
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.check_rounded, color: Colors.white),
              label: Text(
                _isEdit ? 'Cập nhật' : 'Tạo (${_pickedRecipes.length} món)',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ))
          : null,
    );
  }

  Widget _label(String t) => Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15));

  Widget _emptyHint() => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16)),
    child: Column(children: [
      const Text('🍽️', style: TextStyle(fontSize: 40)),
      const SizedBox(height: 12),
      const Text('Chưa có món ăn nào', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text('Nhấn "Tạo món mới" để thêm', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
    ]));

  Widget _recipeTile(Recipe recipe, bool on) {
    const cats = {'monMan':'Món mặn','monCanh':'Canh','monXao':'Xào','monTrangMieng':'Tráng miệng'};
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: on ? _primary : Theme.of(context).dividerColor, width: on ? 2 : 1),
        color: on ? _primary.withValues(alpha: 0.05) : null),
      child: ListTile(
        onTap: () => _toggle(recipe),
        leading: CircleAvatar(
          backgroundColor: on ? _primary : Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(Icons.restaurant_rounded, size: 18, color: on ? Colors.white : Colors.grey)),
        title: Text(recipe.name, style: TextStyle(fontWeight: on ? FontWeight.w700 : FontWeight.normal)),
        subtitle: Text(cats[_enumName(recipe.category)] ?? _enumName(recipe.category),
            style: const TextStyle(fontSize: 12)),
        trailing: on
            ? const Icon(Icons.check_circle_rounded, color: _primary)
            : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      ),
    );
  }

  InputDecoration _deco(String hint) => InputDecoration(
    hintText: hint, filled: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _primary, width: 2)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.red)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.red, width: 2)),
  );
}
