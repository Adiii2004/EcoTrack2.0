import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:scratcher/scratcher.dart';

import '../model/usernamemodel.dart';
import 'earn_eco_points.dart';
import 'my_progress.dart';
import '../controller/gamification_controller.dart';
import '../model/gamification_model.dart';

class GamificationScreen extends StatefulWidget {
  Usernamemodel? usernamemodelObj;
  GamificationScreen({super.key, this.usernamemodelObj});

  @override
  State<GamificationScreen> createState() => _GamificationScreenState();
}

class _GamificationScreenState extends State<GamificationScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AnimationController _entryController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final AnimationController _rotationController;
  late final Animation<double> _rotationAnimation;
  late final AnimationController _particleController;
  late final AnimationController _badgeRotationController;

  final List<_Particle> _particles = [];
  final _rnd = math.Random();
  final Map<String, bool> _badgeRevealed = {};
  final GamificationController _controller = GamificationController();

  // Data from Firebase
  CitizenRankModel? _currentUser;
  List<CitizenRankModel> _topThreeCitizens = [];
  List<CitizenRankModel> _citizensAroundUser = [];
  List<Map<String, dynamic>> _userBadges = [];
  Map<String, dynamic> _tierInfo = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadData();
  }

  void _initAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _entryController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeIn,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOut));
    _entryController.forward();

    _rotationController = AnimationController(
      duration: const Duration(seconds: 40),
      vsync: this,
    )..repeat();
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_rotationController);

    _particleController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 60),
          )
          ..addListener(_onParticleTick)
          ..repeat();

    for (int i = 0; i < 28; i++) {
      _particles.add(_Particle.random(_rnd));
    }

    _badgeRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  Future<void> _loadData() async {
    if (widget.usernamemodelObj?.email == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      // Fetch all data from Firebase
      final currentUser = await _controller.getCurrentUserData(
        widget.usernamemodelObj!.email!,
      );
      final topThree = await _controller.getTopThreeCitizens();
      final aroundUser = await _controller.getCitizensAroundUser(
        widget.usernamemodelObj!.email!,
      );
      final badges = await _controller.fetchUserBadges(
        widget.usernamemodelObj!.email!,
      );

      final tierInfo = _controller.getNextTierInfo(currentUser?.ecoPoints ?? 0);

      setState(() {
        _currentUser = currentUser;
        _topThreeCitizens = topThree;
        _citizensAroundUser = aroundUser;
        _userBadges = badges;
        _tierInfo = tierInfo;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading gamification data: $e');
      setState(() => _isLoading = false);
    }
  }

  void _onParticleTick() {
    for (var p in _particles) {
      p.dy -= p.speed;
      p.angle += p.rotationSpeed;
      p.opacity = (0.4 + 0.6 * math.sin(p.age * 0.3)).clamp(0.15, 0.9);
      p.age += 0.02;

      if (p.dy < -0.2) {
        p.dy = 1.2 + _rnd.nextDouble() * 0.2;
        p.dx = _rnd.nextDouble();
        p.size = (10 + _rnd.nextDouble() * 18);
        p.speed = 0.002 + _rnd.nextDouble() * 0.006;
        p.rotationSpeed = (-0.02 + _rnd.nextDouble() * 0.04);
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _entryController.dispose();
    _rotationController.dispose();
    _particleController.dispose();
    _badgeRotationController.dispose();
    super.dispose();
  }

  void _openBadgeScratchCard(Map<String, dynamic> badge) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => _BadgeScratchCardDialog(
            badge: badge,
            onRevealed: () {
              setState(() {
                _badgeRevealed[badge['label']] = true;
              });
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFE8F5E9),
        body: Center(
          child: CircularProgressIndicator(color: const Color(0xFF4CAF50)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: Stack(
        children: [
          RotationTransition(
            turns: _rotationAnimation,
            child: Transform.translate(
              offset: const Offset(-80, -80),
              child: Container(
                width: 520,
                height: 520,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.green.shade300.withOpacity(0.35),
                      const Color(0xFFE8F5E9),
                    ],
                    radius: 0.6,
                  ),
                ),
              ),
            ),
          ),
          ..._particles.map((p) {
            final left = (p.dx * size.width).clamp(-60.0, size.width + 60.0);
            final top = (p.dy * size.height).clamp(-120.0, size.height + 120.0);
            return Positioned(
              left: left,
              top: top,
              child: Opacity(
                opacity: p.opacity,
                child: Transform.rotate(
                  angle: p.angle,
                  child: Icon(
                    p.icon,
                    size: p.size,
                    color: p.color.withOpacity(0.9),
                  ),
                ),
              ),
            );
          }).toList(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      _buildUserCard(),
                      const SizedBox(height: 20),
                      _buildProgressCard(),
                      const SizedBox(height: 24),
                      _buildLeaderboardSection(),
                      const SizedBox(height: 24),
                      _buildBadgesSection(),
                      const SizedBox(height: 24),
                      _buildActionButtons(),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back, color: Colors.green.shade700, size: 25),
        ),
        const SizedBox(width: 5),
        const Expanded(
          child: Text(
            'Gamification & Leaderboard',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.yellow.shade400, Colors.orange.shade300],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.amber.withOpacity(0.6), blurRadius: 10),
            ],
          ),
          child: const Icon(Icons.emoji_events, color: Colors.white, size: 28),
        ),
      ],
    );
  }

  Widget _buildUserCard() {
    String currentTier = _controller.getCurrentTier(
      _currentUser?.ecoPoints ?? 0,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _frostedBox(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 30,
                  backgroundImage:
                      _currentUser?.profilePic != null
                          ? NetworkImage(_currentUser!.profilePic!)
                          : const NetworkImage(
                            'https://i.pravatar.cc/150?img=3',
                          ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentUser?.fullName ??
                          widget.usernamemodelObj?.username ??
                          'User',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        currentTier,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF2196F3)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.6),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '${_currentUser?.ecoPoints ?? 0}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Eco Points',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _frostedBox() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.8)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
      boxShadow: [
        BoxShadow(
          color: Colors.green.withOpacity(0.3),
          blurRadius: 30,
          offset: const Offset(0, 15),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.2),
          blurRadius: 2,
          offset: const Offset(-2, -2),
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    double progress = _tierInfo['progress'] ?? 0.0;
    String nextTier = _tierInfo['nextTier'] ?? 'Next Level';
    int currentPoints = _tierInfo['currentPoints'] ?? 0;
    int nextTierPoints = _tierInfo['nextTierPoints'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _frostedBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress to $nextTier',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 1200),
                tween: Tween<double>(begin: 0.0, end: progress),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.6),
                            blurRadius: 8,
                            offset: const Offset(2, 0),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$currentPoints / $nextTierPoints',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF66BB6A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.leaderboard,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Leaderboard',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildPodium(),
        const SizedBox(height: 16),
        if (_citizensAroundUser.isNotEmpty) ...[
          const Text(
            'Your Position',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(height: 10),
          ..._citizensAroundUser.map((citizen) {
            bool isCurrentUser =
                citizen.email == widget.usernamemodelObj?.email;
            return _buildLeaderboardItem(
              citizen.rank ?? 0,
              citizen.fullName ?? 'Unknown',
              '${citizen.ecoPoints ?? 0} pts',
              isCurrentUser,
              citizen.profilePic,
            );
          }).toList(),
        ],
      ],
    );
  }

  Widget _buildPodium() {
    if (_topThreeCitizens.length < 3) {
      return const Center(child: Text('Not enough data for podium'));
    }

    return SizedBox(
      height: 215,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildPodiumPlace(
            2,
            _topThreeCitizens[1].fullName ?? 'User',
            '${_topThreeCitizens[1].ecoPoints ?? 0} pts',
            100,
            Colors.grey.shade400,
            _topThreeCitizens[1].profilePic,
          ),
          _buildPodiumPlace(
            1,
            _topThreeCitizens[0].fullName ?? 'User',
            '${_topThreeCitizens[0].ecoPoints ?? 0} pts',
            130,
            const Color(0xFFFFD700),
            _topThreeCitizens[0].profilePic,
          ),
          _buildPodiumPlace(
            3,
            _topThreeCitizens[2].fullName ?? 'User',
            '${_topThreeCitizens[2].ecoPoints ?? 0} pts',
            80,
            const Color(0xFFCD7F32),
            _topThreeCitizens[2].profilePic,
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumPlace(
    int rank,
    String name,
    String points,
    double height,
    Color color,
    String? profilePic,
  ) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color,
            child: Text(
              '$rank',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            points,
            style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withOpacity(0.8), color],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardItem(
    int rank,
    String name,
    String points,
    bool isUser,
    String? profilePic,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:
              isUser
                  ? [
                    const Color(0xFFC8E6C9).withOpacity(0.95),
                    const Color(0xFFA5D6A7).withOpacity(0.9),
                  ]
                  : [
                    Colors.white.withOpacity(0.95),
                    Colors.white.withOpacity(0.9),
                  ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isUser ? const Color(0xFF66BB6A) : Colors.white.withOpacity(0.6),
          width: isUser ? 1.8 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color:
                isUser
                    ? Colors.green.withOpacity(0.16)
                    : Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFF66BB6A) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.grey.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 18,
            backgroundImage:
                profilePic != null
                    ? NetworkImage(profilePic)
                    : NetworkImage(
                      'https://i.pravatar.cc/150?img=${rank + 15}',
                    ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isUser ? const Color(0xFF2E7D32) : Colors.black87,
                fontSize: 15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            points,
            style: TextStyle(
              color: isUser ? const Color(0xFF2E7D32) : Colors.grey.shade600,
              fontWeight: isUser ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isUser) const SizedBox(width: 8),
          if (isUser)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF66BB6A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'You',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB74D),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.military_tech,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Your Badges',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children:
              _userBadges.map((b) {
                return _buildBadge(
                  _getIconData(b['icon'] as String),
                  b['label'] as String,
                  _getColorFromString(b['color'] as String),
                  b['earned'] as bool,
                  b,
                );
              }).toList(),
        ),
      ],
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'recycling':
        return Icons.recycling;
      case 'water_drop':
        return Icons.water_drop;
      case 'energy_savings_leaf':
        return Icons.energy_savings_leaf;
      case 'emoji_events':
        return Icons.emoji_events;
      case 'star':
        return Icons.star;
      case 'workspace_premium':
        return Icons.workspace_premium;
      default:
        return Icons.eco;
    }
  }

  Color _getColorFromString(String colorName) {
    switch (colorName) {
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'lightBlue':
        return Colors.lightBlue;
      case 'teal':
        return Colors.teal;
      case 'orange':
        return Colors.orange;
      case 'amber':
        return Colors.amber;
      default:
        return Colors.green;
    }
  }

  Widget _buildBadge(
    IconData icon,
    String label,
    Color color,
    bool earned,
    Map<String, dynamic> badgeData,
  ) {
    final isRevealed = _badgeRevealed[label] ?? false;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: GestureDetector(
        onTap:
            earned
                ? () {
                  if (!isRevealed) {
                    _openBadgeScratchCard(badgeData);
                  }
                }
                : null,
        child: Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors:
                      earned
                          ? [
                            Colors.white.withOpacity(0.95),
                            Colors.white.withOpacity(0.75),
                          ]
                          : [
                            Colors.grey.shade200.withOpacity(0.7),
                            Colors.grey.shade300.withOpacity(0.7),
                          ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      earned
                          ? color.withOpacity(0.5)
                          : Colors.grey.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        earned
                            ? color.withOpacity(0.3)
                            : Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          earned
                              ? color.withOpacity(0.2)
                              : Colors.grey.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child:
                        icon == Icons.recycling
                            ? RotationTransition(
                              turns: _badgeRotationController,
                              child: Icon(
                                icon,
                                color: earned ? color : Colors.grey,
                                size: 24,
                              ),
                            )
                            : Icon(
                              icon,
                              color: earned ? color : Colors.grey,
                              size: 24,
                            ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: earned ? Colors.black87 : Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            if (earned && !isRevealed)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.card_giftcard,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            if (isRevealed)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        _buildGlossyButton(
          'View My Progress',
          const Color(0xFF66BB6A),
          Icons.trending_up,
        ),
        const SizedBox(height: 12),
        _buildGlossyButton(
          'How to Earn Points?',
          const Color(0xFFF0F0F0),
          Icons.help_outline,
          textColor: const Color(0xFF2E7D32),
        ),
      ],
    );
  }

  Widget _buildGlossyButton(
    String text,
    Color color,
    IconData icon, {
    Color textColor = Colors.white,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.95),
            color.withOpacity(0.85),
            color.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (text == 'How to Earn Points?') {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => EcoPointsScreen(
                        usernamemodelObj: widget.usernamemodelObj, // ✅ Added
                      ),
                ),
              );
            } else if (text == 'View My Progress') {
              // ✅ Check if email exists before navigating
              if (widget.usernamemodelObj?.email == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('User email not found. Please login again.'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => EcoProgressScreen(
                        usernamemodelObj: widget.usernamemodelObj, // ✅ Added
                      ),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor),
              const SizedBox(width: 12),
              Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeScratchCardDialog extends StatefulWidget {
  final Map<String, dynamic> badge;
  final VoidCallback onRevealed;

  const _BadgeScratchCardDialog({
    required this.badge,
    required this.onRevealed,
  });

  @override
  State<_BadgeScratchCardDialog> createState() =>
      _BadgeScratchCardDialogState();
}

class _BadgeScratchCardDialogState extends State<_BadgeScratchCardDialog> {
  bool _revealed = false;

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'recycling':
        return Icons.recycling;
      case 'water_drop':
        return Icons.water_drop;
      case 'energy_savings_leaf':
        return Icons.energy_savings_leaf;
      case 'emoji_events':
        return Icons.emoji_events;
      case 'star':
        return Icons.star;
      case 'workspace_premium':
        return Icons.workspace_premium;
      default:
        return Icons.eco;
    }
  }

  Color _getColorFromString(String colorName) {
    switch (colorName) {
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'lightBlue':
        return Colors.lightBlue;
      case 'teal':
        return Colors.teal;
      case 'orange':
        return Colors.orange;
      case 'amber':
        return Colors.amber;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badge = widget.badge;
    final color = _getColorFromString(badge['color'] as String);
    final icon = _getIconData(badge['icon'] as String);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0D0D), Color(0xFF1A1A1A)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    badge['label'] as String,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              "🎁 Scratch & Win!",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Scratcher(
              brushSize: 45,
              threshold: 60,
              color: Colors.grey.shade400,
              onChange: (value) {
                if (value >= 60 && !_revealed) {
                  setState(() => _revealed = true);
                  widget.onRevealed();
                }
              },
              child: Container(
                height: 230,
                width: 320,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.9), color],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      badge['message'] as String,
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Icon(icon, size: 48, color: Colors.white.withOpacity(0.9)),
                    const SizedBox(height: 10),
                    Text(
                      badge['reward'] as String,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedOpacity(
              opacity: _revealed ? 1 : 0,
              duration: const Duration(milliseconds: 800),
              child:
                  _revealed
                      ? ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 8,
                        ),
                        icon: const Icon(
                          Icons.card_giftcard,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Claim Reward",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "🎊 ${badge['reward']} added to your wallet!",
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        },
                      )
                      : const SizedBox(height: 52),
            ),
          ],
        ),
      ),
    );
  }
}

