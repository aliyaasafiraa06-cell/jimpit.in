# Widget Tree — Login Feature

## Feature

Login Pengguna

## Architecture

Feature-based MVC.

## Widget Tree

LoginView
└── Scaffold
└── SafeArea
└── SingleChildScrollView
└── Center
└── ConstrainedBox
└── Column
├── LoginHeader
│ ├── Icon(Icons.savings_outlined)
│ ├── Text("Jimpitan.id")
│ └── Text("Digitalisasi pencatatan jimpitan dan kas warga.")
│
└── AppCard
└── AnimatedBuilder(AuthController)
└── Column
├── Text("Masuk ke Akun")
├── Text("Pilih jenis akun...")
├── RoleSelector
│ ├── RoleButton("Pengurus")
│ └── RoleButton("Warga")
├── AppTextField(username)
├── AppTextField(password)
├── ErrorMessage
└── AppButton("Masuk")

## MVC Mapping

### Model

- features/auth/models/profile_model.dart

### View

- features/auth/views/login_view.dart
- features/dashboard/views/dashboard_view.dart

### Controller

- features/auth/controllers/auth_controller.dart

### Service

- features/auth/services/auth_service.dart
- core/services/supabase_service.dart

## Data Flow

LoginView
→ AuthController.login()
→ AuthService.login()
→ Supabase Auth signInWithPassword()
→ profiles table
→ ProfileModel
→ AuthController.currentProfile
→ DashboardView

## Validation

- Username wajib diisi.
- Kata sandi wajib diisi.
- Akun harus aktif.
- Role database harus sesuai tab yang dipilih.
- Admin dan pengurus masuk melalui tab Pengurus.
- Warga masuk melalui tab Warga.

## Acceptance Criteria

- User dapat memilih tab Pengurus atau Warga.
- User dapat mengisi username dan kata sandi.
- Sistem menolak input kosong.
- Sistem membaca role dari tabel profiles.
- Sistem menolak role yang tidak sesuai.
- Login berhasil masuk ke dashboard sementara.
- Login gagal menampilkan pesan error.
