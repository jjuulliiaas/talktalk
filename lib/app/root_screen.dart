import 'package:flutter/cupertino.dart';
import 'package:talktalk/core/theme/app_colors.dart';
import 'package:talktalk/core/theme/app_radii.dart';
import 'package:talktalk/core/theme/app_spacing.dart';
import 'package:talktalk/features/games/presentation/screens/games_screen.dart';
import 'package:talktalk/features/practice/presentation/screens/practice_screen.dart';
import 'package:talktalk/features/settings/presentation/screens/settings_screen.dart';
import 'package:talktalk/features/vocabulary/presentation/screens/vocabulary_screen.dart';

const Color _kActiveTabColor = AppColors.tiffanyBlueShadow;
const Color _kInactiveTabColor = AppColors.textSecondary;
const double _kTabBarHeight = 58;
const double _kIconSize = 24;

enum _Tab {
  vocabulary('Vocabulary', CupertinoIcons.book, CupertinoIcons.book_fill),
  practice('Practice', CupertinoIcons.sparkles, CupertinoIcons.sparkles),
  games(
    'Games',
    CupertinoIcons.gamecontroller,
    CupertinoIcons.game_controller_solid,
  ),
  settings(
    'Settings',
    CupertinoIcons.slider_horizontal_3,
    CupertinoIcons.slider_horizontal_3,
  );

  const _Tab(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        backgroundColor: AppColors.background,
        activeColor: _kActiveTabColor,
        inactiveColor: _kInactiveTabColor,
        border: const Border(top: BorderSide(color: AppColors.borderLight)),
        iconSize: _kIconSize,
        height: _kTabBarHeight,
        items: [
          for (final tab in _Tab.values)
            BottomNavigationBarItem(
              icon: Icon(tab.icon),
              activeIcon: _TabPill(tab.activeIcon),
              label: tab.label,
            ),
        ],
      ),
      tabBuilder: (BuildContext context, int index) => CupertinoTabView(
        builder: (_) => switch (_Tab.values[index]) {
          _Tab.vocabulary => const VocabularyScreen(),
          _Tab.practice => const PracticeScreen(),
          _Tab.games => const GamesScreen(),
          _Tab.settings => const SettingsScreen(),
        },
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.tiffanyBlueSoft,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Icon(icon),
    );
  }
}
