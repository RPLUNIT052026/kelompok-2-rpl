# Laporan Sprint 3 — HyperEvac System

**Fokus:** Core Implementation & Core Integration  
**Periode:** November (mengikuti catatan evaluasi proyek)  
**Dokumentasi:** Disusun retrospektif pada 7 Desember 2026 dari `plan.md`, source code, Git, dan log pengujian yang tersedia. Hasil uji yang dijalankan saat audit Sprint 4 diberi penanda agar tidak keliru dianggap sebagai pengujian yang dilakukan pada Sprint 3.

## 1. Ringkasan

Sprint 3 mengembangkan prototipe inti HyperEvac dan menghubungkan backend FastAPI, dashboard operator React, serta aplikasi warga Flutter. Cakupan termasuk pengolahan data hazard, peta, routing evakuasi, Digital Twin berbasis perangkat lunak, laporan warga, dan antrean SOS offline.

Implementasi utama tersedia dalam `backend/`, `frontend-dashboard/`, `mobile-app/`, dan `Setup-Code/`. Notifikasi push FCM/APNs masih stub. Beberapa uji integrasi yang membutuhkan layanan database dan Redis aktif belum memiliki bukti berhasil pada lingkungan audit; statusnya dijelaskan di bagian pengujian dan laporan Sprint 4.

## 2. Sprint Backlog

Backlog berikut merangkum work package S3A dan S3B pada [plan.md](../plan.md).

### Sprint 3A — Core Implementation

| ID | Target | Hasil pada prototipe | Status |
|---|---|---|---|
| S3A-01 | Backend API dan validasi request/response | REST API FastAPI dengan skema dan validasi request/response. | Diimplementasikan |
| S3A-02 | Skema, koneksi, dan penyimpanan database | SQLAlchemy/GeoAlchemy2, PostgreSQL/PostGIS, serta Redis untuk cache. | Diimplementasikan; verifikasi live perlu lingkungan layanan aktif |
| S3A-03 | Pengambilan dan normalisasi data BMKG/USGS | Aggregator memvalidasi sumber data, melakukan retry, dan menggunakan cache saat sumber gagal. | Diimplementasikan |
| S3A-04 | Pemrosesan dan penyimpanan informasi bahaya | Data hazard, routing, dan snapshot Digital Twin tersedia di backend. Nilai genangan merupakan estimasi, bukan data sensor. | Diimplementasikan |
| S3A-05 | Dashboard peta dan informasi bahaya | Dashboard BPBD React menampilkan peta, statistik wilayah, antrean laporan, dan kendali ruas. | Diimplementasikan |
| S3A-06 | Mobile untuk informasi dan pelaporan warga | Aplikasi Flutter menyediakan peta bahaya, navigasi, laporan warga, dan antrean offline SOS. | Diimplementasikan |

### Sprint 3B — Core Integration

| ID | Target | Hasil pada prototipe | Status |
|---|---|---|---|
| S3B-01 | Integrasi backend dengan database | Service backend menggunakan penyimpanan PostgreSQL/PostGIS dan cache Redis. | Diimplementasikan; uji live terblokir saat layanan lokal tidak aktif |
| S3B-02 | Integrasi aggregator | Data BMKG/USGS diproses dan digunakan oleh backend; tersedia retry dan fallback cache. | Diimplementasikan |
| S3B-03 | Integrasi dashboard dengan backend | Dashboard mengambil data melalui REST API dan menyediakan aksi operator. | Diimplementasikan; uji runtime live belum seluruhnya tervalidasi |
| S3B-04 | Integrasi mobile dengan backend | Aplikasi Flutter menggunakan Dio dan repository untuk mengakses REST API. | Diimplementasikan; uji runtime live belum seluruhnya tervalidasi |
| S3B-05 | Integrasi routing evakuasi | Routing memakai data ruas dan hazard, termasuk alternatif serta kondisi tanpa rute aman. | Diimplementasikan |
| S3B-06 | Integrasi Digital Twin | Snapshot wilayah menghitung estimasi dari data BMKG, laporan, dan input yang tersedia. | Diimplementasikan; tidak menggunakan sensor fisik/IoT |
| S3B-07 | Integrasi SOS | Laporan SOS dapat disimpan di antrean lokal dan disinkronkan ketika koneksi tersedia. | Diimplementasikan; uji end-to-end live memiliki batasan lingkungan |

