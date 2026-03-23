class CookingStep {
  final String description;
  final int? timerMinutes;

  const CookingStep({
    required this.description,
    this.timerMinutes,
  });

  CookingStep copyWith({
    String? description,
    int? timerMinutes,
  }) {
    return CookingStep(
      description: description ?? this.description,
      timerMinutes: timerMinutes ?? this.timerMinutes,
    );
  }
}
