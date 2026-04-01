import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// زر دائري رئيسي مع حلقات نبض عند التشغيل (عرض فقط — المرحلة 1).
class CoachPulseButton extends StatefulWidget {
  const CoachPulseButton({
    super.key,
    required this.isActive,
    required this.onToggle,
  });

  /// حالة تشغيل وهمية لإظهار الأنيميشن في المعاينة.
  final bool isActive;
  final VoidCallback onToggle;

  @override
  State<CoachPulseButton> createState() => _CoachPulseButtonState();
}

class _CoachPulseButtonState extends State<CoachPulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.isActive) {
      _pulse.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CoachPulseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _pulse.repeat();
    } else if (!widget.isActive && oldWidget.isActive) {
      _pulse.stop();
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.isActive) ...[
            _PulseRing(
              animation: _pulse,
              delay: 0,
              size: 200,
              opacity: 0.35,
            ),
            _PulseRing(
              animation: _pulse,
              delay: 0.35,
              size: 200,
              opacity: 0.22,
            ),
          ],
          Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onToggle,
              child: Ink(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.isActive
                        ? [
                            AppColors.gold,
                            AppColors.goldMuted,
                          ]
                        : [
                            AppColors.glassFill,
                            AppColors.backgroundElevated,
                          ],
                  ),
                  border: Border.all(
                    color: widget.isActive
                        ? AppColors.gold.withValues(alpha: 0.9)
                        : AppColors.glassBorder,
                    width: 1.5,
                  ),
                  boxShadow: widget.isActive
                      ? [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.35),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  widget.isActive ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  size: 52,
                  color: widget.isActive
                      ? AppColors.background
                      : AppColors.gold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  const _PulseRing({
    required this.animation,
    required this.delay,
    required this.size,
    required this.opacity,
  });

  final Animation<double> animation;
  final double delay;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = ((animation.value + delay) % 1.0);
        final scale = 0.75 + (t * 0.45);
        final o = (1 - t) * opacity;
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: o.clamp(0.0, 1.0),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.5),
                  width: 1.2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
