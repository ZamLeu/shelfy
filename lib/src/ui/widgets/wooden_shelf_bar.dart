import 'package:flutter/material.dart';

import 'package:shelfy/src/theme/app_colors.dart';

/// The brief-pinned oak baseline — the shelf's physical "ground".
class WoodenShelfBar extends StatelessWidget {
  const WoodenShelfBar({super.key, this.thickness = 24});

  final double thickness;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: thickness,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[AppColors.oakLight, AppColors.oak],
        ),
        border: Border(
          top: BorderSide(color: AppColors.oakEdge, width: 2),
          bottom: BorderSide(color: Color(0x66121214), width: 1.5),
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 1,
              color: const Color(0x59FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}