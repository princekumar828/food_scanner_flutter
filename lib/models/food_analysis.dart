class FoodAnalysis {
  final bool success;
  final String fileId;
  final List<String> detectedFoods;
  final List<BoundingBox> boundingBoxes;
  final List<NutritionData> nutritionData;
  final TotalNutrition totalNutrition;
  final List<String> suggestions;
  final Map<String, String> colorMap;
  final int processingTimeMs;
  final DateTime timestamp;

  // Enhanced data fields
  final List<EnhancedNutritionData>? enhancedNutritionData;
  final EnhancedTotalNutrition? enhancedTotalNutrition;
  final MealAnalysis? mealAnalysis;
  final HealthInsights? healthInsights;
  final DashboardMetrics? dashboardMetrics;
  final List<String>? personalizedSuggestions;

  FoodAnalysis({
    required this.success,
    required this.fileId,
    required this.detectedFoods,
    required this.boundingBoxes,
    required this.nutritionData,
    required this.totalNutrition,
    required this.suggestions,
    required this.colorMap,
    required this.processingTimeMs,
    required this.timestamp,
    this.enhancedNutritionData,
    this.enhancedTotalNutrition,
    this.mealAnalysis,
    this.healthInsights,
    this.dashboardMetrics,
    this.personalizedSuggestions,
  });

  factory FoodAnalysis.fromJson(Map<String, dynamic> json) {
    return FoodAnalysis(
      success: json['success'] ?? true,
      fileId: json['file_id'] ?? '',
      detectedFoods: List<String>.from(json['detected_foods'] ?? []),
      boundingBoxes: (json['bounding_boxes'] as List? ?? [])
          .map((box) => BoundingBox.fromJson(box))
          .toList(),
      nutritionData: (json['nutrition_data'] as List? ?? [])
          .map((data) => NutritionData.fromJson(data))
          .toList(),
      totalNutrition: json['total_nutrition'] != null
          ? TotalNutrition.fromJson(json['total_nutrition'])
          : TotalNutrition.empty(),
      suggestions: List<String>.from(json['suggestions'] ?? []),
      colorMap: Map<String, String>.from(json['color_map'] ?? {}),
      processingTimeMs: json['processing_time_ms'] ?? 0,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      enhancedNutritionData: json['enhanced_nutrition_data'] != null
          ? (json['enhanced_nutrition_data'] as List)
                .map((data) => EnhancedNutritionData.fromJson(data))
                .toList()
          : null,
      enhancedTotalNutrition: json['enhanced_total_nutrition'] != null
          ? EnhancedTotalNutrition.fromJson(json['enhanced_total_nutrition'])
          : null,
      mealAnalysis: json['meal_analysis'] != null
          ? MealAnalysis.fromJson(json['meal_analysis'])
          : null,
      healthInsights: json['health_insights'] != null
          ? HealthInsights.fromJson(json['health_insights'])
          : null,
      dashboardMetrics: json['dashboard_metrics'] != null
          ? DashboardMetrics.fromJson(json['dashboard_metrics'])
          : null,
      personalizedSuggestions: json['personalized_suggestions'] != null
          ? List<String>.from(json['personalized_suggestions'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'file_id': fileId,
      'detected_foods': detectedFoods,
      'bounding_boxes': boundingBoxes.map((box) => box.toJson()).toList(),
      'nutrition_data': nutritionData.map((data) => data.toJson()).toList(),
      'total_nutrition': totalNutrition.toJson(),
      'suggestions': suggestions,
      'color_map': colorMap,
      'processing_time_ms': processingTimeMs,
      'timestamp': timestamp.toIso8601String(),
      // Note: Enhanced data fields are excluded from persistence for now
    };
  }

  // Legacy getters for backward compatibility
  List<String> get aiSuggestions => suggestions;
  NutritionSummary? get nutritionSummary => totalNutrition.calories > 0
      ? NutritionSummary.fromTotalNutrition(totalNutrition)
      : null;
}

class DetectedFood {
  final String name;
  final double confidence;
  final String category;
  final BoundingBox? boundingBox;
  final NutritionInfo? nutrition;
  final String? description;

  DetectedFood({
    required this.name,
    required this.confidence,
    required this.category,
    this.boundingBox,
    this.nutrition,
    this.description,
  });

  factory DetectedFood.fromJson(Map<String, dynamic> json) {
    return DetectedFood(
      name: json['name'] ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      boundingBox: json['bounding_box'] != null
          ? BoundingBox.fromJson(json['bounding_box'])
          : null,
      nutrition: json['nutrition'] != null
          ? NutritionInfo.fromJson(json['nutrition'])
          : null,
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'confidence': confidence,
      'category': category,
      'bounding_box': boundingBox?.toJson(),
      'nutrition': nutrition?.toJson(),
      'description': description,
    };
  }
}

class BoundingBox {
  final String label;
  final int classId;
  final double cx;
  final double cy;
  final double w;
  final double h;
  final List<int> color;
  final double confidence;

  BoundingBox({
    required this.label,
    required this.classId,
    required this.cx,
    required this.cy,
    required this.w,
    required this.h,
    required this.color,
    required this.confidence,
  });

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      label: json['label'] ?? '',
      classId: json['class_id'] ?? 0,
      cx: (json['cx'] as num?)?.toDouble() ?? 0.0,
      cy: (json['cy'] as num?)?.toDouble() ?? 0.0,
      w: (json['w'] as num?)?.toDouble() ?? 0.0,
      h: (json['h'] as num?)?.toDouble() ?? 0.0,
      color: List<int>.from(json['color'] ?? []),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'class_id': classId,
      'cx': cx,
      'cy': cy,
      'w': w,
      'h': h,
      'color': color,
      'confidence': confidence,
    };
  }
}

