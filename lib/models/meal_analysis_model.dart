class MealAnalysis {
  final String dishName;
  final int estimatedCalories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String coachTip;

  MealAnalysis({
    required this.dishName,
    required this.estimatedCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.coachTip,
  });

  factory MealAnalysis.fromJson(Map<String, dynamic> json) {
    return MealAnalysis(
      dishName: json['dish_name'] ?? 'Plato identificado',
      estimatedCalories: (json['estimated_calories'] as num?)?.toInt() ?? 0,
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0.0,
      carbsG: (json['carbs_g'] as num?)?.toDouble() ?? 0.0,
      fatG: (json['fat_g'] as num?)?.toDouble() ?? 0.0,
      coachTip: json['coach_tip'] ?? '¡Buen provecho!',
    );
  }
}