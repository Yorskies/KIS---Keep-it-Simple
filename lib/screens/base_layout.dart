import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../pages/tracker_page.dart';
import '../pages/placeholder_page.dart';
import '../widgets/custom_bottom_bar.dart';

class BaseLayout extends StatefulWidget {
  const BaseLayout({super.key});

  @override
  State<BaseLayout> createState() => _BaseLayoutState();
}

class _BaseLayoutState extends State<BaseLayout>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index == _currentIndex) return;
    _animationController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = index;
      });
      _animationController.forward();
    });
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return TrackerPage(animationController: _animationController);
      case 1:
        return const PlaceholderPage(
          title: 'Statistics',
          icon: Icons.bar_chart_rounded,
        );
      case 2:
        return const PlaceholderPage(
          title: 'Calendar',
          icon: Icons.calendar_month_rounded,
        );
      case 3:
        return const PlaceholderPage(
          title: 'Settings',
          icon: Icons.settings_rounded,
        );
      default:
        return TrackerPage(animationController: _animationController);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            _buildBody(),
            Column(
              children: [
                const Expanded(child: SizedBox()),
                CustomBottomBar(
                  currentIndex: _currentIndex,
                  onTabChanged: _onTabChanged,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
