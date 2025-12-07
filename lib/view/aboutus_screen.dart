import 'package:flutter/material.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({super.key});

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            pinned: true,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black54),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'About Us',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 20),
                  _buildAboutProjectCard(),
                  const SizedBox(height: 20),

                  _buildOurGuideCard(),
                  const SizedBox(height: 20),
                  _buildOurTeamCard(),
                  const SizedBox(height: 20),
                  _buildFooterCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlossyCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFFFFF),
            const Color(0xFFF8FBF8).withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.7),
            blurRadius: 10,
            offset: const Offset(-5, -5),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 0.5),
      ),
      child: child,
    );
  }

  Widget _buildHeaderCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildGlossyCard(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF4CAF50).withOpacity(0.15),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(Icons.eco, color: Color(0xFF388E3C), size: 55),
            ),
            const SizedBox(height: 18),
            const Text(
              'EcoTrack AI',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Empowering a Sustainable Future with Smart Technology 🌍',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutProjectCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildGlossyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.green[700], size: 24),
                const SizedBox(width: 10),
                Text(
                  'About the Project',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'EcoTrack AI is an eco-technology initiative designed to help citizens monitor, report, and reduce environmental pollution. The app integrates AI, Firebase, and real-time data to build cleaner, greener cities.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 22,
              runSpacing: 20,
              children: [
                _buildTechIcon(
                  icon: Icons.code,
                  color: Colors.orange,
                  label: 'Java',
                ),
                _buildTechIcon(
                  icon: Icons.phone_android,
                  color: Colors.blue,
                  label: 'Flutter',
                ),
                _buildTechIcon(
                  icon: Icons.local_fire_department,
                  color: Colors.amber,
                  label: 'Firebase',
                ),
                _buildTechIcon(
                  icon: Icons.psychology,
                  color: Colors.purple,
                  label: 'AI',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechIcon({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color, size: 30),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      ],
    );
  }

  Widget _buildOurTeamCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildGlossyCard(
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.group_outlined, color: Colors.green[700], size: 24),
                const SizedBox(width: 10),
                Text(
                  'Our Team',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 20,
              mainAxisSpacing: 25,
              childAspectRatio: 0.85,
              children: [
                _buildTeamMember(
                  name: 'Kunal Adhal',
                  role: 'Project Lead',
                  imagePath: 'assets/images/kunal_Adhal.jpg',
                ),
                _buildTeamMember(
                  name: 'Aniket Pawar',
                  role: 'Backend Developer',
                  imagePath: 'assets/images/Aniket_Pawar.png',
                ),
                _buildTeamMember(
                  name: 'Aditya Khedkar',
                  role: 'AI Engineer',
                  imagePath: 'assets/images/Aditya_Khedkar.jpg',
                ),
                _buildTeamMember(
                  name: 'Aditya Salunke',
                  role: 'UI/UX Developer',
                  imagePath: 'assets/images/Aditya_salunke.jpg',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamMember({
    required String name,
    required String role,
    required String imagePath,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 45,
          backgroundColor: Colors.grey[300],
          child: ClipOval(
            child: Image.asset(
              imagePath,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.person, size: 45, color: Colors.grey);
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 4),
        Text(
          role,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.green[600], fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildOurGuideCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildGlossyCard(
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: Colors.green[700], size: 24),
                const SizedBox(width: 10),
                Text(
                  'Our Guide',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.grey[300],
              child: ClipOval(
                child: Image.asset(
                  'assets/images/Shashi_sir.jpg',
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.person,
                      size: 55,
                      color: Colors.grey,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Mr. Shashi Bagal',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 4),
            Text(
              'Project Guide',
              style: TextStyle(
                color: Colors.green[600],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Under the valuable guidance of Mr. Shashi Bagal from Core2Web, this project was shaped with real-world insights and professional mentorship.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[700],
                height: 1.5,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 20),
            const Icon(Icons.code_sharp, color: Color(0xFF388E3C), size: 35),
            const SizedBox(height: 10),
            const Text(
              'Core2Web',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              'A leading platform for mastering full-stack and app development',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: _buildGlossyCard(
        child: Column(
          children: [
            Text(
              '© 2025 EcoTrack AI | Built with ❤ by Team EcoTrack',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSocialIcon(
                  icon: Icons.email_rounded,
                  color: const Color(0xFF0077B5),
                ),
                const SizedBox(width: 16),
                _buildSocialIcon(
                  icon: Icons.code,
                  color: const Color(0xFF333333),
                ),
                const SizedBox(width: 16),
                _buildSocialIcon(
                  icon: Icons.camera_alt,
                  color: const Color(0xFFE4405F),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
              label: const Text('Back to Dashboard'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFF388E3C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                elevation: 8,
                shadowColor: Colors.green.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialIcon({required IconData icon, required Color color}) {
    return CircleAvatar(
      radius: 26,
      backgroundColor: color,
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}
