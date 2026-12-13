import 'package:flutter/material.dart';

import 'tokens.dart';

export 'tokens.dart';

ThemeData buildAppTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSize.radius - 2),
    borderSide: BorderSide.none,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'SUIT',
    scaffoldBackgroundColor: AppColors.ground,
    colorScheme: const ColorScheme.light(
      primary: AppColors.ink,
      onPrimary: AppColors.onInk,
      surface: AppColors.ground,
      onSurface: AppColors.ink,
      error: AppColors.danger,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.ink,
      selectionColor: Color(0x332B4BFF),
      selectionHandleColor: AppColors.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.field,
      hintStyle: AppText.body.copyWith(color: AppColors.sub),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.ink, width: 2),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.ground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSize.radius * 2),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: AppText.body.copyWith(
        color: AppColors.onInk,
        fontFamily: 'SUIT',
      ),
      // 먹색 바탕 위 옅은 파랑 글자.
      actionTextColor: AppColors.tint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSize.radius),
      ),
    ),
  );
}
