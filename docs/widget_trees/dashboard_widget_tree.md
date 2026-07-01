# Widget Tree — Dashboard Kas Feature

## Feature

Dashboard / Beranda

## Architecture

Feature-based MVC.

## Purpose

Menampilkan ringkasan utama kas dan menu layanan aplikasi Jimpitan.id.

## Widget Tree

DashboardView
└── AnimatedBuilder(DashboardController)
└── Scaffold
├── AppBar
│ ├── Text("Jimpitan.id")
│ └── IconButton(refresh)
│
└── RefreshIndicator
└── ListView
├── Header
│ ├── Text("Dashboard Pengurus" / "Dashboard Warga")
│ └── Text("Ringkasan kas dan layanan utama Jimpitan.id.")
│
├── SummarySection
│ ├── LoadingState
│ │ └── CircularProgressIndicator
│ ├── ErrorState
│ │ ├── Icon(Icons.error_outline)
│ │ ├── Text(errorMessage)
│ │ └── TextButton("Coba lagi")
│ └── SuccessState
│ ├── SummaryCard("Total Kas")
│ ├── SummaryCard("Total Pemasukan")
│ ├── SummaryCard("Total Pengeluaran")
│ └── SummaryCard("Total Jimpitan")
│
└── MenuSection
├── DashboardMenuCard("Buku Kas")
├── DashboardMenuCard("Jimpitan")
└── DashboardMenuCard("Data Warga")

## MVC Mapping

### Model

- features/dashboard/models/dashboard_summary_model.dart

### View

- features/dashboard/views/dashboard_view.dart

### Controller

- features/dashboard/controllers/dashboard_controller.dart

### Service

- features/dashboard/services/dashboard_service.dart
- core/services/supabase_service.dart

### Widgets

- features/dashboard/widgets/summary_card.dart
- features/dashboard/widgets/dashboard_menu_card.dart

## Data Flow

DashboardView
→ DashboardController.loadDashboard()
→ DashboardService.getSummary()
→ Supabase table kas_transactions
→ DashboardSummaryModel
→ SummaryCard

## Business Formula

Total Kas = Total Pemasukan - Total Pengeluaran

Total Jimpitan = total nominal kas_transactions dengan sumber = "jimpitan"

## Acceptance Criteria

- Dashboard menampilkan total kas terbaru.
- Dashboard menampilkan total pemasukan.
- Dashboard menampilkan total pengeluaran.
- Dashboard menampilkan total jimpitan.
- Dashboard memiliki tombol refresh.
- Dashboard menampilkan loading state.
- Dashboard menampilkan error state jika query gagal.
- Dashboard menampilkan menu Buku Kas, Jimpitan, dan Data Warga.
- Menu Jimpitan hanya tampil untuk admin/pengurus.
 