class CitizenRankModel {
  String? fullName;
  String? email;
  int? ecoPoints;
  String? profilePic;
  int? rank;

  CitizenRankModel({
    this.fullName,
    this.email,
    this.ecoPoints,
    this.profilePic,
    this.rank,
  });

  factory CitizenRankModel.fromMap(Map<String, dynamic> map) {
    return CitizenRankModel(
      fullName: map['fullName'],
      email: map['email'],
      ecoPoints: map['ecoPoints'] ?? 0,
      profilePic: map['profilePic'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'ecoPoints': ecoPoints,
      'profilePic': profilePic,
    };
  }
}

class BadgeModel {
  String label;
  String iconName;
  String colorValue;
  bool earned;
  String reward;
  String message;

  BadgeModel({
    required this.label,
    required this.iconName,
    required this.colorValue,
    required this.earned,
    required this.reward,
    required this.message,
  });

  factory BadgeModel.fromMap(Map<String, dynamic> map) {
    return BadgeModel(
      label: map['label'] ?? '',
      iconName: map['iconName'] ?? 'recycling',
      colorValue: map['colorValue'] ?? 'green',
      earned: map['earned'] ?? false,
      reward: map['reward'] ?? '',
      message: map['message'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'iconName': iconName,
      'colorValue': colorValue,
      'earned': earned,
      'reward': reward,
      'message': message,
    };
  }
}
