import 'package:flutter/material.dart';
import 'dart:math';
import '../controller/ecoprogress_controller.dart';
import '../model/usernamemodel.dart';
import '../controller/gamification_controller.dart';

// --- Data Model for the Chart ---
class ChartDataPoint {
  final String xLabel;
  final double yValue;
  ChartDataPoint({required this.xLabel, required this.yValue});
}

// --- The Main Screen Widget ---
class EcoProgressScreen extends StatefulWidget {
  final Usernamemodel? usernamemodelObj; // ✅ Should be here

  const EcoProgressScreen({
    super.key,
    this.usernamemodelObj, // ✅ Should be here
  });

  @override
  State<EcoProgressScreen> createState() => _EcoProgressScreenState();
}

class _EcoProgressScreenState extends State<EcoProgressScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final EcoProgressController _progressController = EcoProgressController();
  final GamificationController _gamificationController =
      GamificationController();

  bool _isLoading = true;
  Map<String, dynamic>? _userData;
  List<ChartDataPoint> _chartData = [];
  String _currentTier = 'Eco Beginner';
  Map<String, dynamic> _tierInfo = {};

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _controller.forward();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (widget.usernamemodelObj?.email == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userData = await _progressController.getUserProgressData(
        widget.usernamemodelObj!.email!,
      );

      if (userData != null) {
        final chartDataMaps = _progressController.getWeeklyChartData(
          userData['weeklyPoints'],
        );

        final chartData =
            chartDataMaps.map((map) {
              return ChartDataPoint(
                xLabel: map['xLabel'] as String,
                yValue: map['yValue'] as double,
              );
            }).toList();

        final tierInfo = _gamificationController.getNextTierInfo(
          userData['ecoPoints'] ?? 0,
        );

        setState(() {
          _userData = userData;
          _chartData = chartData;
          _currentTier = _gamificationController.getCurrentTier(
            userData['ecoPoints'] ?? 0,
          );
          _tierInfo = tierInfo;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Error loading user data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimatedCard({required Widget child, required int delay}) {
    final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval((delay * 0.15), 1.0, curve: Curves.easeOutCubic),
      ),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFE8F5E9),
        body: Center(
          child: CircularProgressIndicator(color: const Color(0xFF4CAF50)),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          const BubbleBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: true,
                centerTitle: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black54),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: const Text(
                  'My Eco Progress 🌍',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAnimatedCard(
                          child: _buildProfileCard(),
                          delay: 0,
                        ),
                        const SizedBox(height: 20),
                        _buildAnimatedCard(
                          child: _buildPointsGrowthCard(),
                          delay: 1,
                        ),
                        const SizedBox(height: 20),
                        _buildAnimatedCard(
                          child: _buildAchievementsCard(),
                          delay: 2,
                        ),
                        const SizedBox(height: 20),
                        _buildAnimatedCard(
                          child: _buildPointsSummaryCard(),
                          delay: 3,
                        ),
                        const SizedBox(height: 20),
                        _buildAnimatedCard(
                          child: _buildMilestonesCard(),
                          delay: 4,
                        ),
                        const SizedBox(height: 20),
                        _buildAnimatedCard(
                          child: _buildNavigationButtons(),
                          delay: 5,
                        ),
                        const SizedBox(height: 20),
                        _buildAnimatedCard(child: _buildFooterText(), delay: 6),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlossyCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
      ),
      child: child,
    );
  }

  Widget _buildProfileCard() {
    int totalPoints = _userData?['ecoPoints'] ?? 0;
    int nextTierPoints = _tierInfo['nextTierPoints'] ?? 100;
    double progress = _tierInfo['progress'] ?? 0.0;

    return _buildGlossyCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundImage:
                _userData?['profilePic'] != null
                    ? NetworkImage(_userData!['profilePic'])
                    : const NetworkImage('https://i.pravatar.cc/150?img=3'),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userData?['fullName'] ??
                      widget.usernamemodelObj?.username ??
                      'User',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$_currentTier ⚔️',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$totalPoints Points',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: progress),
                          duration: const Duration(milliseconds: 1200),
                          curve: Curves.easeInOutCubic,
                          builder:
                              (context, value, child) =>
                                  LinearProgressIndicator(
                                    value: value,
                                    minHeight: 10,
                                    backgroundColor: Colors.grey[300],
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Colors.green,
                                        ),
                                  ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$totalPoints / $nextTierPoints',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsGrowthCard() {
    return _buildGlossyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Eco Points Growth',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child:
                _chartData.isNotEmpty
                    ? AnimatedLineChart(data: _chartData)
                    : const Center(child: Text('No data available')),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsCard() {
    final achievements = _progressController.getAchievements(
      _userData?['achievements'],
    );

    return _buildGlossyCard(
      padding: const EdgeInsets.only(top: 20, bottom: 20, left: 0, right: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'Your Achievements 🏆',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child:
                achievements.isEmpty
                    ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text(
                          'Complete actions to earn achievements!',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                    : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      itemCount: achievements.length,
                      separatorBuilder:
                          (context, index) => const SizedBox(width: 15),
                      itemBuilder: (context, index) {
                        final achievement = achievements[index];
                        return _buildAchievementItem(
                          icon: _getIconData(achievement['icon']),
                          title: achievement['title'],
                          subtitle: achievement['subtitle'],
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'shield_outlined':
        return Icons.shield_outlined;
      case 'delete_sweep_outlined':
        return Icons.delete_sweep_outlined;
      case 'water_drop_outlined':
        return Icons.water_drop_outlined;
      case 'timelapse':
        return Icons.timelapse;
      default:
        return Icons.eco;
    }
  }

  Widget _buildAchievementItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.green.withOpacity(0.1),
            child: Icon(icon, color: Colors.green, size: 30),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPointsSummaryCard() {
    final breakdown = _userData?['pointsBreakdown'] as Map<String, dynamic>?;
    int complaints = breakdown?['complaints'] ?? 0;
    int cleanups = breakdown?['cleanupActions'] ?? 0;
    int shares = breakdown?['shareAwareness'] ?? 0;
    int footprint = breakdown?['reduceFootprint'] ?? 0;
    int total = _progressController.calculateMonthlyTotal(breakdown);

    return _buildGlossyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Points Summary',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          _buildPointRow('Filed Complaints', '+$complaints pts'),
          _buildPointRow('Cleanup Actions', '+$cleanups pts'),
          _buildPointRow('Shared Eco Posts', '+$shares pts'),
          _buildPointRow('Reduced Footprint', '+$footprint pts'),
          const Divider(height: 20),
          _buildPointRow('Total This Month ⏳', '$total Points', isTotal: true),
        ],
      ),
    );
  }

  Widget _buildPointRow(String title, String points, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            points,
            style: TextStyle(
              fontSize: 15,
              color: isTotal ? Colors.black : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestonesCard() {
    final milestones = _progressController.getUpcomingMilestones(
      _userData?['ecoPoints'] ?? 0,
      _userData?['achievements'],
    );

    return _buildGlossyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upcoming Milestones 🎯',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          ...milestones.map((milestone) {
            return _buildMilestoneItem(
              icon: _getMilestoneIcon(milestone['icon']),
              title: milestone['title'],
              points: milestone['points'],
              isBadge: milestone['isBadge'],
            );
          }).toList(),
          if (milestones.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'You\'ve completed all current milestones! 🎉',
                style: TextStyle(color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }

  IconData _getMilestoneIcon(String iconName) {
    switch (iconName) {
      case 'campaign':
        return Icons.campaign;
      case 'eco_rounded':
        return Icons.eco_rounded;
      case 'star':
        return Icons.star;
      default:
        return Icons.flag;
    }
  }

  Widget _buildMilestoneItem({
    required IconData icon,
    required String title,
    required String points,
    bool isBadge = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              isBadge
                  ? Colors.amber.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: Icon(
                icon,
                color: isBadge ? Colors.amber[700] : Colors.grey[600],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    points,
                    style: TextStyle(
                      color: isBadge ? Colors.amber[800] : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Column(
      children: [
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Back to Leaderboard'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF388E3C),
            minimumSize: const Size(double.infinity, 50),
            side: const BorderSide(color: Color(0xFF388E3C), width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterText() {
    return const Center(
      child: Text(
        'Every step counts 🌍 — Keep building a greener tomorrow!',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey, fontSize: 14),
      ),
    );
  }
}

// --- Animated Chart ---
class AnimatedLineChart extends StatefulWidget {
  final List<ChartDataPoint> data;
  const AnimatedLineChart({super.key, required this.data});

  @override
  _AnimatedLineChartState createState() => _AnimatedLineChartState();
}

class _AnimatedLineChartState extends State<AnimatedLineChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(Offset tapPosition, Size size) {
    const double tapRadius = 20.0;
    const double leftPadding = 30.0;
    const double topPadding = 10.0;
    const double bottomPadding = 30.0;
    const double maxYValue = 100.0; // Changed from 250 to 100

    final double drawableWidth = size.width - leftPadding;
    final double drawableHeight = size.height - topPadding - bottomPadding;

    int closestIndex = -1;
    double minDistance = double.infinity;

    for (int i = 0; i < widget.data.length; i++) {
      final point = widget.data[i];
      final x = leftPadding + (drawableWidth * (i / (widget.data.length - 1)));
      final y =
          topPadding +
          drawableHeight -
          (point.yValue / maxYValue * drawableHeight);
      final pointOffset = Offset(x, y);

      final distance = (tapPosition - pointOffset).distance;

      if (distance < tapRadius && distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }

    if (_selectedIndex != closestIndex) {
      setState(() {
        _selectedIndex = closestIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTapDown:
              (details) =>
                  _handleTap(details.localPosition, constraints.biggest),
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                painter: LineChartPainter(
                  dataPoints: widget.data,
                  progress: _animation.value,
                  selectedIndex: _selectedIndex,
                ),
                size: Size.infinite,
              );
            },
          ),
        );
      },
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<ChartDataPoint> dataPoints;
  final double progress;
  final int selectedIndex;

  LineChartPainter({
    required this.dataPoints,
    required this.progress,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint =
        Paint()
          ..color = Colors.green
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    final pointPaint = Paint()..color = Colors.green;
    final selectedPointPaint = Paint()..color = Colors.green.shade700;
    final selectedHaloPaint = Paint()..color = Colors.green.withOpacity(0.3);
    final gridPaint =
        Paint()
          ..color = Colors.grey.withOpacity(0.2)
          ..strokeWidth = 1;

    const double leftPadding = 30.0;
    const double topPadding = 10.0;
    const double bottomPadding = 30.0;
    const double maxYValue = 100.0; // Changed from 250 to 100

    final double drawableWidth = size.width - leftPadding;
    final double drawableHeight = size.height - topPadding - bottomPadding;

    // Updated Y-axis labels for lower values
    final yLabels = [25.0, 50.0, 75.0, 100.0];
    for (var labelValue in yLabels) {
      final y =
          topPadding +
          drawableHeight -
          (labelValue / maxYValue * drawableHeight);

      canvas.drawLine(Offset(leftPadding, y), Offset(size.width, y), gridPaint);

      final yLabelSpan = TextSpan(
        text: '${labelValue.toInt()}',
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      );
      final yLabelPainter = TextPainter(
        text: yLabelSpan,
        textDirection: TextDirection.ltr,
      );
      yLabelPainter.layout();
      yLabelPainter.paint(canvas, Offset(0, y - yLabelPainter.height / 2));
    }

    final path = Path();
    for (int i = 0; i < dataPoints.length; i++) {
      final x = leftPadding + (drawableWidth * (i / (dataPoints.length - 1)));
      final y =
          topPadding +
          drawableHeight -
          (dataPoints[i].yValue / maxYValue * drawableHeight);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final pathMetrics = path.computeMetrics();
    final metric = pathMetrics.first;
    final animatedPath = metric.extractPath(0.0, metric.length * progress);
    canvas.drawPath(animatedPath, linePaint);

    final double pointInterval = 1.0 / (dataPoints.length - 1);
    for (int i = 0; i < dataPoints.length; i++) {
      final dataPoint = dataPoints[i];
      final x = leftPadding + (drawableWidth * (i / (dataPoints.length - 1)));
      final y =
          topPadding +
          drawableHeight -
          (dataPoint.yValue / maxYValue * drawableHeight);

      final xLabelSpan = TextSpan(
        text: dataPoint.xLabel,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      );
      final xLabelPainter = TextPainter(
        text: xLabelSpan,
        textDirection: TextDirection.ltr,
      );
      xLabelPainter.layout();
      xLabelPainter.paint(
        canvas,
        Offset(x - xLabelPainter.width / 2, size.height - xLabelPainter.height),
      );

      if (progress > (i * pointInterval)) {
        if (i == selectedIndex) {
          canvas.drawCircle(Offset(x, y), 12, selectedHaloPaint);
          canvas.drawCircle(Offset(x, y), 7, selectedPointPaint);
        } else {
          canvas.drawCircle(Offset(x, y), 5, pointPaint);
        }

        final textSpan = TextSpan(
          text: '${dataPoint.yValue.toInt()} pts',
          style: TextStyle(
            color: i == selectedIndex ? Colors.black : Colors.grey[700],
            fontSize: 12,
            fontWeight:
                i == selectedIndex ? FontWeight.bold : FontWeight.normal,
          ),
        );
        final textPainter = TextPainter(
          text: textSpan,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();

        double labelX;
        if (i == 0) {
          labelX = x;
        } else if (i == dataPoints.length - 1) {
          labelX = x - textPainter.width;
        } else {
          labelX = x - textPainter.width / 2;
        }

        textPainter.paint(canvas, Offset(labelX, y - 20));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// --- Bubble Animation Background ---
class BubbleBackground extends StatefulWidget {
  const BubbleBackground({super.key});
  @override
  State<BubbleBackground> createState() => _BubbleBackgroundState();
}

class _BubbleBackgroundState extends State<BubbleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Bubble> bubbles;
  final int numberOfBubbles = 30;
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    bubbles = List.generate(numberOfBubbles, (index) {
      return Bubble(
        color: const Color.fromARGB(
          255,
          185,
          199,
          186,
        ).withOpacity(random.nextDouble() * 0.2 + 0.05),
        size: random.nextDouble() * 40 + 20,
        position: const Offset(-1, -1),
        speed: random.nextDouble() * 1.5 + 0.5,
      );
    });
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..addListener(() {
      updateBubblePositions();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initializeBubbles();
      _controller.repeat();
    });
  }

  void initializeBubbles() {
    if (!mounted) return;
    final Size size = context.size!;
    for (var bubble in bubbles) {
      bubble.position = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
    }
  }

  void updateBubblePositions() {
    if (!mounted) return;
    final Size size = context.size!;
    setState(() {
      for (var bubble in bubbles) {
        bubble.position = Offset(
          bubble.position.dx,
          bubble.position.dy - bubble.speed,
        );
        if (bubble.position.dy < -bubble.size) {
          bubble.position = Offset(
            random.nextDouble() * size.width,
            size.height + bubble.size,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BubblePainter(bubbles: bubbles),
      child: Container(),
    );
  }
}

class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  BubblePainter({required this.bubbles});

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      final paint = Paint()..color = bubble.color;
      canvas.drawCircle(bubble.position, bubble.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Bubble {
  Color color;
  double size;
  Offset position;
  double speed;

  Bubble({
    required this.color,
    required this.size,
    required this.position,
    required this.speed,
  });
}