**Batasan scope:** FCM/APNs belum terintegrasi sebagai layanan push produksi. Geometri dan data seed merupakan data ilustratif untuk demonstrasi, bukan rekomendasi evakuasi nyata.

## 3. Testing Report

### 3.1 Pemeriksaan artefak Sprint 3

Angka berikut adalah hasil pemeriksaan terhadap source code Sprint 3 yang tercatat pada **baseline audit tanggal 6 Desember 2026** di [TEST-EXECUTION-LOG.md](../sprint-4/test-results/TEST-EXECUTION-LOG.md). Ini merupakan bukti validasi artefak, bukan klaim bahwa pengujian tersebut dijalankan pada bulan Sprint 3.

| Komponen | Pemeriksaan | Hasil baseline |
|---|---|---|
| Backend | `python -m pytest -v` | 26 passed, 1 warning |
| Prototipe aggregator CLI | `python -m pytest -v` | 10 passed |
| Dashboard | `npm run lint` | 0 warning, 0 error |
| Dashboard | `npm run build` | Berhasil; TypeScript check dan Vite build selesai |
| Mobile | `flutter analyze` | No issues found |
| Mobile | `flutter test -r expanded` | 2 test passed |

### 3.2 Batasan dan hasil pengujian integrasi

Pada baseline pengujian sistem Sprint 4, 34 kasus uji menghasilkan **22 PASS / 5 FAIL / 7 BLOCKED**. Lima kasus gagal menjadi temuan audit; audit UX/offline juga mencatat temuan tambahan. Temuan-temuan tersebut kemudian ditangani pada Sprint 4. Tujuh kasus diblokir karena Docker/PostgreSQL-PostGIS/Redis lokal tidak aktif. Angka ini **bukan** hasil kelulusan Sprint 3 dan tidak boleh dibaca sebagai seluruh integrasi live telah berhasil.

Rincian kasus uji, bukti perintah, hasil regresi (**27 PASS / 0 FAIL / 7 BLOCKED**), dan alasan blocker tersedia di [log pengujian Sprint 4](../sprint-4/test-results/TEST-EXECUTION-LOG.md) dan [laporan Sprint 4](../sprint-4/SPRINT-4-REPORT.md).

## 4. Bug Fixing dan Riwayat Perubahan

Tidak ditemukan bug-fixing report Sprint 3 yang dibuat pada saat sprint berlangsung. Pemeriksaan riwayat Git sebelum tag `v0.3-sprint3` juga tidak memberi dasar yang cukup untuk mengatribusikan perbaikan bug tertentu ke Sprint 3. Karena itu, temuan dari audit Sprint 4 tidak dicatat ulang sebagai perbaikan Sprint 3.

Pada baseline audit Sprint 4, lima skenario gagal. Temuan baseline dan audit UX berikut kemudian diperbaiki serta diuji regresi **pada Sprint 4**:

| Temuan baseline | Komponen | Penanganan |
|---|---|---|
| BUG-01 — request GET routing menambah beban ruas | Backend, dashboard, mobile | Dibuat read-only secara default; beban hanya dicatat pada navigasi yang diaktifkan. |
| BUG-02 — kegagalan parsial aggregator menandai seluruh data basi | Backend | Status stale dipisah per sumber dan refresh endpoint ditambahkan. |
| BUG-03 — form SOS tanpa ruas pilihan mengharuskan UUID manual | Mobile | Ruas terdekat dan quick-pick ditambahkan; input UUID menjadi opsional. |
| BUG-05 — jalur utama RW 05 tidak tersambung ke titik kumpul | Data seed/routing | Segmen penghubung ditambahkan ke graf jalan. |
| BUG-06 — Digital Twin mengabaikan hazard `hujan_lebat` | Backend | Filter jenis hazard diselaraskan dengan data seed. |
| BUG-07 — item SOS dengan error permanen memblokir antrean | Mobile | Item permanen/rusak dikeluarkan dan pemrosesan antrean dilanjutkan. |

