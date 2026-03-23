import 'package:flutter/foundation.dart';
import '../../domain/entities/personal_note.dart';
import '../../data/interfaces/repositories/ipersonal_note_repository.dart';
import '../profile/profile_viewmodel.dart';

class PersonalNoteViewModel extends ChangeNotifier {
  final IPersonalNoteRepository repo;
  final String feastId;
  // FIX: Tham chiếu ProfileViewModel để update stat ghi chú realtime
  ProfileViewModel? profileVM;

  PersonalNoteViewModel({
    required this.repo,
    required this.feastId,
    this.profileVM,
  });

  bool loading = false;
  String? error;
  List<PersonalNote> notes = [];
  PersonalNote? selected;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await repo.seedDemoIfEmpty();
      notes = await repo.getByFeastId(feastId);
      if (notes.isNotEmpty && selected == null) {
        selected = notes.first;
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void select(PersonalNote note) {
    selected = note;
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      notes = await repo.getByFeastId(feastId);
      if (selected != null) {
        selected = notes.cast<PersonalNote?>().firstWhere(
          (x) => x?.id == selected!.id,
          orElse: () => notes.isNotEmpty ? notes.first : selected,
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> add(PersonalNote note) async {
    try {
      final created = await repo.create(note);
      notes = [created, ...notes];
      selected = created;
      notifyListeners();
      // FIX: Tăng số ghi chú trên ProfileViewModel ngay lập tức
      profileVM?.incrementNoteCount();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    try {
      await repo.delete(id);
      notes = notes.where((n) => n.id != id).toList();
      if (selected?.id == id) {
        selected = notes.isNotEmpty ? notes.first : null;
      }
      notifyListeners();
      // FIX: Giảm số ghi chú trên ProfileViewModel ngay lập tức
      profileVM?.decrementNoteCount();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }
}
