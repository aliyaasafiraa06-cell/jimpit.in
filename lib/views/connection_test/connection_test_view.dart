import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_logo.dart';

class ConnectionTestView extends StatefulWidget {
  const ConnectionTestView({super.key});

  @override
  State<ConnectionTestView> createState() => _ConnectionTestViewState();
}

class _ConnectionTestViewState extends State<ConnectionTestView> {
  bool _isLoading = false;
  String _message = 'Belum dites';

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _message = 'Menghubungkan ke Supabase...';
    });

    try {
      final response = await SupabaseService.client
          .from('app_settings')
          .select()
          .limit(1);

      if (!mounted) return;

      setState(() {
        _message = 'Koneksi berhasil. Data terbaca: ${response.length} baris.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _message = 'Koneksi gagal: $error';
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _testConnection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const BrandedAppBarTitle(title: 'Tes Koneksi')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.hairline),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(height: 92),
                const SizedBox(height: 16),
                const Icon(
                  Icons.cloud_done_outlined,
                  size: 34,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tes koneksi Flutter ke Supabase',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.body),
                ),
                const SizedBox(height: 24),
                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: AppColors.body),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _testConnection,
                    child: const Text('Tes Ulang Koneksi'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
