import '../../../domain/entities/recipe.dart';
import '../../dtos/recipe_dto.dart';
import '../../dtos/ingredient_dto.dart';
import '../../dtos/cooking_step_dto.dart';
import '../../interfaces/api/irecipe_api.dart';
import '../../interfaces/api/iingredient_api.dart';
import '../../interfaces/api/icooking_step_api.dart';
import '../../interfaces/mapper/imapper.dart';
import '../../interfaces/repositories/irecipe_repository.dart';
import '../local/app_database.dart';

// Helper: lấy tên enum an toàn trên mọi phiên bản Dart
String _enumName(dynamic e) => e.toString().split('.').last;


class RecipeRepository implements IRecipeRepository {
  final IRecipeApi recipeApi;
  final IIngredientApi ingredientApi;
  final ICookingStepApi cookingStepApi;
  final Imapper<RecipeDto, Recipe> mapper;
  final AppDatabase database;

  RecipeRepository({
    required this.recipeApi,
    required this.ingredientApi,
    required this.cookingStepApi,
    required this.mapper,
    required this.database,
  });

  @override
  Future<void> seedDemoIfEmpty() async {
    await recipeApi.seedDemoIfEmpty();
  }

  @override
  Future<List<Recipe>> getAll() async {
    final dtos = await recipeApi.getAll();
    final List<Recipe> recipes = [];
    for (var dto in dtos) {
      final populatedDto = await _populateRecipeDto(dto);
      recipes.add(mapper.map(populatedDto));
    }
    return recipes;
  }

  @override
  Future<Recipe?> getById(String id) async {
    final dto = await recipeApi.getById(id);
    if (dto == null) return null;
    final populatedDto = await _populateRecipeDto(dto);
    return mapper.map(populatedDto);
  }

  @override
  Future<Recipe> create(Recipe recipe) async {
    final db = await database.db;

    // BUG FIX: Không gọi getById() bên trong transaction — gây deadlock.
    // Toàn bộ insert xong trong transaction, đọc lại sau khi commit.
    await db.transaction((txn) async {
      final rDto = RecipeDto(
        id: recipe.id,
        name: recipe.name,
        description: recipe.description,
        category: _enumName(recipe.category),
      );
      await recipeApi.create(rDto, txn);

      for (var ing in recipe.ingredients) {
        await ingredientApi.create(IngredientDto(
          recipeId: recipe.id,
          name: ing.name,
          quantity: ing.quantity,
          unit: ing.unit,
        ), txn);
      }

      for (var step in recipe.steps) {
        await cookingStepApi.create(CookingStepDto(
          recipeId: recipe.id,
          description: step.description,
          timerMinutes: step.timerMinutes,
        ), txn);
      }
    });

    // Đọc lại sau khi transaction commit — an toàn
    return (await getById(recipe.id))!;
  }

  @override
  Future<Recipe> update(String id, Recipe recipe) async {
    final db = await database.db;

    // Update recipe + xóa và insert lại ingredients/steps trong một transaction
    await db.transaction((txn) async {
      final rDto = RecipeDto(
        id: id,
        name: recipe.name,
        description: recipe.description,
        category: _enumName(recipe.category),
      );
      await recipeApi.update(id, rDto, txn);

      // Xóa ingredients và steps cũ, insert lại mới
      await ingredientApi.deleteByRecipeId(id, txn);
      await cookingStepApi.deleteByRecipeId(id, txn);

      for (var ing in recipe.ingredients) {
        await ingredientApi.create(IngredientDto(
          recipeId: id,
          name: ing.name,
          quantity: ing.quantity,
          unit: ing.unit,
        ), txn);
      }

      for (var step in recipe.steps) {
        await cookingStepApi.create(CookingStepDto(
          recipeId: id,
          description: step.description,
          timerMinutes: step.timerMinutes,
        ), txn);
      }
    });

    return (await getById(id))!;
  }

  @override
  Future<void> delete(String id) async {
    await recipeApi.delete(id);
  }

  @override
  Future<List<Recipe>> getByFeastId(String feastId) async {
    final dtos = await recipeApi.getByFeastId(feastId);
    final List<Recipe> recipes = [];
    for (var dto in dtos) {
      final populatedDto = await _populateRecipeDto(dto);
      recipes.add(mapper.map(populatedDto));
    }
    return recipes;
  }

  @override
  Future<void> linkToFeast(String feastId, String recipeId) async {
    await recipeApi.linkToFeast(feastId, recipeId);
  }

  @override
  Future<void> unlinkFromFeast(String feastId, String recipeId) async {
    await recipeApi.unlinkFromFeast(feastId, recipeId);
  }

  Future<RecipeDto> _populateRecipeDto(RecipeDto dto) async {
    final ingredients = await ingredientApi.getByRecipeId(dto.id);
    final steps = await cookingStepApi.getByRecipeId(dto.id);
    return RecipeDto.fromMap(
      dto.toMap(),
      ingredients: ingredients,
      steps: steps,
    );
  }
}