Daftar tersebut menjelaskan **temuan dan perbaikan Sprint 4**, bukan bug-fix yang diklaim selesai pada Sprint 3. Rincian akar masalah, commit, dan bukti pengujian tercatat di [BUG-REPORT.md](../sprint-4/bug-reports/BUG-REPORT.md).

Perubahan produk utama Sprint 3 yang dapat ditelusuri pada source code meliputi dashboard peta dan Digital Twin, integrasi REST API, peta bahaya mobile, routing, laporan warga, serta antrean SOS offline. Keterbatasan notifikasi push tetap dicatat sebagai stub.

## 5. UI/UX Refinement

Acuan desain awal berada di [UI-UX-WIREFRAME.md](../sprint-1/UI-UX-WIREFRAME.md). Implementasi mempertahankan alur utama rancangan dan menambahkan informasi status/kegagalan yang diperlukan agar kondisi data tidak disalahartikan.

| Area | Arah pada wireframe | Implementasi yang terlihat |
|---|---|---|
| Dashboard BPBD | Peta wilayah, Digital Twin, antrean laporan, dan aksi operator. | Peta OpenStreetMap dengan legenda hazard, filter RW, refresh, indikator kondisi data, metrik Digital Twin, antrean laporan, serta alur blokir/buka ruas. |
| Mobile warga | Peta bahaya, rute dan titik kumpul, peringatan, serta laporan SOS. | Layar peta/rute, layar evakuasi vertikal saat tidak ada rute aman, banner data basi, badge antrean offline, dan form SOS. |
| Penanganan kondisi khusus | Status data dan antrean ditampilkan pada alur utama. | Dashboard menampilkan kebutuhan token dan status data terbatas/stale; form SOS menyediakan pemilihan ruas terdekat dan fallback quick-pick saat offline. |

### Tangkapan layar wireframe

Wireframe berasal dari [dokumen desain Sprint 1](../sprint-1/UI-UX-WIREFRAME.md).

![Wireframe aplikasi mobile dari Sprint 1](https://github.com/user-attachments/assets/d420e96a-da10-4fa4-8935-80750db68a89)

![Wireframe dashboard web dari Sprint 1](https://github.com/user-attachments/assets/3e1ec2ae-9f4a-4921-b9b2-ec7acd2bbe85)

### Tangkapan layar implementasi

Screenshot dashboard diambil dari deployment yang tertera di [README Sprint 3](./README.md). Saat tangkapan dibuat, aplikasi menampilkan data terbatas/stale dan meminta token operator; metrik yang memerlukan otorisasi tidak diklaim sebagai data live.

![Dashboard BPBD pada deployment saat dokumentasi dibuat](./ui-ux-screenshots/dashboard-live.png)

Screenshot mobile diambil dari preview web Flutter lokal. Request ke API ditolak oleh CORS untuk origin lokal, sehingga gambar memperlihatkan kondisi API tidak terjangkau dan bukan bukti integrasi API live berhasil.

![Aplikasi mobile HyperEvac](./ui-ux-screenshots/mobile-app.png)

## 6. Referensi Implementasi

- [Backend API](./backend/)
- [Frontend Dashboard](./frontend-dashboard/)
- [Mobile App](./mobile-app/)
- [Setup dan aggregator](./Setup-Code/)
- [Dokumentasi Sprint 3](./README.md)
- [Rencana induk Sprint 3](../plan.md)
- [Dokumen pengujian sistem Sprint 4](../sprint-4/test-results/TEST-EXECUTION-LOG.md)
- [Bug register Sprint 4](../sprint-4/bug-reports/BUG-REPORT.md)
