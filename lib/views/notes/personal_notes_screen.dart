import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../domain/entities/personal_note.dart';
import '../../viewmodels/notes/personal_note_viewmodel.dart';

class PersonalNotesScreen extends StatefulWidget {
  final Feast feast;

  const PersonalNotesScreen({super.key, required this.feast});

  @override
  State<PersonalNotesScreen> createState() => _PersonalNotesScreenState();
}

class _PersonalNotesScreenState extends State<PersonalNotesScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _isHeirloom = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PersonalNoteViewModel>().init();
    });
  }

  void _addNote() {
    if (_noteController.text.trim().isEmpty) return;

    final note = PersonalNote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      feastId: widget.feast.id,
      content: _noteController.text.trim(),
      isHeirloom: _isHeirloom,
      createdAt: DateTime.now(),
    );

    // Đã sửa từ addNote sang add để khớp với ViewModel
    context.read<PersonalNoteViewModel>().add(note);

    _noteController.clear();
    setState(() => _isHeirloom = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Đã lưu ghi chú mâm cỗ! ✍️'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(0xFF3498DB),
      ),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PersonalNoteViewModel>();
    final notes = viewModel.notes;

    return Scaffold(
      appBar: AppBar(
        title: Text('Ghi chú - ${widget.feast.name}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: viewModel.loading 
                ? const Center(child: CircularProgressIndicator())
                : notes.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return _buildNoteCard(context, note, viewModel);
                        },
                      ),
          ),
          // === Input area (journal style) ===
          Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Viết bí kíp làm mâm cỗ này...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Heirloom toggle
                    GestureDetector(
                      onTap: () =>
                          setState(() => _isHeirloom = !_isHeirloom),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _isHeirloom
                              ? const Color(0xFF2ECC71).withValues(alpha: 0.15)
                              : Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: _isHeirloom
                              ? Border.all(
                                  color: const Color(0xFF2ECC71)
                                      .withValues(alpha: 0.5),
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _isHeirloom ? '⭐' : '☆',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Gia truyền',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: _isHeirloom
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _isHeirloom
                                    ? const Color(0xFF2ECC71)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: _addNote,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Lưu'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context, PersonalNote note, PersonalNoteViewModel viewModel) {
    final secondaryAccent = const Color(0xFF2ECC71);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: note.isHeirloom
            ? Border.all(color: secondaryAccent, width: 1.5)
            : Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (note.isHeirloom) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: secondaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '⭐ Gia truyền',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: secondaryAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              const Spacer(),
              Text(
                '${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.4),
                    ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  // Đã sửa từ deleteNote sang delete để khớp với ViewModel
                  viewModel.delete(note.id);
                },
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            note.content,
            style: const TextStyle(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📝', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text(
              'Sổ tay gia truyền',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Ghi lại bí kíp làm mâm cỗ của gia đình bạn cho thế hệ sau!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
