import '../../../domain/entities/cooking_step.dart';
import '../../dtos/cooking_step_dto.dart';
import '../../interfaces/api/icooking_step_api.dart';
import '../../interfaces/mapper/imapper.dart';
import '../../interfaces/repositories/icooking_step_repository.dart';

class CookingStepRepository implements ICookingStepRepository {
  final ICookingStepApi api;
  final Imapper<CookingStepDto, CookingStep> mapper;

  CookingStepRepository({required this.api, required this.mapper});

  @override
  Future<List<CookingStep>> getByRecipeId(String recipeId) async {
    final dtos = await api.getByRecipeId(recipeId);
    return dtos.map(mapper.map).toList();
  }

  @override
  Future<CookingStep> create(String recipeId, CookingStep step) async {
    final dto = CookingStepDto(
      recipeId: recipeId,
      description: step.description,
      timerMinutes: step.timerMinutes,
    );
    final id = await api.create(dto);
    final savedDto = await api.getById(id);
    if (savedDto == null) throw Exception('Create step failed');
    return mapper.map(savedDto);
  }

  @override
  Future<CookingStep> update(int id, CookingStep step) async {
    final existingDto = await api.getById(id);
    if (existingDto == null) throw Exception('Step not found');

    final dto = CookingStepDto(
      id: id,
      recipeId: existingDto.recipeId,
      description: step.description,
      timerMinutes: step.timerMinutes,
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
