import 'package:flutter/foundation.dart';
import '../../domain/entities/shopping_item.dart';
import '../../data/interfaces/repositories/ishopping_repository.dart';

class ShoppingViewModel extends ChangeNotifier {
  final IShoppingRepository repo;

  ShoppingViewModel({required this.repo});

  bool loading = false;
  String? error;
  List<ShoppingItem> items = [];
  ShoppingItem? selected;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await repo.seedDemoIfEmpty();
      items = await repo.getAll();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void select(ShoppingItem item) {
    selected = item;
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      items = await repo.getAll();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> add(ShoppingItem item) async {
    try {
      final created = await repo.create(item);
      items = [created, ...items];
      selected = created;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggle(String id, bool isChecked) async {
    try {
      await repo.toggleStatus(id, isChecked);
      items = items.map((i) => i.id == id ? i.copyWith(isChecked: isChecked) : i).toList();
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    try {
      await repo.delete(id);
      items = items.where((i) => i.id != id).toList();
      if (selected?.id == id) selected = null;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> clearAll() async {
    try {
      await repo.clearAll();
      items = [];
      selected = null;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }
}
