import 'package:flutter/material.dart';

// ==================== MODEL ====================
class CarbonFootprintModel {
  // Transport
  String transportMode = 'Car';
  double dailyDistanceKm = 20.0;

  // Electricity
  double monthlyElectricityKwh = 150.0;

  // Cooking
  String cookingFuel = 'LPG Gas';
  double monthlyGasKg = 5.0;

  // Diet
  String dietPreference = 'Vegetarian';
  int mealsPerMonth = 90;

  // Shopping
  double monthlyShopping = 4000.0;

  // Waste
  double monthlyWasteKg = 10.0;

  // Emission Factors (kg CO₂ per unit)
  static const Map<String, double> transportFactors = {
    'Car': 0.21,
    'Bike': 0.1,
    'Public Transport': 0.05,
    'Walking': 0.0,
  };

  static const double electricityFactor = 0.85; // per kWh
  static const double lpgFactor = 2.98; // per kg
  static const double electricCookingFactor =
      0.85; // per kWh (assuming 100 kWh/month)
  static const double biomassFactor = 1.5; // per kg

  static const Map<String, double> dietFactors = {
    'Vegetarian': 1.0,
    'Non-Vegetarian': 2.5,
    'Vegan': 0.7,
  };

  static const double shoppingFactor = 0.4; // per ₹1000
  static const double wasteFactor = 1.9; // per kg

  // Calculate individual emissions
  double get transportEmission {
    double monthlyKm = dailyDistanceKm * 30;
    return monthlyKm * (transportFactors[transportMode] ?? 0);
  }

  double get electricityEmission {
    return monthlyElectricityKwh * electricityFactor;
  }

  double get cookingEmission {
    if (cookingFuel == 'LPG Gas') {
      return monthlyGasKg * lpgFactor;
    } else if (cookingFuel == 'Electric') {
      return 100 * electricCookingFactor; // Assuming 100 kWh for cooking
    } else {
      return 10 * biomassFactor; // Assuming 10 kg biomass
    }
  }

  double get dietEmission {
    return mealsPerMonth * (dietFactors[dietPreference] ?? 1.0);
  }

  double get shoppingEmission {
    return (monthlyShopping / 1000) * shoppingFactor;
  }

  double get wasteEmission {
    return monthlyWasteKg * wasteFactor;
  }

  // Total carbon footprint
  double get totalCarbonFootprint {
    return transportEmission +
        electricityEmission +
        cookingEmission +
        dietEmission +
        shoppingEmission +
        wasteEmission;
  }

  // Get level
  String get footprintLevel {
    double total = totalCarbonFootprint;
    if (total <= 150) return 'Low';
    if (total <= 300) return 'Moderate';
    return 'High';
  }

  // Get message
  String get footprintMessage {
    switch (footprintLevel) {
      case 'Low':
        return 'Great! You\'re eco-friendly.';
      case 'Moderate':
        return 'Good but scope to improve.';
      case 'High':
        return 'Consider reducing travel and energy usage.';
      default:
        return '';
    }
  }

  // Get color
  Color get footprintColor {
    switch (footprintLevel) {
      case 'Low':
        return Colors.green.shade600;
      case 'Moderate':
        return Colors.orange.shade600;
      case 'High':
        return Colors.red.shade600;
      default:
        return Colors.grey;
    }
  }

  List<Color> get footprintGradient {
    switch (footprintLevel) {
      case 'Low':
        return [Colors.green.shade400, Colors.green.shade600];
      case 'Moderate':
        return [Colors.orange.shade400, Colors.orange.shade600];
      case 'High':
        return [Colors.red.shade400, Colors.red.shade600];
      default:
        return [Colors.grey, Colors.grey];
    }
  }

  // Get breakdown
  Map<String, double> get emissionBreakdown {
    return {
      'Transport': transportEmission,
      'Electricity': electricityEmission,
      'Cooking': cookingEmission,
      'Diet': dietEmission,
      'Shopping': shoppingEmission,
      'Waste': wasteEmission,
    };
  }

  // Reset model
  void reset() {
    transportMode = 'Car';
    dailyDistanceKm = 20.0;
    monthlyElectricityKwh = 150.0;
    cookingFuel = 'LPG Gas';
    monthlyGasKg = 5.0;
    dietPreference = 'Vegetarian';
    mealsPerMonth = 90;
    monthlyShopping = 4000.0;
    monthlyWasteKg = 10.0;
  }
}
