import 'package:ecotrack/view/userhome_screen.dart';
import 'package:flutter/material.dart';

import '../model/usernamemodel.dart';

class EcoPointsScreen extends StatefulWidget {
   Usernamemodel? usernamemodelObj;
   EcoPointsScreen({super.key, this.usernamemodelObj});

  @override
  State<EcoPointsScreen> createState() => _EcoPointsScreenState(usernamemodelObj);
}

class _EcoPointsScreenState extends State<EcoPointsScreen>
    with TickerProviderStateMixin {
   Usernamemodel? usernamemodelObj;
  _EcoPointsScreenState(this.usernamemodelObj);
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _bounceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _bounceAnimation;

  int? expandedFaqIndex;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    _fadeController.forward();
    _slideController.forward();
    _bounceController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildEcoPointsCard(),
                    const SizedBox(height: 20),
                    _buildHowToEarnSection(),
                    //const SizedBox(height: 20),
                    // _buildLevelsAndBadges(),
                    const SizedBox(height: 20),
                    _buildFaqSection(),
                    const SizedBox(height: 20),
                    _buildViewLeaderboardButton(),
                    const SizedBox(height: 12),
                    //_buildViewMoreTipsButton(),
                    const SizedBox(height: 12),
                    _buildBackToDashboardButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF2E7D32)),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Eco Points & FAQs',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: const [
                    Text(
                      'Learn how to become an ',
                      style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                    ),
                    Text(
                      'Eco Hero',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF00BCD4),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text('🌱', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEcoPointsCard() {
    return ScaleTransition(
      scale: _bounceAnimation,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFE8F5E9),
              const Color(0xFFC8E6C9).withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.4),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your Current Eco Points',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF424242),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  '230',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                SizedBox(width: 8),
                Text('🌿', style: TextStyle(fontSize: 24)),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Expires: December 31, 2025',
              style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF4CAF50).withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.star, color: Color(0xFF4CAF50), size: 16),
                  SizedBox(width: 4),
                  Text(
                    '50 pts away from Gold (Hybrid Badges) ✨',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.w600,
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

  Widget _buildHowToEarnSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb_outline, color: Color(0xFF2E7D32), size: 20),
              SizedBox(width: 8),
              Text(
                'How to Earn Eco Points',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              SizedBox(width: 4),
              Text('💡', style: TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildEarnCard(
                  'File Complent',
                  '+10',
                  Colors.green,
                  Icons.directions_car,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildEarnCard(
                  'Cleanup Action',
                  '+20',
                  Colors.blue,
                  Icons.cleaning_services,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildEarnCard(
                  'Share Awareness',
                  '+5',
                  Colors.purple,
                  Icons.share,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildEarnCard(
                  'Reduce Footprint',
                  '+15',
                  Colors.orange,
                  Icons.park,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarnCard(
    String title,
    String points,
    Color color,
    IconData icon,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF424242),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            points,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildLevelsAndBadges() {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.05),
  //           blurRadius: 10,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: const [
  //             Icon(Icons.emoji_events, color: Color(0xFF2E7D32), size: 20),
  //             SizedBox(width: 8),
  //             Text(
  //               'Eco Levels & Badges',
  //               style: TextStyle(
  //                 fontSize: 16,
  //                 fontWeight: FontWeight.bold,
  //                 color: Color(0xFF2E7D32),
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 16),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceAround,
  //           children: [
  //             _buildBadge('Eco Starter', '0-50 pts', Colors.green, '🌱'),
  //             _buildBadge('Green Guardian', '51-150 pts', Colors.blue, '🛡️'),
  //             _buildBadge('Earth Warrior', '200+ pts', Colors.orange, '⚔️'),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildBadge(String title, String range, Color color, String emoji) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withOpacity(0.6)]),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 30)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Color(0xFF424242),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          range,
          style: const TextStyle(fontSize: 10, color: Color(0xFF757575)),
        ),
      ],
    );
  }

  Widget _buildFaqSection() {
    final faqs = [
      {
        'question': 'How can I earn Eco Points?',
        'answer':
            'Earn points by completing actions, completing cleanup trips, and reduce your carbon footprint by each action.',
      },
      {
        'question': 'What can I do with Eco Points?',
        'answer': 'Redeem your points for Eco rewards and exclusive discounts.',
      },
      {
        'question': 'Do points expire?',
        'answer': 'Yes, your points stay linked to your account for one year.',
      },
      {
        'question': 'How is the Eco Level calculated?',
        'answer':
            'Based on your points earned. Reach milestones to unlock new Eco tiers, like Bronze, Silver and Gold.',
      },
      {
        'question': 'How do I improve my score faster?',
        'answer':
            'Participate in community challenges, reduce daily footprint, and engage with the app frequently.',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.help_outline, color: Color(0xFF2E7D32), size: 20),
              SizedBox(width: 8),
              Text(
                'FAQs',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              SizedBox(width: 4),
              Text('❓', style: TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(faqs.length, (index) {
            return _buildFaqItem(
              faqs[index]['question']!,
              faqs[index]['answer']!,
              index,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer, int index) {
    bool isExpanded = expandedFaqIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isExpanded ? const Color(0xFFF1F8F4) : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              isExpanded
                  ? const Color(0xFF4CAF50).withOpacity(0.3)
                  : Colors.grey[200]!,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                expandedFaqIndex = isExpanded ? null : index;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            isExpanded
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFF424242),
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF2E7D32),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                answer,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF616161),
                  height: 1.5,
                ),
              ),
            ),
            crossFadeState:
                isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildViewLeaderboardButton() {
    return _buildGlossyButton(
      'View Leaderboard',
      Icons.leaderboard,
      const Color(0xFF4CAF50),
      () {
        Navigator.of(context).pop();
      },
    );
  }

  // Widget _buildViewMoreTipsButton() {
  //   return _buildGlossyButton(
  //     'View More Tips',
  //     Icons.tips_and_updates,
  //     const Color(0xFF66BB6A),
  //     () {},
  //     isOutlined: true,
  //   );
  // }

  Widget _buildBackToDashboardButton() {
    return _buildGlossyButton(
      'Back to Dashboard',
      Icons.arrow_back,
      const Color(0xFF81C784),
      () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) {
              return UserhomeScreen(usernamemodelObj: usernamemodelObj,);
            },
          ),
          (route) => false,
        );
      },
      isOutlined: true,
    );
  }

  Widget _buildGlossyButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isOutlined = false,
  }) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient:
            isOutlined
                ? null
                : LinearGradient(colors: [color, color.withOpacity(0.8)]),
        color: isOutlined ? Colors.white : null,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: isOutlined ? 2 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: isOutlined ? color : Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isOutlined ? color : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
