import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.hairline),
          ),
          child: const Icon(
            Icons.savings_outlined,
            size: 42,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          AppConstants.appDescription,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.body, height: 1.4),
        ),
      ],
    );
  }
}
