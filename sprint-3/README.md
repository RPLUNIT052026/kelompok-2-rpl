# HyperEvac — Sistem Manajemen Evakuasi & Peringatan Dini Banjir (Sprint 3)

Repositori ini berisi kode sumber utama **HyperEvac** pada tahap **Sprint 3** yang mencakup integrasi *backend* API, *web dashboard* operator BPBD, aplikasi *mobile* warga, serta *aggregator* data cuaca.

---

## 🔗 Tautan Aplikasi Online (Live Deployment)

* **Web Dashboard Operator (BPBD):** [https://hyperevac-dashboard.vercel.app/](https://hyperevac-dashboard.vercel.app/)
* **Backend REST API & Dokumentasi (Swagger):** [https://hyperevac-api.vercel.app/docs](https://hyperevac-api.vercel.app/docs)
* **Build APK Mobile (GitHub Actions):** [Tab Actions — Build HyperEvac Mobile APK](../../actions/workflows/build-apk.yml)

---

## 📱 Cara Mengunduh & Memasang APK Android (via GitHub Actions)

Karena proses *build* aplikasi Android dijalankan otomatis di *cloud* menggunakan **GitHub Actions**, file instalasi `.apk` dapat diunduh langsung dari repositori ini tanpa perlu melakukan *compile* lokal:

1. Buka tab **[Actions](../../actions)** di bagian atas repositori GitHub ini.
2. Pada menu sebelah kiri, pilih *workflow* **Build HyperEvac Mobile APK**.
3. Klik hasil *build* terbaru yang berstatus sukses (**centang hijau `✓`**).
4. Gulir ke bagian paling bawah halaman hingga bagian **Artifacts**, lalu klik **`hyperevac-mobile-release`** untuk mengunduh file `.zip`.
5. Ekstrak file `hyperevac-mobile-release.zip` di perangkat Android, lalu instal file **`app-release.apk`** yang ada di dalamnya *(izinkan opsi "Install from unknown sources" jika diminta oleh sistem Android)*.

*(Catatan: APK rilis ini sudah terhubung langsung ke server produksi `https://hyperevac-api.vercel.app/v1` sehingga dapat langsung digunakan secara online).*

---

## 📂 Struktur Direktori Sprint 3

```text
sprint-3/
├── backend/              # FastAPI REST API, autentikasi operator, & integrasi PostGIS (Supabase)
├── frontend-dashboard/   # Web Dashboard komando BPBD (React + Vite + Leaflet)
├── mobile-app/           # Aplikasi mobile warga untuk pemantauan zona & pelaporan (Flutter)
└── Setup-Code/           # Skrip aggregator & pengujian parsing data
```

---

## 👥 Tim Pengembang (Kelompok 2 RPL)

| **Raihan Noor** · `240504148` (Ketua Kelompok) | Project Manager & System Analyst |
| **Muhammad Najwan Jabir A.** · `240504151` | Cloud Backend & API Engineer |
| **Deby Syahdan** · `240504124` | Mobile App Developer |
| **M. Julian Saputra** · `240504092` | Frontend Web Developer |

---

## 🚀 Panduan Menjalankan Secara Lokal (Opsional)

### 1. Backend (FastAPI)
```bash
cd sprint-3/backend
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

### 2. Frontend Dashboard (Web)
```bash
cd sprint-3/frontend-dashboard
npm install
npm run dev
```

### 3. Mobile App (Flutter)
```bash
cd sprint-3/mobile-app
flutter pub get
flutter run --dart-define=API_BASE_URL=https://hyperevac-api.vercel.app/v1
```
