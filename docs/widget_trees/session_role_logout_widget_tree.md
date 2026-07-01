# Widget Tree: Session Check, Role Access, dan Logout

```text
JimpitanApp
└── MaterialApp
    └── home: SessionGateView
        └── FutureBuilder
            ├── Loading State
            │   └── Scaffold
            │       └── CircularProgressIndicator
            ├── No Session
            │   └── LoginView
            └── Valid Session
                └── DashboardView(role)
```

## Session Check Flow

```text
Aplikasi dibuka
↓
SessionGateView berjalan
↓
AuthController.checkSession()
↓
AuthService.hasActiveSession()
↓
Jika session tidak ada
→ LoginView
↓
Jika session ada
→ AuthService.getCurrentProfile()
↓
Jika profile aktif
→ DashboardView sesuai role
↓
Jika profile tidak aktif
→ logout otomatis
→ LoginView
```

## Role Access Flow

```text
DashboardView menerima role
↓
RoleAccessHelper membaca role
↓
Jika admin/pengurus
→ tampilkan Buku Kas, Jimpitan, Riwayat Jimpitan, Data Warga
↓
Jika warga
→ tampilkan Buku Kas terbatas, Riwayat Jimpitan pribadi, Data Warga terbatas
↓
Menu input jimpitan disembunyikan untuk warga
```

## Logout Flow

```text
User menekan ikon akun di AppBar
↓
Popup menu tampil
↓
User pilih Keluar
↓
Dialog konfirmasi tampil
↓
AuthController.logout()
↓
AuthService.logout()
↓
Supabase Auth signOut()
↓
Navigator.pushAndRemoveUntil()
↓
LoginView tampil
```

## State yang Dipakai

```text
AuthController
├── selectedRole
├── isLoading
├── isCheckingSession
├── errorMessage
└── currentProfile

DashboardView
├── role
├── DashboardController
└── AuthController
```
