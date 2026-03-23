import 'package:sqflite/sqflite.dart';
import '../../../domain/entities/feast.dart';
import '../../../domain/entities/recipe.dart';
import '../../dtos/feast_dto.dart';
import '../../dtos/recipe_dto.dart';
import '../../dtos/ingredient_dto.dart';
import '../../dtos/cooking_step_dto.dart';
import '../../interfaces/api/ifeast_api.dart';
import '../../interfaces/api/irecipe_api.dart';
import '../../interfaces/api/iingredient_api.dart';
import '../../interfaces/api/icooking_step_api.dart';
import '../../interfaces/mapper/imapper.dart';
import '../../interfaces/repositories/ifeast_repository.dart';
import '../local/app_database.dart';

// Helper: lấy tên enum an toàn trên mọi phiên bản Dart
String _enumName(dynamic e) => e.toString().split('.').last;


class FeastRepository implements IFeastRepository {
  final IFeastApi feastApi;
  final IRecipeApi recipeApi;
  final IIngredientApi ingredientApi;
  final ICookingStepApi cookingStepApi;
  final Imapper<FeastDto, Feast> mapper;
  final AppDatabase database;

  FeastRepository({
    required this.feastApi,
    required this.recipeApi,
    required this.ingredientApi,
    required this.cookingStepApi,
    required this.mapper,
    required this.database,
  });

  @override
  Future<void> seedDemoIfEmpty() async {
    await feastApi.seedDemoIfEmpty();
    await recipeApi.seedDemoIfEmpty();
  }

  @override
  Future<List<Feast>> getAll() async {
    final feastDtos = await feastApi.getAll();
    final List<Feast> feasts = [];
    for (var dto in feastDtos) {
      final populatedDto = await _populateFeastDto(dto);
      feasts.add(mapper.map(populatedDto));
    }
    return feasts;
  }

  @override
  Future<Feast?> getById(String id) async {
    final dto = await feastApi.getById(id);
    if (dto == null) return null;
    final populatedDto = await _populateFeastDto(dto);
    return mapper.map(populatedDto);
  }

  @override
  Future<Feast> create(Feast feast) async {
    final db = await database.db;
    await db.transaction((txn) async {
      final feastDto = FeastDto(
        id: feast.id,
        name: feast.name,
        description: feast.description,
        imageEmoji: feast.imageEmoji,
        isFavorite: feast.isFavorite ? 1 : 0,
      );
      await feastApi.create(feastDto, txn);

      for (var recipe in feast.recipes) {
        await _upsertRecipeInTxn(txn, feast.id, recipe);
      }
    });
    return (await getById(feast.id))!;
  }

  @override
  Future<Feast> update(String id, Feast feast) async {
    final db = await database.db;

    // 1. Lấy danh sách recipe ID cũ đang link với feast này
    final oldRecipeDtos = await recipeApi.getByFeastId(id);
    final oldIds = oldRecipeDtos.map((r) => r.id).toSet();
    final newIds = feast.recipes.map((r) => r.id).toSet();

    await db.transaction((txn) async {
      // 2. Update thông tin cơ bản của feast (giữ nguyên isFavorite)
      final existing = await feastApi.getById(id, txn);
      final feastDto = FeastDto(
        id: id,
        name: feast.name,
        description: feast.description,
        imageEmoji: feast.imageEmoji,
        isFavorite: existing?.isFavorite ?? 0,
      );
      await feastApi.update(id, feastDto, txn);

      // 3. Unlink những recipe bị bỏ khỏi mâm cỗ
      for (final removedId in oldIds.difference(newIds)) {
        await recipeApi.unlinkFromFeast(id, removedId, txn);
      }

      // 4. Upsert + link những recipe mới thêm vào
      for (final recipe in feast.recipes) {
        await _upsertRecipeInTxn(txn, id, recipe);
      }
    });

    return (await getById(id))!;
  }

  @override
  Future<void> delete(String id) async {
    await feastApi.delete(id);
  }

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final existing = await feastApi.getById(id);
    if (existing != null) {
      final dto = FeastDto(
        id: existing.id,
        name: existing.name,
        description: existing.description,
        imageEmoji: existing.imageEmoji,
        isFavorite: isFavorite ? 1 : 0,
      );
      await feastApi.update(id, dto);
    }
  }

  // ── Helper: upsert một recipe và link vào feast trong transaction ──
  Future<void> _upsertRecipeInTxn(
      DatabaseExecutor txn, String feastId, Recipe recipe) async {
    final rDto = RecipeDto(
      id: recipe.id,
      name: recipe.name,
      description: recipe.description,
      category: _enumName(recipe.category),
    );
    // REPLACE để handle cả create lẫn update
    await recipeApi.create(rDto, txn);

    // Xóa ingredients/steps cũ rồi insert lại (luôn đồng bộ)
    await ingredientApi.deleteByRecipeId(recipe.id, txn);
    await cookingStepApi.deleteByRecipeId(recipe.id, txn);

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

    // Link vào feast (IGNORE nếu đã tồn tại)
    await recipeApi.linkToFeast(feastId, recipe.id, txn);
  }

  Future<FeastDto> _populateFeastDto(FeastDto feastDto) async {
    final recipeDtos = await recipeApi.getByFeastId(feastDto.id);
    final List<RecipeDto> fullRecipeDtos = [];
    for (var rDto in recipeDtos) {
      final ingredients = await ingredientApi.getByRecipeId(rDto.id);
      final steps = await cookingStepApi.getByRecipeId(rDto.id);
      fullRecipeDtos.add(RecipeDto.fromMap(
        rDto.toMap(),
        ingredients: ingredients,
        steps: steps,
      ));
    }
    return FeastDto.fromMap(feastDto.toMap(), recipes: fullRecipeDtos);
  }
}
