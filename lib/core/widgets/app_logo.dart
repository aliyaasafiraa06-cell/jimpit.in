import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double height;
  final bool showWordmark;
  final MainAxisSize mainAxisSize;

  const AppLogo({
    super.key,
    this.height = 44,
    this.showWordmark = true,
    this.mainAxisSize = MainAxisSize.min,
  });

  const AppLogo.mark({super.key, this.height = 44})
      : showWordmark = false,
        mainAxisSize = MainAxisSize.min;

  @override
  Widget build(BuildContext context) {
    if (showWordmark) {
      return Image.asset(
        AppConstants.logoFullAsset,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _FallbackLogo(height: height),
      );
    }

    return Image.asset(
      AppConstants.logoMarkAsset,
      width: height,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _FallbackMark(size: height),
    );
  }
}

class BrandedAppBarTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const BrandedAppBarTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppLogo.mark(height: 32),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 1),
                Text(
                  subtitle!,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class AppPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final Widget? trailing;

  const AppPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: icon == null
                ? const Padding(
                    padding: EdgeInsets.all(5),
                    child: AppLogo.mark(),
                  )
                : Icon(icon, color: AppColors.primary, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.45,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class AppBottomNav extends StatelessWidget {
  final String role;
  final String active;
  final VoidCallback? onDashboard;
  final VoidCallback? onJimpitan;
  final VoidCallback? onKas;
  final VoidCallback? onWarga;
  final VoidCallback? onRiwayat;
  final VoidCallback? onQrSaya;
  final VoidCallback? onProfil;

  const AppBottomNav({
    super.key,
    required this.role,
    required this.active,
    this.onDashboard,
    this.onJimpitan,
    this.onKas,
    this.onWarga,
    this.onRiwayat,
    this.onQrSaya,
    this.onProfil,
  });

  bool get _isWarga => role == AppConstants.roleWarga;

  @override
  Widget build(BuildContext context) {
    final items = _isWarga
        ? [
            _NavItem('beranda', 'Beranda', Icons.home_rounded, onDashboard),
            _NavItem('riwayat', 'Riwayat', Icons.history_rounded, onRiwayat),
            _NavItem('qr', 'QR Saya', Icons.qr_code_2_rounded, onQrSaya),
            _NavItem('profil', 'Profil', Icons.person_rounded, onProfil),
          ]
        : [
            _NavItem('beranda', 'Beranda', Icons.home_rounded, onDashboard),
            _NavItem('jimpitan', 'Jimpitan', Icons.qr_code_scanner_rounded, onJimpitan),
            _NavItem('kas', 'Kas', Icons.receipt_long_rounded, onKas),
            _NavItem('warga', 'Warga', Icons.groups_rounded, onWarga),
          ];

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: Container(
        height: 72,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface.withOpacity(0.96),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withOpacity(0.16),
              blurRadius: 34,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          children: items.map((item) {
            final selected = active == item.id;
            return Expanded(
              child: InkWell(
                onTap: selected ? null : item.onTap,
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 21,
                        color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final String id;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  _NavItem(this.id, this.label, this.icon, this.onTap);
}

class _FallbackLogo extends StatelessWidget {
  final double height;

  const _FallbackLogo({required this.height});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FallbackMark(size: height),
        SizedBox(width: height * 0.22),
        Text(
          AppConstants.appName,
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: height * 0.62,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.7,
          ),
        ),
      ],
    );
  }
}

class _FallbackMark extends StatelessWidget {
  final double size;

  const _FallbackMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.18),
            blurRadius: size * 0.22,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'ji',
          style: TextStyle(
            color: AppColors.onPrimary,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
      ),
    );
  }
}
