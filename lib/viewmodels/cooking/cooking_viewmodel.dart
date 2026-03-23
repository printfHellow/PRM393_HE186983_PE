import 'package:flutter/foundation.dart';
import '../../domain/entities/feast.dart';
import '../../domain/entities/cooking_step.dart';

class CookingViewModel extends ChangeNotifier {
  final Feast feast;
  late List<CookingStep> _allSteps;

  int _currentStepIndex = 0;
  // BUG FIX: Expose _isTimerRunning qua getter để View có thể sử dụng
  bool _isTimerRunning = false;

  CookingViewModel({required this.feast}) {
    _initSteps();
  }

  void _initSteps() {
    final List<CookingStep> steps = [];
    for (var recipe in feast.recipes) {
      steps.add(CookingStep(description: '— ${recipe.name} —'));
      steps.addAll(recipe.steps);
    }
    _allSteps = steps;
  }

  // Getters
  List<CookingStep> get steps => _allSteps;
  int get currentStepIndex => _currentStepIndex;
  CookingStep get currentStep => _allSteps[_currentStepIndex];
  double get progress => _allSteps.isEmpty ? 0 : (_currentStepIndex + 1) / _allSteps.length;
  bool get isLastStep => _currentStepIndex == _allSteps.length - 1;
  bool get isFirstStep => _currentStepIndex == 0;
  bool get isTimerRunning => _isTimerRunning; // BUG FIX: getter public

  void nextStep() {
    if (!isLastStep) {
      _currentStepIndex++;
      // Reset timer state khi chuyển bước
      _isTimerRunning = false;
      notifyListeners();
    }
  }

  void previousStep() {
    if (!isFirstStep) {
      _currentStepIndex--;
      _isTimerRunning = false;
      notifyListeners();
    }
  }

  void setTimerRunning(bool running) {
    _isTimerRunning = running;
    notifyListeners();
  }
}
