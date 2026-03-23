import 'package:flutter/foundation.dart';
import '../../domain/entities/recipe.dart';
import '../../data/interfaces/repositories/irecipe_repository.dart';

class RecipeViewModel extends ChangeNotifier {
  final IRecipeRepository repo;

  RecipeViewModel({required this.repo});

  bool loading = false;
  String? error;
  List<Recipe> recipes = [];
  Recipe? selected;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await repo.seedDemoIfEmpty();
      recipes = await repo.getAll();
      if (recipes.isNotEmpty && selected == null) {
        selected = recipes.first;
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void select(Recipe recipe) {
    selected = recipe;
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      recipes = await repo.getAll();
      if (selected != null) {
        selected = recipes.cast<Recipe?>().firstWhere(
          (x) => x?.id == selected!.id,
          orElse: () => recipes.isNotEmpty ? recipes.first : selected,
        );
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> add(Recipe recipe) async {
    try {
      final created = await repo.create(recipe);
      recipes = [created, ...recipes];
      selected = created;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> update(String id, Recipe recipe) async {
    try {
      final updated = await repo.update(id, recipe);
      recipes = recipes.map((r) => r.id == id ? updated : r).toList();
      if (selected?.id == id) selected = updated;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    try {
      await repo.delete(id);
      recipes = recipes.where((r) => r.id != id).toList();
      if (selected?.id == id) {
        selected = recipes.isNotEmpty ? recipes.first : null;
      }
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }
}
