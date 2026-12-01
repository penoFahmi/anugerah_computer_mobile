# 📱 Anugerah Computer Mobile (Flutter) — Blueprint & Handoff

Aplikasi mobile dashboard operasional untuk **Anugerah Computer** yang terhubung ke Backend Laravel 13 (`/api/v1`) di `/home/penofahmi/Projects/anugerah-computer`.

- **Dokumen Lengkap Backend**:
  - `/home/penofahmi/Projects/anugerah-computer/docs/PRD_MOBILE_FLUTTER.md`
  - `/home/penofahmi/Projects/anugerah-computer/docs/API_SPEC_MOBILE.md`
  - `/home/penofahmi/Projects/anugerah-computer/docs/postman/anugerah-computer-api-v1.postman_collection.json`

---

## 1. Struktur Arsitektur `lib/`
```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/api_config.dart         # Base URL (Emulator 10.0.2.2 / LAN / Custom URL)
│   ├── network/api_client.dart        # Dio + Bearer Sanctum Interceptor + Auto-Logout 401/403
│   ├── network/api_exception.dart     # Parser error validasi 422 & pesan API standar
│   ├── storage/token_storage.dart     # flutter_secure_storage (token & custom base_url)
│   ├── theme/app_theme.dart           # Material 3 Light & Dark Theme
│   └── utils/formatters.dart          # Format Rupiah & pemetaan warna status/kategori
├── data/
│   ├── models/                        # User, Dashboard, ServiceOrder, Warranty, Transaction, Chat
│   └── repositories/                  # AuthRepository, DashboardRepository, dst.
├── providers/
│   └── auth_provider.dart             # State autentikasi, auto-login, & helper role
└── features/
    ├── auth/login_screen.dart
    ├── shell/main_shell_screen.dart   # Bottom Navigation adaptif per Role
    ├── dashboard/dashboard_screen.dart
    ├── services/                      # Fase 1 Berikutnya: List/Kanban, Form, Proses Servis
    ├── warranty/                      # Fase 1 Berikutnya: Daftar, Klaim, Void
    ├── finance/                       # Fase 1 Berikutnya: Cashflow & Profit-Loss
    ├── chat/                          # Fase 1 Berikutnya: Contacts & Live Chat Room
    └── profile/profile_screen.dart
```

---

## 2. Kontrak Backend API Fase 1 (Sudah Aktif & Lolos Postman)
- **Base URL Default**:
  - Android Emulator: `http://10.0.2.2:8000/api/v1`
  - Linux / Desktop / iOS Simulator: `http://127.0.0.1:8000/api/v1`
  - HP Fisik (Wi-Fi sama): `http://<IP-LAPTOP>:8000/api/v1` *(dapat diganti langsung dari ikon Pengaturan Server di layar Login!)*
- **Akun Testing (Seeder)**:
  - Administrator: `penofahmi@gmail.com` / `password`
  - Pegawai (Kasir): `pegawai@anugerah.com` / `password`
  - Teknisi: `teknisi@anugerah.com` / `password`

### Endpoint Tersedia di Fase 1:
- **Auth**: `POST /auth/login`, `GET /auth/me`, `POST /auth/logout`, `PUT /auth/profile`, `PUT /auth/password`
- **Dashboard & AI**: `GET /dashboard?period=today|week|month|year`, `GET /ai/business-insight` *(Admin/Pegawai)*
- **Servis & Kanban**: `GET /kanban`, `GET /services`, `POST /services`, `GET /services/{id}`, `PUT /services/{id}`, `DELETE /services/{id}` *(Admin)*, `POST /services/{id}/spareparts`, `DELETE /services/{id}/spareparts/{pivotId}`, `POST /services/{id}/trigger-wa`, `GET /services/{id}/receipt-pdf`, `GET /services/{id}/receipt-data`, `GET /customers/search`, `GET /inventory/spareparts/search`, `GET /inventory/products/search`
- **Garansi**: `GET /warranties`, `POST /warranties/{id}/claim`, `PUT /warranties/{id}` *(Admin/Pegawai)*
- **Keuangan**: `GET /finance/cashflow` *(Admin/Pegawai)*, `GET /finance/profit-loss` *(Admin Only)*
- **Chat & Notifikasi**: `GET /chats/contacts`, `GET /chats/{phone}`, `POST /chats/{phone}`, `GET /notifications`, `POST /notifications/read-all`, `POST /notifications/{id}/read`, `DELETE /notifications/{id}`

---

## 3. Checklist Pengerjaan Mobile Fase 1
- [x] Setup `pubspec.yaml` (`dio`, `flutter_secure_storage`, `provider`, `intl`, `fl_chart`, `url_launcher`) & `AndroidManifest.xml`
- [x] Core layer (`ApiConfig`, `TokenStorage`, `ApiClient` Interceptor, `ApiException`, `AppTheme`, `Formatters`)
- [x] Auth flow (`LoginScreen` + Server URL Config, Auto-Login `/me`, Logout, `ProfileScreen`)
- [x] `MainShellScreen` (Navigasi adaptif berdasarkan role `administrator` / `pegawai` / `teknisi`)
- [x] `DashboardScreen` (Filter `today`/`week`/`month`/`year`, KPI, Grafik Arus Kas `fl_chart`, Status Servis, AI Insight)
- [ ] `ServiceListScreen` (List + Kanban View) + `ServiceFormSheet` + `ServiceProcessSheet` (DP/Pelunasan/Refund/Sparepart)
- [ ] `WarrantyListScreen` (List, Claim, Void)
- [ ] `FinanceScreen` (Cashflow dengan badge warna & Profit-Loss Admin)
- [ ] `ChatContactsScreen` & `ChatRoomScreen` (Live Chat WA)

