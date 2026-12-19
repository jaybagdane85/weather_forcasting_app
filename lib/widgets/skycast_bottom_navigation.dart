import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';

class SkyCastBottomNavigation extends StatelessWidget {
  const SkyCastBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.savedCount = 0,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final int savedCount;

  static const _items = [
    _NavigationItem('Home', Icons.home_outlined, Icons.home_rounded),
    _NavigationItem(
      'Forecast',
      Icons.wb_sunny_outlined,
      Icons.wb_sunny_rounded,
    ),
    _NavigationItem(
      'Saved',
      Icons.bookmark_border_rounded,
      Icons.bookmark_rounded,
    ),
    _NavigationItem(
      'Settings',
      Icons.settings_outlined,
      Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(27),
          border: Border.all(
            color: dark
                ? Colors.white.withValues(alpha: .09)
                : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: dark ? .28 : .10),
              blurRadius: 28,
              spreadRadius: 1,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final selected = selectedIndex == index;
            return Expanded(
              child: Semantics(
                button: true,
                selected: selected,
                label: item.label,
                child: InkWell(
                  borderRadius: BorderRadius.circular(21),
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    height: 62,
                    decoration: BoxDecoration(
                      gradient: selected
                          ? const LinearGradient(
                              colors: [AppColors.blue, Color(0xFF4B9BEA)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              selected ? item.selectedIcon : item.icon,
                              size: 21,
                              color: selected
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface
                                        .withValues(alpha: .58),
                            ),
                            if (index == 2 && savedCount > 0)
                              Positioned(
                                right: -9,
                                top: -6,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 15,
                                    minHeight: 15,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? Colors.white
                                        : AppColors.blue,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.blue
                                          : surface,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      savedCount > 9 ? '9+' : '$savedCount',
                                      style: TextStyle(
                                        color: selected
                                            ? AppColors.blue
                                            : Colors.white,
                                        fontSize: 8,
                                        height: 1.2,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: .60),
                            fontSize: 10,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavigationItem {
  const _NavigationItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
