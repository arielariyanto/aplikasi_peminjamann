import 'package:flutter/material.dart';
import 'dart:math';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _controller = PageController();
  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "PAP\nPeminjaman Alat Pembelajaran",
      "subtitle": "Platform Digital untuk Sekolah Modern",
      "desc": "Transformasi sistem peminjaman alat pembelajaran menjadi pengalaman digital yang efisien dan menyenangkan",
      "image": "assets/images/logo.png",
      "primaryColor": Color(0xFF7C3AED),
      "secondaryColor": Color(0xFF8B5CF6),
      "gradient": [
        Color(0xFF7C3AED),
        Color(0xFF6D28D9),
        Color(0xFF5B21B6),
      ],
      "icon": Icons.school_outlined,
      "features": ["Digital", "Efisien", "Modern"],
      "particles": 25,
    },
    {
      "title": "Solusi Peminjaman\nModern",
      "subtitle": "Semua dalam Genggaman",
      "desc": "Aplikasi peminjaman alat sekolah yang praktis, cepat, dan terorganisir. Mulai pinjam alat seperti laptop, proyektor, dan lainnya langsung dari HP-mu!",
      "image": "assets/images/onboarding1.png",
      "primaryColor": Color(0xFF059669),
      "secondaryColor": Color(0xFF10B981),
      "gradient": [
        Color(0xFF059669),
        Color(0xFF047857),
        Color(0xFF065F46),
      ],
      "icon": Icons.phone_iphone_outlined,
      "features": ["Praktis", "Cepat", "Terorganisir"],
      "particles": 30,
    },
    {
      "title": "Pinjam Alat\nTanpa Ribet",
      "subtitle": "Hanya Beberapa Klik",
      "desc": "Laptop, proyektor, kabel HDMI, dan alat lainnya bisa kamu pinjam lewat aplikasi hanya dalam beberapa klik. Proses yang sederhana dan intuitif.",
      "image": "assets/images/onboarding2.png",
      "primaryColor": Color(0xFFDC2626),
      "secondaryColor": Color(0xFFEF4444),
      "gradient": [
        Color(0xFFDC2626),
        Color(0xFFB91C1C),
        Color(0xFF991B1B),
      ],
      "icon": Icons.laptop_mac_outlined,
      "features": ["Sederhana", "Intuitif", "Mudah"],
      "particles": 28,
    },
  ];

  int _currentPage = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _pulseAnimation;

  // Animasi untuk floating elements
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  // Animasi untuk staggered features
  late AnimationController _staggerController;
  late List<Animation<double>> _featureAnimations = [];

  @override
  void initState() {
    super.initState();
    
    // Main animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.3, 1.0, curve: Curves.easeInOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0.0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _rotateAnimation = Tween<double>(
      begin: -0.1,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _pulseAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.05), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 1.05, end: 1.0), weight: 1),
    ]).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Floating animation
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    // Staggered features animation
    _staggerController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    // Initialize feature animations
    for (int i = 0; i < 3; i++) {
      _featureAnimations.add(
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(i * 0.2, 1.0, curve: Curves.easeOutBack),
          ),
        ),
      );
    }

    _animationController.forward().then((_) {
      _staggerController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _floatController.dispose();
    _staggerController.dispose();
    _controller.dispose();
    super.dispose();
  }

  // Handle back button press
  Future<bool> _onWillPop() async {
    if (_currentPage > 0) {
      _prevPage();
      return false;
    } else {
      return true;
    }
  }

  void _nextPage() {
    if (_currentPage < _onboardingData.length - 1) {
      _resetAnimations();
      _controller.nextPage(
        duration: Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
      ).then((_) {
        _startAnimations();
      });
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _resetAnimations();
      _controller.previousPage(
        duration: Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
      ).then((_) {
        _startAnimations();
      });
    }
  }

  void _skipToEnd() {
    _resetAnimations();
    _controller.animateToPage(
      _onboardingData.length - 1,
      duration: Duration(milliseconds: 1200),
      curve: Curves.easeInOutCubic,
    ).then((_) {
      _startAnimations();
    });
  }

  void _goToPage(int page) {
    _resetAnimations();
    _controller.animateToPage(
      page,
      duration: Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    ).then((_) {
      _startAnimations();
    });
  }

  void _resetAnimations() {
    _animationController.reset();
    _staggerController.reset();
  }

  void _startAnimations() {
    _animationController.forward().then((_) {
      _staggerController.forward();
    });
  }

  Widget _buildParticles(int count, Color color) {
    return IgnorePointer(
      child: Container(
        width: double.infinity,
        height: double.infinity,
        child: CustomPaint(
          painter: ParticlePainter(
            count: count,
            color: color.withOpacity(0.3),
            currentPage: _currentPage,
            floatAnimation: _floatAnimation,
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 1500),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _onboardingData[_currentPage]["gradient"],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          _buildParticles(
            _onboardingData[_currentPage]["particles"],
            _onboardingData[_currentPage]["secondaryColor"],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 20,
      left: 20,
      right: 20,
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Button
            if (_currentPage > 0)
              ScaleTransition(
                scale: _scaleAnimation,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _prevPage,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(Icons.arrow_back_ios_rounded, 
                          color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ),

            if (_currentPage == 0) SizedBox(width: 52),

            // Logo App
            ScaleTransition(
              scale: _pulseAnimation,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _goToPage(0),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.school, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "PAP",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Progress Indicator & Skip
            FadeTransition(
              opacity: _fadeAnimation,
              child: Row(
                children: [
                  // Progress Text
                  AnimatedOpacity(
                    opacity: _currentPage < _onboardingData.length - 1 ? 1.0 : 0.0,
                    duration: Duration(milliseconds: 300),
                    child: Text(
                      "${_currentPage + 1}/${_onboardingData.length}",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),

                  // Skip Button
                  if (_currentPage < _onboardingData.length - 1)
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _skipToEnd,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                "Skip",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.fast_forward, size: 16, color: Colors.white),
                            ],
                          ),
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

  Widget _buildImageWithDecoration(Map<String, dynamic> data) {
    return SlideTransition(
      position: _slideAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: RotationTransition(
          turns: _rotateAnimation,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Animated Orbital System
              ScaleTransition(
                scale: _pulseAnimation,
                child: _buildOrbitalSystem(data['secondaryColor']),
              ),

              // Main Image Container with bounce
              ScaleTransition(
                scale: _bounceAnimation,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: data['primaryColor'].withOpacity(0.4),
                        blurRadius: 30,
                        offset: Offset(0, 15),
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withOpacity(0.8),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.asset(
                      data["image"]!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // Floating Icon Badge with float animation
              Positioned(
                top: 20,
                right: 20,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(0, -0.5),
                    end: Offset.zero,
                  ).animate(_animationController),
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            data['primaryColor'],
                            data['secondaryColor'],
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: data['primaryColor'].withOpacity(0.5),
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        data["icon"]!,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTags(Map<String, dynamic> data) {
    return SlideTransition(
      position: _slideAnimation,
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: List.generate(
          data['features'].length,
          (index) => ScaleTransition(
            scale: _featureAnimations[index],
            child: FadeTransition(
              opacity: _featureAnimations[index],
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0.0, 0.5),
                  end: Offset.zero,
                ).animate(_featureAnimations[index]),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                    border: Border.all(
                      color: data['primaryColor'].withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: data['primaryColor'],
                          size: 16,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        data['features'][index],
                        style: TextStyle(
                          color: data['primaryColor'],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrbitalSystem(Color color) {
    return SizedBox(
      width: 320,
      height: 320,
      child: CustomPaint(
        painter: OrbitalPainter(
          color: color.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildContent(Map<String, dynamic> data) {
    return SlideTransition(
      position: _slideAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 24),
            padding: EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 30,
                  offset: Offset(0, 20),
                  spreadRadius: 2,
                ),
              ],
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title with character animation
                if (data["title"].isNotEmpty)
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0.0, 0.3),
                      end: Offset.zero,
                    ).animate(_animationController),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Text(
                            data["title"]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              height: 1.2,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),

                // Subtitle
                if (data["subtitle"].isNotEmpty)
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      children: [
                        Text(
                          data["subtitle"]!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: data['primaryColor'],
                            height: 1.3,
                          ),
                        ),
                        SizedBox(height: 16),
                      ],
                    ),
                  ),

                // Description with staggered animation
                if (data["desc"].isNotEmpty)
                  FadeTransition(
                    opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _animationController,
                        curve: Interval(0.6, 1.0),
                      ),
                    ),
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0.0, 0.2),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _animationController,
                          curve: Interval(0.6, 1.0),
                        ),
                      ),
                      child: Text(
                        data["desc"]!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          height: 1.6,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIndicators() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              _onboardingData.length,
              (index) => MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _goToPage(index),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 400),
                    margin: EdgeInsets.symmetric(horizontal: 6),
                    width: _currentPage == index ? 32 : 12,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index 
                          ? Colors.white 
                          : Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: _currentPage == index
                          ? [
                              BoxShadow(
                                color: _onboardingData[_currentPage]['primaryColor']
                                    .withOpacity(0.5),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0.0, 0.5),
          end: Offset.zero,
        ).animate(_animationController),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: ScaleTransition(
                  scale: _bounceAnimation,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        if (_currentPage == _onboardingData.length - 1) {
                          // Add exit animation before navigation
                          _animationController.reverse().then((_) {
                            Navigator.pushReplacementNamed(context, "/signIn");
                          });
                        } else {
                          _nextPage();
                        }
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        padding: EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              Colors.white.withOpacity(0.9),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: _onboardingData[_currentPage]['primaryColor']
                                  .withOpacity(0.4),
                              blurRadius: 20,
                              offset: Offset(0, 10),
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _onboardingData.length - 1
                                  ? "Mulai Sekarang"
                                  : "Lanjutkan",
                              style: TextStyle(
                                color: _onboardingData[_currentPage]['primaryColor'],
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(width: 8),
                            if (_currentPage < _onboardingData.length - 1)
                              ScaleTransition(
                                scale: _pulseAnimation,
                                child: Icon(Icons.arrow_forward_ios_rounded,
                                    size: 18, 
                                    color: _onboardingData[_currentPage]['primaryColor']),
                              ),
                            if (_currentPage == _onboardingData.length - 1)
                              ScaleTransition(
                                scale: _pulseAnimation,
                                child: Icon(Icons.rocket_launch_rounded,
                                    size: 18, 
                                    color: _onboardingData[_currentPage]['primaryColor']),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Stack(
          children: [
            _buildBackground(),
            
            _buildAppBar(),
            
            Column(
              children: [
                Expanded(
                  flex: 7,
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                        _resetAnimations();
                        _startAnimations();
                      });
                    },
                    itemCount: _onboardingData.length,
                    itemBuilder: (context, index) {
                      final data = _onboardingData[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Spacer(flex: 2),
                          
                          Column(
                            children: [
                              _buildImageWithDecoration(data),
                              SizedBox(height: 20),
                              _buildFeatureTags(data),
                            ],
                          ),
                          
                          Spacer(flex: 1),
                          
                          _buildContent(data),
                          
                          Spacer(flex: 1),
                        ],
                      );
                    },
                  ),
                ),
                
                Container(
                  padding: EdgeInsets.only(
                    bottom: 40 + MediaQuery.of(context).padding.bottom,
                    left: 20,
                    right: 20,
                  ),
                  child: Column(
                    children: [
                      _buildIndicators(),
                      
                      SizedBox(height: 28),
                      
                      _buildNavigationButtons(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Particle Painter with floating animation
class ParticlePainter extends CustomPainter {
  final int count;
  final Color color;
  final int currentPage;
  final Animation<double> floatAnimation;
  final Random random = Random();

  ParticlePainter({
    required this.count,
    required this.color,
    required this.currentPage,
    required this.floatAnimation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (int i = 0; i < count; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final x = baseX + floatAnimation.value * 2;
      final y = baseY + floatAnimation.value * 1.5;
      final radius = random.nextDouble() * 4 + 1;
      final opacity = random.nextDouble() * 0.6 + 0.2;

      paint.color = color.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Enhanced Orbital Painter with animation
class OrbitalPainter extends CustomPainter {
  final Color color;

  OrbitalPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);

    // Draw orbital circles
    for (int i = 1; i <= 3; i++) {
      final radius = (size.width / 2) * (i / 3);
      canvas.drawCircle(center, radius, paint);
    }

    // Draw connecting lines
    for (int i = 0; i < 8; i++) {
      final angle = (2 * pi / 8) * i;
      final x = center.dx + cos(angle) * (size.width / 2);
      final y = center.dy + sin(angle) * (size.width / 2);
      canvas.drawLine(center, Offset(x, y), paint);
    }

    // Draw dots on orbitals
    final dotPaint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    for (int i = 1; i <= 3; i++) {
      final radius = (size.width / 2) * (i / 3);
      final dotAngle = (2 * pi / 6) * (DateTime.now().millisecond / 1000) * i;
      final dotX = center.dx + cos(dotAngle) * radius;
      final dotY = center.dy + sin(dotAngle) * radius;
      
      canvas.drawCircle(Offset(dotX, dotY), 4.0, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}