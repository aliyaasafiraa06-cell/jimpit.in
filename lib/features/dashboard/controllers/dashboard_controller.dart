import 'dart:async';

import 'package:flutter/material.dart';

import '../models/dashboard_summary_model.dart';
import '../services/dashboard_realtime_service.dart';
import '../services/dashboard_service.dart';

class DashboardController extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();
  final DashboardRealtimeService _realtimeService = DashboardRealtimeService();

  bool isLoading = false;
  bool isRealtimeActive = false;
  bool isRefreshingFromRealtime = false;
  String? errorMessage;
  String? realtimeMessage;
  DashboardSummaryModel summary = DashboardSummaryModel.empty();

  Timer? _debounceTimer;
  bool _isDisposed = false;

  Future<void> loadDashboard() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      summary = await _dashboardService.getDashboardSummary();
    } catch (_) {
      errorMessage = 'Gagal memuat data dashboard.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadDashboard();
  }

  void startRealtime() {
    if (isRealtimeActive) {
      return;
    }

    _realtimeService.subscribe(
      onDataChanged: _handleRealtimeChange,
      onError: _handleRealtimeError,
    );

    isRealtimeActive = true;
    realtimeMessage = 'Realtime aktif';
    notifyListeners();
  }

  void _handleRealtimeChange() {
    if (_isDisposed) {
      return;
    }

    _debounceTimer?.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 600), () async {
      if (_isDisposed) {
        return;
      }

      isRefreshingFromRealtime = true;
      realtimeMessage = 'Memperbarui data...';
      notifyListeners();

      try {
        summary = await _dashboardService.getDashboardSummary();
        realtimeMessage = 'Data diperbarui otomatis';
      } catch (_) {
        realtimeMessage = 'Realtime aktif, tetapi refresh gagal';
      } finally {
        isRefreshingFromRealtime = false;

        if (!_isDisposed) {
          notifyListeners();
        }
      }
    });
  }

  void _handleRealtimeError(String message) {
    if (_isDisposed) {
      return;
    }

    isRealtimeActive = false;
    realtimeMessage = 'Realtime bermasalah';
    notifyListeners();
  }

  Future<void> stopRealtime() async {
    _debounceTimer?.cancel();
    await _realtimeService.unsubscribe();

    if (_isDisposed) {
      return;
    }

    isRealtimeActive = false;
    realtimeMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _debounceTimer?.cancel();
    _realtimeService.unsubscribe();
    super.dispose();
  }
}