class _Particle {
  double dx;
  double dy;
  double size;
  double speed;
  double rotationSpeed;
  double angle;
  double opacity;
  double age;
  IconData icon;
  Color color;

  _Particle({
    required this.dx,
    required this.dy,
    required this.size,
    required this.speed,
    required this.rotationSpeed,
    required this.angle,
    required this.opacity,
    required this.age,
    required this.icon,
    required this.color,
  });

  factory _Particle.random(math.Random rnd) {
    final icons = [
      Icons.eco,
      Icons.park,
      Icons.grass,
      Icons.emoji_events,
      Icons.local_florist,
    ];
    final colors = [
      Colors.green.shade300,
      Colors.lightGreen.shade400,
      Colors.teal.shade300,
      Colors.lime.shade400,
    ];

    return _Particle(
      dx: rnd.nextDouble(),
      dy: 0.6 + rnd.nextDouble() * 0.6,
      size: 8 + rnd.nextDouble() * 22,
      speed: 0.002 + rnd.nextDouble() * 0.007,
      rotationSpeed: -0.03 + rnd.nextDouble() * 0.06,
      angle: rnd.nextDouble() * math.pi * 2,
      opacity: 0.2 + rnd.nextDouble() * 0.7,
      age: rnd.nextDouble() * 10.0,
      icon: icons[rnd.nextInt(icons.length)],
      color: colors[rnd.nextInt(colors.length)],
    );
  }
}
