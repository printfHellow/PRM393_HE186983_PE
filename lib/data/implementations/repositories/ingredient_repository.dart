import '../../../domain/entities/ingredient.dart';
import '../../dtos/ingredient_dto.dart';
import '../../interfaces/api/iingredient_api.dart';
import '../../interfaces/mapper/imapper.dart';
import '../../interfaces/repositories/iingredient_repository.dart';

class IngredientRepository implements IIngredientRepository {
  final IIngredientApi api;
  final Imapper<IngredientDto, Ingredient> mapper;

  IngredientRepository({required this.api, required this.mapper});

  @override
  Future<List<Ingredient>> getByRecipeId(String recipeId) async {
    final dtos = await api.getByRecipeId(recipeId);
    return dtos.map(mapper.map).toList();
  }

  @override
  Future<Ingredient?> getById(int id) async {
    final dto = await api.getById(id);
    return dto == null ? null : mapper.map(dto);
  }

  @override
  Future<Ingredient> create(String recipeId, Ingredient ingredient) async {
    final dto = IngredientDto(
      recipeId: recipeId,
      name: ingredient.name,
      quantity: ingredient.quantity,
      unit: ingredient.unit,
    );
    final id = await api.create(dto);
    final savedDto = await api.getById(id);
    if (savedDto == null) throw Exception('Create ingredient failed');
    return mapper.map(savedDto);
  }

  @override
  Future<Ingredient> update(int id, Ingredient ingredient) async {
    final existingDto = await api.getById(id);
    if (existingDto == null) throw Exception('Ingredient not found');

    final dto = IngredientDto(
      id: id,
      recipeId: existingDto.recipeId,
      name: ingredient.name,
      quantity: ingredient.quantity,
      unit: ingredient.unit,
    );
    await api.update(id, dto);
    final updatedDto = await api.getById(id);
    return mapper.map(updatedDto!);
  }

  @override
  Future<void> delete(int id) async {
    await api.delete(id);
  }
}
