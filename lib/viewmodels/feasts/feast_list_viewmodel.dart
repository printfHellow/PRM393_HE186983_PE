import 'package:flutter/foundation.dart';
import '../../domain/entities/feast.dart';
import '../../data/interfaces/repositories/ifeast_repository.dart';
import '../profile/profile_viewmodel.dart';

class FeastListViewModel extends ChangeNotifier {
  final IFeastRepository repo;
  ProfileViewModel? profileVM;

  FeastListViewModel({required this.repo});

  bool loading = false;
  bool saving = false;
  String? error;

  List<Feast> feasts = [];
  Feast? selected;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await repo.seedDemoIfEmpty();
      feasts = await repo.getAll();
      if (feasts.isNotEmpty && selected == null) selected = feasts.first;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void select(Feast f) { selected = f; notifyListeners(); }

  Future<void> refresh() async {
    try {
      feasts = await repo.getAll();
      if (selected != null) {
        selected = feasts.cast<Feast?>().firstWhere(
          (x) => x?.id == selected!.id,
          orElse: () => feasts.isNotEmpty ? feasts.first : selected,
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  /// Tạo mâm cỗ mới — trả về Feast đã lưu (có id thực)
  Future<Feast?> create(Feast feast) async {
    saving = true; error = null; notifyListeners();
    try {
      final created = await repo.create(feast);
      feasts = [created, ...feasts];
      selected = created;
      notifyListeners();
      return created;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return null;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  /// Cập nhật mâm cỗ — trả về Feast mới nhất
  Future<Feast?> updateFeast(String id, Feast feast) async {
    saving = true; error = null; notifyListeners();
    try {
      final updated = await repo.update(id, feast);
      feasts = feasts.map((f) => f.id == id ? updated : f).toList();
      if (selected?.id == id) selected = updated;
      notifyListeners();
      return updated;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return null;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    try {
      await repo.delete(id);
      feasts = feasts.where((f) => f.id != id).toList();
      if (selected?.id == id) selected = feasts.isNotEmpty ? feasts.first : null;
      notifyListeners();
    } catch (e) {
      error = e.toString(); notifyListeners();
    }
  }

  Future<void> toggleFavorite(Feast feast) async {
    try {
      final newStatus = !feast.isFavorite;
      await repo.toggleFavorite(feast.id, newStatus);
      final updated = feast.copyWith(isFavorite: newStatus);
      feasts = feasts.map((f) => f.id == feast.id ? updated : f).toList();
      if (selected?.id == feast.id) selected = updated;
      notifyListeners();
      if (newStatus) { profileVM?.incrementFavoriteCount(); }
      else { profileVM?.decrementFavoriteCount(); }
    } catch (e) {
      error = e.toString(); notifyListeners();
    }
  }
}