class NutritionInfo {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;
  final String servingSize;

  NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.sodium,
    required this.servingSize,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) {
    return NutritionInfo(
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      fiber: (json['fiber'] as num?)?.toDouble() ?? 0.0,
      sugar: (json['sugar'] as num?)?.toDouble() ?? 0.0,
      sodium: (json['sodium'] as num?)?.toDouble() ?? 0.0,
      servingSize: json['serving_size'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'serving_size': servingSize,
    };
  }
}

class NutritionSummary {
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double totalFiber;
  final double totalSugar;
  final double totalSodium;
  final Map<String, double> vitamins;
  final Map<String, double> minerals;

  NutritionSummary({
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalFiber,
    required this.totalSugar,
    required this.totalSodium,
    required this.vitamins,
    required this.minerals,
  });

  factory NutritionSummary.fromJson(Map<String, dynamic> json) {
    return NutritionSummary(
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0.0,
      totalProtein: (json['total_protein'] as num?)?.toDouble() ?? 0.0,
      totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0.0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0.0,
      totalFiber: (json['total_fiber'] as num?)?.toDouble() ?? 0.0,
      totalSugar: (json['total_sugar'] as num?)?.toDouble() ?? 0.0,
      totalSodium: (json['total_sodium'] as num?)?.toDouble() ?? 0.0,
      vitamins: Map<String, double>.from(json['vitamins'] ?? {}),
      minerals: Map<String, double>.from(json['minerals'] ?? {}),
    );
  }

  factory NutritionSummary.fromTotalNutrition(TotalNutrition total) {
    return NutritionSummary(
      totalCalories: total.calories,
      totalProtein: total.proteins,
      totalCarbs: total.carbs,
      totalFat: total.fat,
      totalFiber: 0.0,
      totalSugar: 0.0,
      totalSodium: 0.0,
      vitamins: {},
      minerals: {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fat': totalFat,
      'total_fiber': totalFiber,
      'total_sugar': totalSugar,
      'total_sodium': totalSodium,
      'vitamins': vitamins,
      'minerals': minerals,
    };
  }
}

// New classes to match API response structure
class NutritionData {
  final String foodItem;
  final double calories;
  final double proteins;
  final double fat;
  final double carbs;
  final String servingSize;

  NutritionData({
    required this.foodItem,
    required this.calories,
    required this.proteins,
    required this.fat,
    required this.carbs,
    required this.servingSize,
  });

