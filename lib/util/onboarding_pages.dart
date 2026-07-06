import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:todoapp/pages/home_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('has_seen_onboarding') ?? false);
  }

  static Future<void> markAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _indicatorController;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      icon: Icons.check_circle_outline_rounded,
      title: "Create Tasks",
      description: "Tap the + button to add anything you need to do. Simple, fast, no clutter.",
      accentColor: Colors.teal,
    ),
    OnboardingPageData(
      icon: Icons.swipe_left_rounded,
      title: "Swipe to Act",
      description: "Swipe right → Edit. Swipe left → Delete. Long press → Drag to reorder.",
      accentColor: Colors.teal,
    ),
    OnboardingPageData(
      icon: Icons.schedule_rounded,
      title: "Reminders & Tags",
      description: "Open 'Details' in editor to set Due Dates, Tags (Work/Personal), and get notified.",
      accentColor: Colors.teal,
    ),
    OnboardingPageData(
      icon: Icons.filter_list_rounded,
      title: "Focus Filter",
      description: "Long press the title 'TO DO' to filter: All, Active, Completed. Stay focused.",
      accentColor: Colors.teal,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _indicatorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _indicatorController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
    _indicatorController.forward(from: 0);
    HapticFeedback.selectionClick();
  }

  Future<void> _finishOnboarding() async {
    HapticFeedback.lightImpact();
    await OnboardingScreen.markAsSeen();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => HomePage(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[200],
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton(
                  onPressed: _finishOnboarding,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text("SKIP", style: GoogleFonts.pixelifySans(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                physics: const ClampingScrollPhysics(),
                itemCount: _pages.length,
                itemBuilder: (context, index) => _OnboardingPageWidget(
                  data: _pages[index],
                  isActive: index == _currentPage,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _indicatorController,
                    builder: (_, __) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (i) => _IndicatorDot(
                        isActive: i == _currentPage,
                        color: _pages[i].accentColor,
                        animation: _indicatorController,
                      )),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                          );
                        } else {
                          _finishOnboarding();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        shadowColor: Colors.teal.withOpacity(0.4),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1 ? "GET STARTED" : "NEXT",
                        style: GoogleFonts.pixelifySans(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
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
}

class OnboardingPageData {
  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  const OnboardingPageData({required this.icon, required this.title, required this.description, required this.accentColor});
}

class _OnboardingPageWidget extends StatelessWidget {
  final OnboardingPageData data;
  final bool isActive;
  const _OnboardingPageWidget({required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isActive ? 1.0 : 0.4,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      child: AnimatedScale(
        scale: isActive ? 1.0 : 0.95,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: data.accentColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: data.accentColor.withOpacity(0.3), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: data.accentColor.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Icon(data.icon, size: 70, color: data.accentColor),
              ),
              const SizedBox(height: 40),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.pixelifySans(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                data.description,
                textAlign: TextAlign.center,
                style: GoogleFonts.pixelifySans(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IndicatorDot extends StatelessWidget {
  final bool isActive;
  final Color color;
  final Animation<double> animation;
  const _IndicatorDot({required this.isActive, required this.color, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final double scale = isActive ? (1.0 + animation.value * 0.5) : 1.0;
        final double width = isActive ? 28.0 : 10.0;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: width,
          height: 10,
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: isActive ? color : Colors.grey[400],
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
