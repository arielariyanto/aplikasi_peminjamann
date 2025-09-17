import 'package:flutter/material.dart';
// import 'package:aplikasi_peminjamann/screen/home_screens.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "title": "PAP\nPeminjaman Alat Pembelajaran",
      "desc": "",
      "image": "assets/images/logo.png", // ganti sesuai gambar kamu
    },
    {
      "title": "",
      "desc":
          "Aplikasi peminjaman alat sekolah yang praktis, cepat, dan terorganisir.\n"
              "Mulai pinjam alat seperti laptop, proyektor, dan lainnya langsung dari HP-mu!",
      "image": "assets/images/onboarding1.png",
    },
    {
      "title": "Pinjam Alat Sekolah Tanpa Ribet",
      "desc":
          "Laptop, proyektor, kabel HDMI, dan alat lainnya bisa kamu pinjam lewat aplikasi hanya dalam beberapa klik.",
      "image": "assets/images/onboarding2.png",
    },
  ];

  void _nextPage() {
    if (_currentPage < _onboardingData.length - 1) {
      _controller.nextPage(
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _controller.previousPage(
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
        },
        itemCount: _onboardingData.length,
        itemBuilder: (context, index) {
          final data = _onboardingData[index];
          return Container(
            color: Colors.purple,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(data["image"]!, height: 250),
                const SizedBox(height: 30),
                Text(
                  data["title"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
                const SizedBox(height: 15),
                Text(
                  data["desc"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _onboardingData.length,
                    (dotIndex) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: _currentPage == dotIndex ? 12 : 8,
                      height: _currentPage == dotIndex ? 12 : 8,
                      decoration: BoxDecoration(
                        color: _currentPage == dotIndex
                            ? Colors.white
                            : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentPage != 0)
                      ElevatedButton(
                        onPressed: _prevPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        child: const Text("Kembali"),
                      ),
                    ElevatedButton(
                      onPressed: () {
                        if (_currentPage == _onboardingData.length - 1) {
                          // TODO: pindah ke halaman login/home
                          Navigator.pushReplacementNamed(context, "/dashboard");
                        } else {
                          _nextPage();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text(_currentPage ==
                              _onboardingData.length - 1
                          ? "Mulai"
                          : "Selanjutnya"),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
