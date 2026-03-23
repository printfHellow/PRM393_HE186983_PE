import '../../../domain/entities/cooking_step.dart';
import '../../dtos/cooking_step_dto.dart';
import '../../interfaces/mapper/imapper.dart';

class CookingStepMapper implements Imapper<CookingStepDto, CookingStep> {
  @override
  CookingStep map(CookingStepDto input) {
    return CookingStep(
      description: input.description,
      timerMinutes: input.timerMinutes,
    );
  }
}
