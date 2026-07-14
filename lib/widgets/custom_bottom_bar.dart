import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_theme.dart';

class CustomBottomBar extends StatefulWidget {
  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTabChanged,
  });

  final int currentIndex;
  final Function(int index) onTabChanged;

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar>
    with TickerProviderStateMixin {
  late AnimationController _animationController;

  static const List<_TabItem> _tabs = [
    _TabItem(icon: Icons.track_changes, label: 'Tracker'),
    _TabItem(icon: Icons.bar_chart_rounded, label: 'Stats'),
    _TabItem(icon: Icons.calendar_month_rounded, label: 'Calendar'),
    _TabItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.bottomCenter,
      children: [
        // Bottom bar shape
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final curveValue = CurvedAnimation(
              parent: _animationController,
              curve: Curves.fastOutSlowIn,
            ).value;
            return PhysicalShape(
              color: AppTheme.cardBackground,
              elevation: 16.0,
              shadowColor: Colors.black.withValues(alpha: 0.5),
              clipper: _BottomBarClipper(radius: curveValue * 38.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 62,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 8, right: 8, top: 4),
                      child: Row(
                        children: [
                          _buildTabIcon(0),
                          _buildTabIcon(1),
                          SizedBox(width: curveValue * 64.0),
                          _buildTabIcon(2),
                          _buildTabIcon(3),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom),
                ],
              ),
            );
          },
        ),
        // Center floating button
        Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: SizedBox(
            width: 76,
            height: 100,
            child: Container(
              alignment: Alignment.topCenter,
              color: Colors.transparent,
              child: SizedBox(
                width: 60,
                height: 60,
                child: ScaleTransition(
                  alignment: Alignment.center,
                  scale: CurvedAnimation(
                    parent: _animationController,
                    curve: Curves.fastOutSlowIn,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppTheme.accentPrimary,
                          AppTheme.accentSecondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentPrimary.withValues(alpha: 0.4),
                          offset: const Offset(0, 8),
                          blurRadius: 16.0,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        splashColor: Colors.white.withValues(alpha: 0.1),
                        highlightColor: Colors.transparent,
                        customBorder: const CircleBorder(),
                        onTap: () {
                          // Center button action — reserved for future
                        },
                        child: const Icon(
                          Icons.add,
                          color: AppTheme.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabIcon(int index) {
    final isSelected = widget.currentIndex == index;
    final tab = _tabs[index];
    return Expanded(
      child: InkWell(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () => widget.onTabChanged(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                tab.icon,
                color: isSelected
                    ? AppTheme.accentSecondary
                    : AppTheme.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tab.label,
              style: TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppTheme.accentSecondary
                    : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}

/// Custom clipper that creates the notch in the center of the bottom bar.
class _BottomBarClipper extends CustomClipper<Path> {
  _BottomBarClipper({this.radius = 38.0});
  final double radius;

  @override
  Path getClip(Size size) {
    final path = Path();
    final double v = radius * 2;

    path.lineTo(0, 0);
    path.arcTo(
      Rect.fromLTWH(0, 0, radius, radius),
      _degToRad(180),
      _degToRad(90),
      false,
    );
    path.arcTo(
      Rect.fromLTWH(
        ((size.width / 2) - v / 2) - radius + v * 0.04,
        0,
        radius,
        radius,
      ),
      _degToRad(270),
      _degToRad(70),
      false,
    );
    path.arcTo(
      Rect.fromLTWH((size.width / 2) - v / 2, -v / 2, v, v),
      _degToRad(160),
      _degToRad(-140),
      false,
    );
    path.arcTo(
      Rect.fromLTWH(
        (size.width - ((size.width / 2) - v / 2)) - v * 0.04,
        0,
        radius,
        radius,
      ),
      _degToRad(200),
      _degToRad(70),
      false,
    );
    path.arcTo(
      Rect.fromLTWH(size.width - radius, 0, radius, radius),
      _degToRad(270),
      _degToRad(90),
      false,
    );
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_BottomBarClipper oldClipper) => true;

  double _degToRad(double degree) => (math.pi / 180) * degree;
}