  factory NutritionData.fromJson(Map<String, dynamic> json) {
    return NutritionData(
      foodItem: json['food_item'] ?? '',
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      proteins: (json['proteins'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
      servingSize: json['serving_size'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'food_item': foodItem,
      'calories': calories,
      'proteins': proteins,
      'fat': fat,
      'carbs': carbs,
      'serving_size': servingSize,
    };
  }
}

class TotalNutrition {
  final double calories;
  final double proteins;
  final double fat;
  final double carbs;

  TotalNutrition({
    required this.calories,
    required this.proteins,
    required this.fat,
    required this.carbs,
  });

  factory TotalNutrition.fromJson(Map<String, dynamic> json) {
    return TotalNutrition(
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      proteins: (json['proteins'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
    );
  }

  factory TotalNutrition.empty() {
    return TotalNutrition(calories: 0.0, proteins: 0.0, fat: 0.0, carbs: 0.0);
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'proteins': proteins,
      'fat': fat,
      'carbs': carbs,
    };
  }
}

// Enhanced nutrition data models for new API response
class EnhancedNutritionData {
  final String foodItem;
  final int quantity;
  final double estimatedWeightGrams;
  final double calories;
  final Macronutrients macronutrients;
  final Micronutrients micronutrients;
  final String servingSize;
  final String preparationMethod;
  final String freshnessQuality;
  final String glycemicIndex;
  final List<String> allergens;
  final List<String> dietaryTags;
  final int healthScore;
  final String calorientDensity;

  EnhancedNutritionData({
    required this.foodItem,
    required this.quantity,
    required this.estimatedWeightGrams,
    required this.calories,
    required this.macronutrients,
    required this.micronutrients,
    required this.servingSize,
    required this.preparationMethod,
    required this.freshnessQuality,
    required this.glycemicIndex,
    required this.allergens,
    required this.dietaryTags,
    required this.healthScore,
    required this.calorientDensity,
  });

  factory EnhancedNutritionData.fromJson(Map<String, dynamic> json) {
    return EnhancedNutritionData(
      foodItem: json['food_item'] ?? '',
      quantity: json['quantity'] ?? 1,
      estimatedWeightGrams:
          (json['estimated_weight_grams'] as num?)?.toDouble() ?? 0.0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      macronutrients: Macronutrients.fromJson(json['macronutrients'] ?? {}),
      micronutrients: Micronutrients.fromJson(json['micronutrients'] ?? {}),
      servingSize: json['serving_size'] ?? '',
      preparationMethod: json['preparation_method'] ?? '',
      freshnessQuality: json['freshness_quality'] ?? '',
      glycemicIndex: json['glycemic_index'] ?? '',
      allergens: List<String>.from(json['allergens'] ?? []),
      dietaryTags: List<String>.from(json['dietary_tags'] ?? []),
      healthScore: json['health_score'] ?? 0,
      calorientDensity: json['calorie_density'] ?? '',
    );
  }
}

class Macronutrients {
  final double proteins;
  final double carbohydrates;
  final double dietaryFiber;
  final double totalFat;
  final double saturatedFat;
  final double sugar;
  final double sodium;

  Macronutrients({
    required this.proteins,
    required this.carbohydrates,
    required this.dietaryFiber,
    required this.totalFat,
    required this.saturatedFat,
    required this.sugar,
    required this.sodium,
  });

  factory Macronutrients.fromJson(Map<String, dynamic> json) {
    return Macronutrients(
      proteins: (json['proteins'] as num?)?.toDouble() ?? 0.0,
      carbohydrates: (json['carbohydrates'] as num?)?.toDouble() ?? 0.0,
      dietaryFiber: (json['dietary_fiber'] as num?)?.toDouble() ?? 0.0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0.0,
      saturatedFat: (json['saturated_fat'] as num?)?.toDouble() ?? 0.0,
      sugar: (json['sugar'] as num?)?.toDouble() ?? 0.0,
      sodium: (json['sodium'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Micronutrients {
  final double vitaminC;
  final double vitaminA;
  final double iron;
  final double calcium;
  final double potassium;

  Micronutrients({
    required this.vitaminC,
    required this.vitaminA,
    required this.iron,
    required this.calcium,
    required this.potassium,
  });

  factory Micronutrients.fromJson(Map<String, dynamic> json) {
    return Micronutrients(
      vitaminC: (json['vitamin_c'] as num?)?.toDouble() ?? 0.0,
      vitaminA: (json['vitamin_a'] as num?)?.toDouble() ?? 0.0,
      iron: (json['iron'] as num?)?.toDouble() ?? 0.0,
      calcium: (json['calcium'] as num?)?.toDouble() ?? 0.0,
      potassium: (json['potassium'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class EnhancedTotalNutrition {
  final double totalCalories;
  final double totalProteins;
  final double totalCarbohydrates;
  final double totalFat;
  final double totalFiber;
  final double totalSugar;
  final double totalSodium;

  EnhancedTotalNutrition({
    required this.totalCalories,
    required this.totalProteins,
    required this.totalCarbohydrates,
    required this.totalFat,
    required this.totalFiber,
    required this.totalSugar,
    required this.totalSodium,
  });

  factory EnhancedTotalNutrition.fromJson(Map<String, dynamic> json) {
    return EnhancedTotalNutrition(
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0.0,
      totalProteins: (json['total_proteins'] as num?)?.toDouble() ?? 0.0,
      totalCarbohydrates:
          (json['total_carbohydrates'] as num?)?.toDouble() ?? 0.0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0.0,
      totalFiber: (json['total_fiber'] as num?)?.toDouble() ?? 0.0,
      totalSugar: (json['total_sugar'] as num?)?.toDouble() ?? 0.0,
      totalSodium: (json['total_sodium'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class MealAnalysis {
  final int overallHealthScore;
  final String macronutrientBalance;
  final String estimatedMealType;
  final String cuisineType;
  final List<String> cookingMethods;
  final String nutritionalDensity;
  final String portionAdequacy;

  MealAnalysis({
    required this.overallHealthScore,
    required this.macronutrientBalance,
    required this.estimatedMealType,
    required this.cuisineType,
    required this.cookingMethods,
    required this.nutritionalDensity,
    required this.portionAdequacy,
  });

  factory MealAnalysis.fromJson(Map<String, dynamic> json) {
    return MealAnalysis(
      overallHealthScore: json['overall_health_score'] ?? 0,
      macronutrientBalance: json['macronutrient_balance'] ?? '',
      estimatedMealType: json['estimated_meal_type'] ?? '',
      cuisineType: json['cuisine_type'] ?? '',
      cookingMethods: List<String>.from(json['cooking_methods'] ?? []),
      nutritionalDensity: json['nutritional_density'] ?? '',
      portionAdequacy: json['portion_adequacy'] ?? '',
    );
  }
}

class HealthInsights {
  final List<String> dietaryBenefits;
  final List<String> nutritionalConcerns;
  final List<String> improvementSuggestions;

  HealthInsights({
    required this.dietaryBenefits,
    required this.nutritionalConcerns,
    required this.improvementSuggestions,
  });

  factory HealthInsights.fromJson(Map<String, dynamic> json) {
    return HealthInsights(
      dietaryBenefits: List<String>.from(json['dietary_benefits'] ?? []),
      nutritionalConcerns: List<String>.from(
        json['nutritional_concerns'] ?? [],
      ),
      improvementSuggestions: List<String>.from(
        json['improvement_suggestions'] ?? [],
      ),
    );
  }
}

class DashboardMetrics {
  final double proteinPercentage;
  final double carbPercentage;
  final double fatPercentage;
  final double fiberPer1000Cal;
  final double sodiumPer1000Cal;

  DashboardMetrics({
    required this.proteinPercentage,
    required this.carbPercentage,
    required this.fatPercentage,
    required this.fiberPer1000Cal,
    required this.sodiumPer1000Cal,
  });

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    return DashboardMetrics(
      proteinPercentage:
          (json['protein_percentage'] as num?)?.toDouble() ?? 0.0,
      carbPercentage: (json['carb_percentage'] as num?)?.toDouble() ?? 0.0,
      fatPercentage: (json['fat_percentage'] as num?)?.toDouble() ?? 0.0,
      fiberPer1000Cal: (json['fiber_per_1000_cal'] as num?)?.toDouble() ?? 0.0,
      sodiumPer1000Cal:
          (json['sodium_per_1000_cal'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
