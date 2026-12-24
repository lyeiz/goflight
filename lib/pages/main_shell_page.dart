import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_page.dart';
import 'menu_page.dart';
import 'search_page.dart';

/// Main Navigation Shell sesuai Figma bottom navigation bar:
/// Kiri = Home, Tengah = Floating Blue Paper-Plane FAB (Search Flight), Kanan = Menu/Profil (Sliders icon)
class MainShellPage extends StatefulWidget {
  final int initialIndex;

  const MainShellPage({super.key, this.initialIndex = 0});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SearchPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onProfileTap: () => setState(() => _currentIndex = 1),
      ),
      const MenuPage(),
    ];

    return Scaffold(
      extendBody: false,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        width: 58,
        height: 58,
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.fabBlue,
          boxShadow: [
            BoxShadow(
              color: AppColors.fabBlue.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _openSearch,
            child: const Center(
              child: Icon(
                Icons.near_me_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _currentIndex == 0 ? const Color(0xFFD9D9D9) : Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade400, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                // Left: Home icon
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _currentIndex = 0),
                    child: Center(
                      child: Icon(
                        Icons.home_rounded,
                        size: 36,
                        color: _currentIndex == 0
                            ? AppColors.ctaBlue
                            : const Color(0xFF111111),
                      ),
                    ),
                  ),
                ),
                // Spacer for center floating paper-plane FAB
                const SizedBox(width: 72),
                // Right: Sliders / Menu icon (sesuai Tampilan Icon Garis 3)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _currentIndex = 1),
                    child: Center(
                      child: Icon(
                        Icons.tune_rounded,
                        size: 34,
                        color: _currentIndex == 1
                            ? AppColors.ctaBlue
                            : const Color(0xFF111111),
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
}
