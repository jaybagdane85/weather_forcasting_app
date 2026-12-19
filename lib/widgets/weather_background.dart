import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';

class WeatherBackground extends StatelessWidget {
  const WeatherBackground({
    super.key,
    required this.child,
    this.night = false,
    this.conditionId = 800,
  });
  final Widget child;
  final bool night;
  final int conditionId;

  @override
  Widget build(BuildContext context) {
    final colors = night
        ? const [AppColors.nightTop, AppColors.nightBottom]
        : conditionId >= 200 && conditionId < 300
        ? const [Color(0xFF252B53), Color(0xFF454E7A)]
        : conditionId >= 300 && conditionId < 600
        ? const [Color(0xFF244868), Color(0xFF477895)]
        : conditionId >= 600 && conditionId < 700
        ? const [Color(0xFF527D9D), Color(0xFF8DB6D0)]
        : conditionId >= 700 && conditionId < 800
        ? const [Color(0xFF455C7A), Color(0xFF7489A3)]
        : conditionId == 800
        ? const [Color(0xFF174B83), Color(0xFF287CA8)]
        : const [Color(0xFF315D8A), Color(0xFF568FAD)];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -80,
            top: 80,
            child: _orb(230, Colors.white.withValues(alpha: .08)),
          ),
          Positioned(
            left: -100,
            bottom: 140,
            child: _orb(250, Colors.white.withValues(alpha: .07)),
          ),
          child,
        ],
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
