import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/helpers/currency_helper.dart';
import '../../../core/helpers/role_access_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/views/login_view.dart';
import '../../buku_kas/views/buku_kas_view.dart';
import '../../jimpitan/views/input_jimpitan_view.dart';
import '../../profile/views/profile_view.dart';
import '../../riwayat_jimpitan/views/riwayat_jimpitan_view.dart';
import '../../warga/views/warga_list_view.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_menu_card.dart';
import '../widgets/summary_card.dart';

class DashboardView extends StatefulWidget {
  final String role;

  const DashboardView({super.key, required this.role});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashboardController _controller = DashboardController();
  final AuthController _authController = AuthController();

  bool get _isWarga => RoleAccessHelper.isWarga(widget.role);

  @override
  void initState() {
    super.initState();
    _controller.loadDashboard();
    _controller.startRealtime();
  }

  @override
  void dispose() {
    _controller.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar dari Akun?'),
          content: const Text(
            'Anda akan keluar dari aplikasi dan kembali ke halaman login.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await _authController.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginView()),
      (route) => false,
    );
  }

  void _openBukuKas() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BukuKasView(role: widget.role)),
    );
  }

  void _openJimpitan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InputJimpitanView()),
    );
  }

  void _openRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RiwayatJimpitanView(role: widget.role)),
    );
  }

  void _openWargaOrQrSaya() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WargaListView(role: widget.role)),
    );
  }

  void _openProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileView()),
    );
  }

  Widget _buildHeader() {
    final title = _isWarga ? 'Halo, Warga' : 'Selamat pagi';
    final subtitle = _isWarga
        ? 'Akses riwayat pribadi, QR saya, dan kas RT/RW.'
        : '${RoleAccessHelper.roleLabel(widget.role)} · ${AppConstants.defaultWilayah}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.10),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              _isWarga
                  ? Icons.person_rounded
                  : Icons.admin_panel_settings_rounded,
              color: AppColors.onPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              RoleAccessHelper.roleLabel(widget.role),
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCashCard() {
    final summary = _controller.summary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.cashGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.27),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.20)),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.onPrimary,
                  size: 25,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Realtime',
                  style: TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Total Kas Lingkungan',
            style: TextStyle(
              color: Color(0xFFEFE3D5),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyHelper.rupiah(summary.totalKas),
            style: const TextStyle(
              color: AppColors.onPrimary,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.9,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isWarga
                ? 'Ringkasan kas RT/RW yang dapat dilihat warga.'
                : 'Update otomatis dari buku kas dan jimpitan harian.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContent() {
    if (_controller.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_controller.errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: AppColors.red, size: 32),
            const SizedBox(height: 12),
            Text(
              _controller.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.red, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _controller.refresh,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final summary = _controller.summary;

    return Column(
      children: [
        _buildTotalCashCard(),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Pemasukan',
                value: CurrencyHelper.rupiah(summary.totalPemasukan),
                icon: Icons.trending_up_rounded,
                valueColor: AppColors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Pengeluaran',
                value: CurrencyHelper.rupiah(summary.totalPengeluaran),
                icon: Icons.trending_down_rounded,
                valueColor: AppColors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Jimpitan Bulan Ini',
                value: CurrencyHelper.rupiah(summary.totalJimpitanBulanIni),
                icon: Icons.calendar_month_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Jimpitan Hari Ini',
                value: CurrencyHelper.rupiah(summary.totalJimpitanHariIni),
                icon: Icons.today_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMenus() {
    final items = <DashboardMenuCard>[];

    if (_isWarga) {
      items.addAll([
        DashboardMenuCard(
          title: 'Riwayat Saya',
          subtitle: 'Lihat status dan riwayat jimpitan pribadi.',
          icon: Icons.history_rounded,
          onTap: _openRiwayat,
        ),
        DashboardMenuCard(
          title: 'QR Saya',
          subtitle: 'Tampilkan QR pribadi untuk dipindai pengurus.',
          icon: Icons.qr_code_2_rounded,
          onTap: _openWargaOrQrSaya,
        ),
        DashboardMenuCard(
          title: 'Buku Kas',
          subtitle: 'Lihat ringkasan kas RT/RW yang diizinkan.',
          icon: Icons.receipt_long_rounded,
          onTap: _openBukuKas,
        ),
        DashboardMenuCard(
          title: 'Profil',
          subtitle: 'Lihat informasi akun dan keluar aplikasi.',
          icon: Icons.person_rounded,
          onTap: _openProfil,
        ),
      ]);
    } else {
      if (RoleAccessHelper.canManageJimpitan(widget.role)) {
        items.add(
          DashboardMenuCard(
            title: 'Input Jimpitan',
            subtitle: 'Scan QR atau input ID warga di lapangan.',
            icon: Icons.qr_code_scanner_rounded,
            onTap: _openJimpitan,
          ),
        );
      }
      if (RoleAccessHelper.canViewBukuKas(widget.role)) {
        items.add(
          DashboardMenuCard(
            title: 'Buku Kas',
            subtitle: 'Kelola pemasukan dan pengeluaran kas.',
            icon: Icons.receipt_long_rounded,
            onTap: _openBukuKas,
          ),
        );
      }
      if (RoleAccessHelper.canViewDataWarga(widget.role)) {
        items.add(
          DashboardMenuCard(
            title: 'Data Warga',
            subtitle: 'Kelola data warga dan QR warga.',
            icon: Icons.groups_rounded,
            onTap: _openWargaOrQrSaya,
          ),
        );
      }
      if (RoleAccessHelper.canViewRiwayatJimpitan(widget.role)) {
        items.add(
          DashboardMenuCard(
            title: 'Riwayat',
            subtitle: 'Lihat histori jimpitan seluruh warga.',
            icon: Icons.history_rounded,
            onTap: _openRiwayat,
          ),
        );
      }
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final menuAspectRatio = screenWidth >= 520 ? 1.55 : 1.08;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: menuAspectRatio,
      ),
      itemBuilder: (context, index) => items[index],
    );
  }

  List<PopupMenuEntry<String>> _buildPopupItems() {
    return [
      PopupMenuItem<String>(
        value: 'role',
        enabled: false,
        child: Text(
          'Role: ${RoleAccessHelper.roleLabel(widget.role)}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ),
      const PopupMenuDivider(),
      const PopupMenuItem<String>(
        value: 'profile',
        child: Row(
          children: [
            Icon(Icons.person_outline),
            SizedBox(width: 10),
            Text('Profil'),
          ],
        ),
      ),
      const PopupMenuItem<String>(
        value: 'logout',
        child: Row(
          children: [
            Icon(Icons.logout_outlined),
            SizedBox(width: 10),
            Text('Keluar'),
          ],
        ),
      ),
    ];
  }

  Future<void> _handlePopupAction(String value) async {
    if (value == 'profile') {
      _openProfil();
      return;
    }

    if (value == 'logout') await _logout();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const BrandedAppBarTitle(title: AppConstants.appName),
            actions: [
              IconButton(
                onPressed: _controller.refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
              PopupMenuButton<String>(
                onSelected: _handlePopupAction,
                itemBuilder: (_) => _buildPopupItems(),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            role: widget.role,
            active: 'beranda',
            onDashboard: () {},
            onJimpitan: RoleAccessHelper.canManageJimpitan(widget.role)
                ? _openJimpitan
                : null,
            onKas: _openBukuKas,
            onWarga: RoleAccessHelper.canViewDataWarga(widget.role)
                ? _openWargaOrQrSaya
                : null,
            onRiwayat: _openRiwayat,
            onQrSaya: _openWargaOrQrSaya,
            onProfil: _openProfil,
          ),
          body: RefreshIndicator(
            onRefresh: _controller.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 140),
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _buildSummaryContent(),
                const SizedBox(height: 36),
                const SizedBox(height: 12),
                _buildMenus(),
                const SizedBox(height: 22),
                _buildRealtimeStatus(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRealtimeStatus() {
    final isActive = _controller.isRealtimeActive;
    final isRefreshing = _controller.isRefreshingFromRealtime;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (isRefreshing)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              isActive ? Icons.sync_outlined : Icons.sync_problem_outlined,
              color: isActive ? AppColors.green : AppColors.red,
              size: 20,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _controller.realtimeMessage ??
                  (isActive ? 'Realtime aktif' : 'Realtime belum aktif'),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
