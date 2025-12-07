import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/gamification_model.dart';

class GamificationController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all citizens and rank them by ecoPoints from citizenProgress
  Future<List<CitizenRankModel>> fetchRankedCitizens() async {
    try {
      QuerySnapshot snapshot =
          await _firestore
              .collection('citizenProgress') // ✅ Using citizenProgress
              .orderBy('ecoPoints', descending: true)
              .get();

      List<CitizenRankModel> citizens = [];
      int rank = 1;

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        // Fetch profile pic from citizens collection
        String email = data['email'] ?? '';
        String? profilePic;

        if (email.isNotEmpty) {
          try {
            DocumentSnapshot citizenDoc =
                await _firestore.collection('citizens').doc(email).get();

            if (citizenDoc.exists) {
              Map<String, dynamic> citizenData =
                  citizenDoc.data() as Map<String, dynamic>;
              profilePic = citizenData['profilePic'];
            }
          } catch (e) {
            print('Error fetching profile pic for $email: $e');
          }
        }

        CitizenRankModel citizen = CitizenRankModel.fromMap(data);
        citizen.rank = rank;
        citizen.profilePic = profilePic; // Add profile pic
        citizens.add(citizen);
        rank++;
      }

      return citizens;
    } catch (e) {
      print('Error fetching ranked citizens: $e');
      return [];
    }
  }

  // Get current user's rank and data - Using email as document ID
  Future<CitizenRankModel?> getCurrentUserData(String email) async {
    try {
      // Direct access using email as document ID from citizenProgress
      DocumentSnapshot doc =
          await _firestore
              .collection('citizenProgress') // ✅ Changed to citizenProgress
              .doc(email)
              .get();

      if (!doc.exists) return null;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      CitizenRankModel citizen = CitizenRankModel.fromMap(data);

      // Fetch profile pic from citizens collection
      try {
        DocumentSnapshot citizenDoc =
            await _firestore.collection('citizens').doc(email).get();

        if (citizenDoc.exists) {
          Map<String, dynamic> citizenData =
              citizenDoc.data() as Map<String, dynamic>;
          citizen.profilePic = citizenData['profilePic'];
        }
      } catch (e) {
        print('Error fetching profile pic: $e');
      }

      // Get rank by fetching all citizens
      List<CitizenRankModel> allCitizens = await fetchRankedCitizens();
      for (var c in allCitizens) {
        if (c.email == email) {
          citizen.rank = c.rank;
          break;
        }
      }

      return citizen;
    } catch (e) {
      print('Error getting current user data: $e');
      return null;
    }
  }

  // Get top 3 citizens for podium
  Future<List<CitizenRankModel>> getTopThreeCitizens() async {
    try {
      List<CitizenRankModel> allCitizens = await fetchRankedCitizens();
      return allCitizens.take(3).toList();
    } catch (e) {
      print('Error getting top three citizens: $e');
      return [];
    }
  }

  // Get citizens around current user's rank
  Future<List<CitizenRankModel>> getCitizensAroundUser(String email) async {
    try {
      List<CitizenRankModel> allCitizens = await fetchRankedCitizens();

      int userIndex = allCitizens.indexWhere((c) => c.email == email);

      if (userIndex == -1) return [];

      // Get 1 citizen before and 1 after current user
      int startIndex = (userIndex - 1).clamp(0, allCitizens.length - 1);
      int endIndex = (userIndex + 2).clamp(0, allCitizens.length);

      return allCitizens.sublist(startIndex, endIndex);
    } catch (e) {
      print('Error getting citizens around user: $e');
      return [];
    }
  }

  // Get next tier information
  Map<String, dynamic> getNextTierInfo(int currentPoints) {
    List<Map<String, dynamic>> tiers = [
      {'name': 'Eco Beginner', 'points': 0},
      {'name': 'Eco Warrior', 'points': 100},
      {'name': 'Eco Hero', 'points': 300},
      {'name': 'Eco Champion', 'points': 500},
      {'name': 'Eco Legend', 'points': 1000},
    ];

    for (int i = 0; i < tiers.length; i++) {
      if (currentPoints < tiers[i]['points']) {
        return {
          'nextTier': tiers[i]['name'],
          'nextTierPoints': tiers[i]['points'],
          'currentPoints': currentPoints,
          'progress':
              i > 0
                  ? (currentPoints - tiers[i - 1]['points']) /
                      (tiers[i]['points'] - tiers[i - 1]['points'])
                  : currentPoints / tiers[i]['points'],
        };
      }
    }

    // If user has maximum points
    return {
      'nextTier': 'Max Level',
      'nextTierPoints': currentPoints,
      'currentPoints': currentPoints,
      'progress': 1.0,
    };
  }

  // Get current tier name
  String getCurrentTier(int points) {
    if (points >= 1000) return 'Eco Legend';
    if (points >= 500) return 'Eco Champion';
    if (points >= 300) return 'Eco Hero';
    if (points >= 100) return 'Eco Warrior';
    return 'Eco Beginner';
  }

  // Fetch user badges from citizenProgress
  Future<List<Map<String, dynamic>>> fetchUserBadges(String email) async {
    try {
      // Direct access using email as document ID from citizenProgress
      DocumentSnapshot doc =
          await _firestore
              .collection('citizenProgress') // ✅ Changed to citizenProgress
              .doc(email)
              .get();

      if (!doc.exists) return _getDefaultBadges();

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      int ecoPoints = data['ecoPoints'] ?? 0;

      // Calculate which badges are earned based on achievements
      return [
        {
          'icon': 'recycling',
          'label': 'Eco Advocate',
          'color': 'green',
          'earned': ecoPoints >= 50,
          'reward': '10 Plants',
          'message': '🎉 You Won!',
        },
        {
          'icon': 'water_drop',
          'label': 'Water Saver',
          'color': 'blue',
          'earned': ecoPoints >= 100,
          'reward': '30% Off Water Bill',
          'message': '💧 Amazing!',
        },
        {
          'icon': 'energy_savings_leaf',
          'label': 'Green Energy',
          'color': 'lightBlue',
          'earned': ecoPoints >= 150,
          'reward': 'Solar Battery',
          'message': '⚡ Fantastic!',
        },
        {
          'icon': 'emoji_events',
          'label': 'Waste Warrior',
          'color': 'teal',
          'earned': ecoPoints >= 200,
          'reward': 'Best From Waste Gift',
          'message': '🏆 Excellent!',
        },
        {
          'icon': 'star',
          'label': 'Daily Streak',
          'color': 'orange',
          'earned': ecoPoints >= 250,
          'reward': '\$150 Reward',
          'message': '⭐ Superb!',
        },
        {
          'icon': 'workspace_premium',
          'label': 'Community Hero',
          'color': 'amber',
          'earned': ecoPoints >= 300,
          'reward': 'Lead Community for 1 Week',
          'message': '👑 Legendary!',
        },
      ];
    } catch (e) {
      print('Error fetching user badges: $e');
      return _getDefaultBadges();
    }
  }

  List<Map<String, dynamic>> _getDefaultBadges() {
    return [
      {
        'icon': 'recycling',
        'label': 'Eco Advocate',
        'color': 'green',
        'earned': false,
        'reward': '10 Plants',
        'message': '🎉 You Won!',
      },
      {
        'icon': 'water_drop',
        'label': 'Water Saver',
        'color': 'blue',
        'earned': false,
        'reward': '30% Off Water Bill',
        'message': '💧 Amazing!',
      },
      {
        'icon': 'energy_savings_leaf',
        'label': 'Green Energy',
        'color': 'lightBlue',
        'earned': false,
        'reward': 'Solar Battery',
        'message': '⚡ Fantastic!',
      },
      {
        'icon': 'emoji_events',
        'label': 'Waste Warrior',
        'color': 'teal',
        'earned': false,
        'reward': 'Best From Waste Gift',
        'message': '🏆 Excellent!',
      },
      {
        'icon': 'star',
        'label': 'Daily Streak',
        'color': 'orange',
        'earned': false,
        'reward': '\$150 Reward',
        'message': '⭐ Superb!',
      },
      {
        'icon': 'workspace_premium',
        'label': 'Community Hero',
        'color': 'amber',
        'earned': false,
        'reward': 'Lead Community for 1 Week',
        'message': '👑 Legendary!',
      },
    ];
  }
}
