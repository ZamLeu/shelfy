import 'package:flutter/material.dart';

import 'package:shelfy/src/theme/app_colors.dart';

/// Five tappable stars with half-step precision (tap the left or right half of
/// a star). Unfilled stars sit as soft grey ghosts; the gold fill springs into
/// place whenever the rating moves, and the star under the finger gives a
/// quick tactile pop.
class StarRatingInput extends StatefulWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<StarRatingInput> createState() => _StarRatingInputState();
}

class _StarRatingInputState extends State<StarRatingInput> {
  static const double _slot = 26;
  static const double _size = 22;

  /// Star currently under the finger, for the tactile scale pop.
  int? _hotStar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < 5; i++) _star(i),
      ],
    );
  }

  Widget _star(int index) {
    final double rating = widget.value.clamp(0.0, 5.0);
    final double fill = (rating - index).clamp(0.0, 1.0);
    return GestureDetector(
      key: Key('rating-star-$index'),
      behavior: HitTestBehavior.opaque,
      onTapDown: (TapDownDetails details) {
        setState(() => _hotStar = index);
        final bool leftHalf = details.localPosition.dx < _slot / 2;
        final double next = index + 1 - (leftHalf ? 0.5 : 0);
        widget.onChanged(next.clamp(1.0, 5.0));
      },
      onTapUp: (_) => setState(() => _hotStar = null),
      onTapCancel: () => setState(() => _hotStar = null),
      child: SizedBox(
        width: _slot,
        height: _slot,
        child: AnimatedScale(
          scale: _hotStar == index ? 1.18 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: Center(
            child: SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                children: <Widget>[
                  Icon(
                    Icons.star_rounded,
                    size: _size,
                    color: AppColors.ink.withValues(alpha: 0.2),
                  ),
                  ClipRect(
                    clipBehavior: Clip.hardEdge,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: fill),
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double animated, Widget? child) =>
                              Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: animated,
                        heightFactor: 1,
                        child: child,
                      ),
                      child: Icon(
                        Icons.star_rounded,
                        size: _size,
                        color: AppColors.gilt,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.star_border_rounded,
                    size: _size,
                    color: AppColors.ink.withValues(alpha: 0.35),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}