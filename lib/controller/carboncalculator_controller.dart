import 'package:flutter/material.dart';
import '../model/carbon_footprint_points_model.dart';
import '../model/carbonfootprint_model.dart';

class CarbonCalculatorController extends ChangeNotifier {
  final CarbonFootprintModel model = CarbonFootprintModel();
  final CarbonFootprintPointsModel pointsModel = CarbonFootprintPointsModel();

  bool isCalculated = false;
  String? userEmail; // Store user email

  // Getters from model
  double get totalFootprint => model.totalCarbonFootprint;
  String get level => model.footprintLevel;
  String get message => model.footprintMessage;
  Color get color => model.footprintColor;
  List<Color> get gradient => model.footprintGradient;
  Map<String, double> get breakdown => model.emissionBreakdown;

  // Set user email (call this when controller is initialized)
  void setUserEmail(String email) {
    userEmail = email;
    notifyListeners();
  }

  // Update methods
  void updateTransportMode(String value) {
    model.transportMode = value;
    notifyListeners();
  }

  void updateDailyDistance(double value) {
    model.dailyDistanceKm = value;
    notifyListeners();
  }

  void updateElectricity(double value) {
    model.monthlyElectricityKwh = value;
    notifyListeners();
  }

  void updateCookingFuel(String value) {
    model.cookingFuel = value;
    notifyListeners();
  }

  void updateDietPreference(String value) {
    model.dietPreference = value;
    notifyListeners();
  }

  void updateWaste(double value) {
    model.monthlyWasteKg = value;
    notifyListeners();
  }

  // Calculate footprint
  void calculateFootprint() {
    isCalculated = true;
    notifyListeners();
  }

  // ============================================================
  // 🎯 SAVE CARBON FOOTPRINT AND AWARD POINTS
  // ============================================================
  Future<Map<String, dynamic>> saveCarbonFootprintWithPoints() async {
    if (!isCalculated) {
      return {
        'success': false,
        'message': 'Please calculate your footprint first!',
        'points': 0,
      };
    }

    if (userEmail == null || userEmail!.isEmpty) {
      return {
        'success': false,
        'message': 'User email not found. Please login again.',
        'points': 0,
      };
    }

    try {
      print('💾 Saving carbon footprint data...');
      print('👤 User: $userEmail');
      print('📊 Total Footprint: ${totalFootprint.toStringAsFixed(1)} kg CO₂');

      // Calculate points
      int points = pointsModel.calculatePointsFromFootprint(totalFootprint);
      print('🏆 Points to be awarded: $points');

      // Add points to citizen
      bool success = await pointsModel.addCarbonFootprintPoints(
        citizenEmail: userEmail!,
        carbonFootprint: totalFootprint,
      );

      if (success) {
        return {
          'success': true,
          'message': pointsModel.getPointsDescription(totalFootprint),
          'points': points,
          'improvement': pointsModel.getImprovementMessage(totalFootprint),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to save data. Please try again.',
          'points': 0,
        };
      }
    } catch (e) {
      print('❌ Error saving carbon footprint: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
        'points': 0,
      };
    }
  }

  // Reset calculator
  void resetCalculator() {
    model.reset();
    isCalculated = false;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
