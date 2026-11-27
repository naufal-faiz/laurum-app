import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:laurum/core/theme/app_colors.dart';
import 'package:laurum/core/theme/app_radius.dart';
import 'package:laurum/core/theme/app_spacing.dart';
import 'package:laurum/shared/widgets/atoms/app_text.dart';

/// Digit boxes of the OTP frame. Display only: the field underneath owns the
/// text and focus, so this widget never blocks taps.
class AppCodeBoxes extends StatelessWidget {
  const AppCodeBoxes({required this.code, super.key, this.boxes = 6});

  final String code;
  final int boxes;

  @override
  Widget build(BuildContext context) {
    final count = math.max(boxes, code.length);
    final active = math.min(code.length, count - 1);
    return Row(
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xsmall),
          Expanded(
            child: Container(
              height: 58,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxsmall,
                vertical: AppSpacing.small,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.action,
                border: Border.all(
                  color: index == active ? AppColors.primary : AppColors.borderStrong,
                  width: index == active ? 1.5 : 1,
                ),
              ),
              child: Center(
                child: FittedBox(
                  child: AppText(
                    index < code.length ? code[index] : '',
                    variant: AppTextVariant.titleSub,
                    color: AppColors.primaryInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
