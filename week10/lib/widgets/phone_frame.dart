import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 넓은 창(Chrome)에서는 가운데에 폰 크기로, 좁은 창에서는 꽉 채워 보여 준다.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double _width = 390;
  static const double _height = 844;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= 520) return child;

    final height = (media.size.height - 32).clamp(480.0, _height).toDouble();
    return ColoredBox(
      color: AppColors.outside,
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            width: _width,
            height: height,
            child: MediaQuery(
              data: media.copyWith(size: Size(_width, height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
