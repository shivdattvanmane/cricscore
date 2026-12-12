/// CricScore Production — Main Navigation Screen
/// Bottom navigation with 3 tabs: Matches, Local Hub, Series.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/features/matches/international_matches_screen.dart';
import 'package:cricscore/features/local_match/local_hub_screen.dart';
import 'package:cricscore/features/series/series_list_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _selectedIndex;
  final PageController _pageController = PageController();

  final List<String> _tabTitles = ['Matches', 'Local Hub', 'Series'];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          InternationalMatchesScreen(),
          LocalHubScreen(),
          SeriesListScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.borderLight, width: 1),
          ),
          boxShadow: [AppTheme.cardShadow],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(3, (index) {
                final isSelected = _selectedIndex == index;
                final iconData = _getIconData(index);
                return GestureDetector(
                  onTap: () => _onTabTapped(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.surfaceContainer
                          : Colors.transparent,
                      borderRadius: AppDimensions.radiusMd,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          iconData,
                          color: isSelected
                              ? AppColors.cricketGreen
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(height: AppDimensions.xs),
                        Text(
                          _tabTitles[index],
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.cricketGreen
                                : AppColors.textSecondary,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 12,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconData(int index) {
    switch (index) {
      case 0:
        return _selectedIndex == 0
            ? Icons.sports_cricket
            : Icons.sports_cricket_outlined;
      case 1:
        return _selectedIndex == 1
            ? Icons.scoreboard
            : Icons.scoreboard_outlined;
      case 2:
        return _selectedIndex == 2
            ? Icons.emoji_events
            : Icons.emoji_events_outlined;
      default:
        return Icons.sports_cricket_outlined;
    }
  }
}
