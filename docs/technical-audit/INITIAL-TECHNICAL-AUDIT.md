# Initial Technical Audit & Plan Validation — HyperEvac System (Sprint 3 Baseline)

**Tanggal Audit:** 2026-12-06  
**Repository:** `RPLUNIT052026/kelompok-2-rpl` (branch `main`)  
**Mode Audit:** Read-Only (berbasis bukti source code & eksekusi lokal)  
**Dokumen Acuan:** `plan.md`, `README.md`, `PROJECT_OVERVIEW.md`, `sprint-3/README.md`

---

## 1. Ringkasan Eksekutif & Matriks Status Komponen

Secara keseluruhan, fondasi kode Sprint 3 (`backend`, `frontend-dashboard`, `mobile-app`, dan `Setup-Code`) sudah tersedia di bawah direktori `sprint-3/` dan saling terhubung secara kontrak API `/v1`. Namun, audit menemukan beberapa ketidaksesuaian struktural antara dokumentasi (`README.md`, `PROJECT_OVERVIEW.md`, `plan.md`) dengan lokasi aktual direktori, ketergantungan penuh unit test backend pada *in-memory fakes* (`FakeSession` / `FakeRedis`) tanpa verifikasi terhadap PostgreSQL/PostGIS & Redis nyata di lingkungan lokal, serta komponen notifikasi darurat yang masih berstatus stub (`MOCKED`/`PARTIALLY IMPLEMENTED`).

### Matriks Status Komponen

| No | Komponen | Lokasi Source Code | Status Klasifikasi | Prioritas Perbaikan |
|---|---|---|---|---|
| 1 | Infrastruktur Database & Setup-Code | `sprint-3/Setup-Code/` | `IMPLEMENTED` | Medium |
| 2 | Prototipe Aggregator CLI (Siklus 1) | `sprint-3/Setup-Code/aggregator/` | `IMPLEMENTED` | Low |
| 3 | Backend REST API & Autentikasi | `sprint-3/backend/app/api/v1/`, `sprint-3/backend/app/core/` | `IMPLEMENTED` | High |
| 4 | Data Aggregator & Hazard Processing | `sprint-3/backend/app/services/aggregator.py`, `sprint-3/backend/app/workers/scheduler.py` | `PARTIALLY IMPLEMENTED` | High |
| 5 | Evacuation Routing Engine | `sprint-3/backend/app/services/routing_engine.py` | `IMPLEMENTED` | High |
| 6 | Digital Twin Service | `sprint-3/backend/app/services/digital_twin_service.py` | `IMPLEMENTED` | Medium |
| 7 | Emergency Push Notification (FCM/APNs) | `sprint-3/backend/app/services/notification_stub.py` | `MOCKED` | Medium |
| 8 | Frontend Dashboard BPBD | `sprint-3/frontend-dashboard/` | `UNVERIFIED` | High |
| 9 | Mobile App Warga & SOS Offline Sync | `sprint-3/mobile-app/` | `IMPLEMENTED` | High |
| 10 | Load Testing (Locust) | `sprint-3/backend/loadtests/locustfile.py` | `UNVERIFIED` | Medium |
| 11 | CI/CD & Deployment Config | `.github/workflows/build-apk.yml`, `sprint-3/backend/vercel.json` | `UNVERIFIED` | Medium |
| 12 | Dokumentasi Proyek (`README.md`, `PROJECT_OVERVIEW.md`) | `README.md`, `PROJECT_OVERVIEW.md`, `sprint-3/README.md` | `PARTIALLY IMPLEMENTED` | High |

---

## 2. Detail Audit per Komponen

### Komponen 1: Infrastruktur Database & Setup-Code
1. **Nama Komponen:** Infrastruktur Database PostgreSQL/PostGIS, Redis, dan Seed Data
2. **Lokasi Source Code:** `sprint-3/Setup-Code/docker-compose.yml`, `sprint-3/Setup-Code/schema.sql`, `sprint-3/Setup-Code/seed.sql`, `sprint-3/Setup-Code/.env.example`
3. **Status Implementasi:** `IMPLEMENTED`
4. **Ringkasan Cara Kerja:** `docker-compose.yml` mendefinisikan service `postgres` (`postgis/postgis:16-3.4-alpine`) dan `redis` (`redis:7-alpine`) dengan healthcheck, volume persisten, serta mounting otomatis `schema.sql` dan `seed.sql` ke `/docker-entrypoint-initdb.d/`. `schema.sql` mendefinisikan enum (`level_bahaya_enum`, `road_segment_status_enum`, `road_report_tipe_enum`, `road_report_status_enum`) dan tabel spasial berindeks GiST (SRID 4326).
5. **Masalah yang Ditemukan:**
   - Komentar header pada `schema.sql:3` masih mencantumkan `Lokasi kanonik: docs/Setup-Code/schema.sql`, padahal lokasi aktualnya adalah `sprint-3/Setup-Code/schema.sql`.
   - Eksekusi container Docker & migrasi/seed database lokal belum diverifikasi pada sesi audit ini.
6. **Risiko Teknis:** Jika developer mengikuti jalur lama (`docs/Setup-Code/`), skrip atau container gagal ditemukan.
7. **Bukti Pemeriksaan:** `sprint-3/Setup-Code/docker-compose.yml:1-39`, `sprint-3/Setup-Code/schema.sql:1-80`.
8. **Rekomendasi Perbaikan:** Perbarui komentar jalur di `schema.sql` pada Sprint 4 dan lakukan uji *cold start* `docker compose up` untuk memastikan DDL dan `seed.sql` berjalan bersih bersama backend.
9. **Prioritas Perbaikan:** `Medium`

---

### Komponen 2: Prototipe Aggregator CLI (Siklus 1)
1. **Nama Komponen:** Prototipe Aggregator BMKG CLI
2. **Lokasi Source Code:** `sprint-3/Setup-Code/aggregator/fetch_bmkg.py`, `sprint-3/Setup-Code/aggregator/test_parse.py`
3. **Status Implementasi:** `IMPLEMENTED`
4. **Ringkasan Cara Kerja:** Skrip CLI menggunakan `requests` untuk mengambil data gempa (`autogempa.json`) dan prakiraan cuaca BMKG, melakukan retry dengan *exponential backoff*, menyimpan cache JSON ke direktori lokal (`.cache`), dan menilai tingkat bahaya (`AMAN`/`WASPADA`/`SIAGA`).
5. **Masalah yang Ditemukan:** Tidak ada masalah fungsional pada cakupan prototipe; modul ini terpisah dari service backend (`sprint-3/backend/app/services/aggregator.py`).
6. **Risiko Teknis:** Duplikasi logika parsing BMKG antara prototipe Siklus 1 dan service backend Sprint 3 berpotensi menimbulkan inkonsistensi ambang batas (`nilai_gempa` di prototipe tidak memiliki `AWAS`, sedangkan backend `_severity_level` memiliki `AWAS`).
7. **Bukti Pemeriksaan:** Eksekusi `python -m pytest -q` di `sprint-3/Setup-Code/aggregator` menghasilkan `10 passed in 0.19s` (exit code 0).
8. **Rekomendasi Perbaikan:** Pertahankan sebagai artefak historis Siklus 1 dan dokumentasikan perbedaannya dengan `DataAggregator` backend pada laporan Sprint 4.
9. **Prioritas Perbaikan:** `Low`

---

### Komponen 3: Backend REST API & Autentikasi Operator
1. **Nama Komponen:** FastAPI REST API, Skema Pydantic, Error Handler, dan Auth Operator
2. **Lokasi Source Code:** `sprint-3/backend/app/main.py`, `sprint-3/backend/app/api/v1/router.py`, `sprint-3/backend/app/api/v1/*.py`, `sprint-3/backend/app/core/auth.py`, `sprint-3/backend/app/core/errors.py`
3. **Status Implementasi:** `IMPLEMENTED`
4. **Ringkasan Cara Kerja:** Mengekspos 11 endpoint di bawah prefix `/v1`:
   - Publik/Warga: `GET /v1/hazards`, `GET /v1/routes/evacuation`, `POST /v1/reports`, `POST /v1/devices/register`, `GET /v1/health`.
   - Operator (dilindungi `require_operator` Bearer token / HS256 JWT): `GET /v1/admin/reports`, `PATCH /v1/admin/reports/{id}`, `GET /v1/admin/routes/segments`, `POST /v1/admin/routes/block`, `DELETE /v1/admin/routes/block/{segment_id}`, `GET /v1/twin/{rw_id}`.
   - Penanganan error seragam via `register_exception_handlers` (`VALIDATION_ERROR` 422, `HTTP_ERROR`/`NOT_FOUND`, `INTERNAL_SERVER_ERROR` 500).
5. **Masalah yang Ditemukan:**
   - Seluruh 26 unit test backend (`sprint-3/backend/tests/`) menggunakan `FakeSession` dan `FakeRedis` (`tests/conftest.py`, `tests/sprint3b_fakes.py`), bukan database PostgreSQL/PostGIS atau Redis nyata.
   - `GET /v1/health` mengembalikan HTTP `503` jika PostgreSQL down, tetapi `redis_status == "down"` tetap mengembalikan HTTP `200` dengan `status: "degraded"` (`health.py:43-68`).
6. **Risiko Teknis:** Query PostGIS spesifik (`ST_Contains`, `ST_Distance`, `ST_Intersects`, `ST_UnaryUnion`, `Geography` cast) serta perilaku `INSERT ... ON CONFLICT DO UPDATE` di `devices.py` belum teruji terhadap database PostgreSQL/PostGIS nyata dalam test suite.
7. **Bukti Pemeriksaan:** Eksekusi `python -m pytest -q` di `sprint-3/backend` menghasilkan `26 passed, 1 warning in 0.71s` (exit code 0).
8. **Rekomendasi Perbaikan:** Tambahkan *integration test* Sprint 4 terhadap instance PostgreSQL/PostGIS + Redis (via Docker Compose) untuk memverifikasi seluruh query spasial dan endpoint end-to-end.
9. **Prioritas Perbaikan:** `High`

---

### Komponen 4: Data Aggregator & Hazard Processing (Backend)
1. **Nama Komponen:** `DataAggregator` & APScheduler Worker
2. **Lokasi Source Code:** `sprint-3/backend/app/services/aggregator.py`, `sprint-3/backend/app/workers/scheduler.py`
3. **Status Implementasi:** `PARTIALLY IMPLEMENTED`
4. **Ringkasan Cara Kerja:** `AsyncIOScheduler` memicu `run_aggregator_cycle()` setiap `fetch_interval_seconds` (default 60s). `DataAggregator` mengambil data `fetchBMKG()` (gempa + cuaca) dan `fetchUSGS()` dengan retry (`http_retries`, backoff `2**retry_count`), melakukan normalisasi koordinat/timestamp/level bahaya (`normalizePayload`), menyimpan ke tabel `hazard` berdasarkan irisan `ST_Intersects(RW.batas_wilayah, ...)`, serta menyimpan fallback payload ke Redis (`fallbackToCache`).
5. **Masalah yang Ditemukan:**
   - Pada `aggregator.py:372-375`, `fallbackToCache` menandai seluruh RW `data_kedaluwarsa = True` dan `cache:meta:data_kedaluwarsa = "true"` meskipun hanya salah satu sumber (`bmkg` atau `usgs`) yang gagal; kemudian `run_cycle` (`aggregator.py:398-406`) menimpa `data_diperbarui` hanya jika kedua sumber `ok`.
   - `aggregator.py:434` memanggil `trigger_emergency_hooks(rw.id, hazard)` yang masih berupa stub log.
   - Pada deployment serverless Vercel (`vercel.json` -> `api/index.py`), `APScheduler` di `lifespan` (`main.py:15-19`) tidak menjamin eksekusi periodik stabil seperti proses worker persisten.
6. **Risiko Teknis:** Pada lingkungan serverless, data BMKG/USGS berisiko tidak ter-refresh secara periodik sehingga cache selalu kedaluwarsa atau kosong jika tidak ada pemicu eksternal (cron).
7. **Bukti Pemeriksaan:** `sprint-3/backend/app/services/aggregator.py:45-77, 370-442`, `sprint-3/backend/app/workers/scheduler.py:13-38`, `sprint-3/backend/vercel.json:1-8`.
8. **Rekomendasi Perbaikan:** Tambahkan endpoint/cron trigger atau pisahkan worker scheduler untuk deployment non-serverless, serta tambahkan skenario uji Sprint 4 untuk *partial failure* (misal BMKG sukses, USGS gagal) dan validasi format payload live BMKG/USGS.
9. **Prioritas Perbaikan:** `High`

---

### Komponen 5: Evacuation Routing Engine
1. **Nama Komponen:** `RoutingEngine` (K-Shortest Paths + Anti-Bottleneck + Vertical Evacuation Fallback)
2. **Lokasi Source Code:** `sprint-3/backend/app/services/routing_engine.py`
3. **Status Implementasi:** `IMPLEMENTED`
4. **Ringkasan Cara Kerja:** Mengidentifikasi RW pengguna via `ST_Contains` (fallback ke `ST_Distance` terdekat), menyaring segmen jalan yang beririsan dengan hazard `SIAGA`/`AWAS` (`ST_Intersects`), berstatus selain `AMAN`, atau `diblokir_manual`. Membangun graf `networkx.Graph` berbobot `panjang_m / kecepatan_rata_rata_mps`, mencari hingga `k=3` rute terpendek (`nx.shortest_simple_paths`), menerapkan logika anti-bottleneck (`pengguna_aktif > 0.8 * kapasitas_maks` memilih rute dengan `beban_persen` terendah), dan menaikkan `pengguna_aktif += 1`. Jika tidak ada rute, mengembalikan `evakuasi_vertikal: True` dan `alert_sar: True`.
5. **Masalah yang Ditemukan:**
   - Efek samping `segment.pengguna_aktif += 1` pada setiap panggilan `GET /v1/routes/evacuation` (`routing_engine.py:97-99`) tidak memiliki mekanisme *decrement*/TTL sehingga beban ruas akan terus bertambah tanpa berkurang saat warga selesai evakuasi atau me-refresh dashboard.
   - `EvacuationRoute` di-invalidate (`RoutingEngine.invalidate_routes`), tetapi `get_evacuation_routes` selalu menghitung ulang graf *on-the-fly* tanpa menyimpan/membaca cache tabel `EvacuationRoute`.
6. **Risiko Teknis:** Dalam penggunaan berulang (termasuk *polling* dashboard atau refresh mobile), `pengguna_aktif` dapat melebihi `kapasitas_maks` secara artifisial dan memicu perpindahan rute yang tidak akurat.
7. **Bukti Pemeriksaan:** `sprint-3/backend/app/services/routing_engine.py:44-192`.
8. **Rekomendasi Perbaikan:** Uji skenario beban/kapasitas di Sprint 4 (`S4-03`) dan pertimbangkan mekanisme agar pemanggilan read-only dari dashboard tidak terus menambah `pengguna_aktif` (atau tambahkan parameter/TTL).
9. **Prioritas Perbaikan:** `High`

---

### Komponen 6: Digital Twin Service
1. **Nama Komponen:** `DigitalTwinService` (Software-Based Snapshot)
2. **Lokasi Source Code:** `sprint-3/backend/app/services/digital_twin_service.py`, `sprint-3/backend/app/api/v1/twin.py`
3. **Status Implementasi:** `IMPLEMENTED`
4. **Ringkasan Cara Kerja:** Menghitung snapshot per RW secara software-based tanpa sensor fisik/IoT: `zona_bahaya` (union geometri hazard aktif), `ruas_tertutup` (jumlah segmen berstatus tertutup), `tinggi_genangan_cm` (`max(rainfall_cm) * 10 + correction_reports * 5`, atau `manual_override_cm`), serta `perangkat_aktif` & `estimasi_warga_terdampak` dari perangkat aktif 24 jam terakhir.
5. **Masalah yang Ditemukan:**
   - `estimasi_warga_terdampak` disamakan 1:1 dengan `perangkat_aktif` (`digital_twin_service.py:100-101`).
   - Parameter `manual_override_cm` tersedia di method `refresh_snapshot`, tetapi belum terekspos melalui endpoint API (`twin.py` hanya memiliki `GET /v1/twin/{rw_id}` tanpa endpoint `POST`/`PATCH` untuk input manual operator).
6. **Risiko Teknis:** Operator BPBD belum dapat memasukkan estimasi manual tinggi genangan melalui API/Dashboard meskipun didokumentasikan di `README.md` dan `PROJECT_OVERVIEW.md`.
7. **Bukti Pemeriksaan:** `sprint-3/backend/app/services/digital_twin_service.py:36-115`, `sprint-3/backend/app/api/v1/twin.py:14-27`.
8. **Rekomendasi Perbaikan:** Dokumentasikan keterbatasan `estimasi_warga_terdampak == perangkat_aktif` dan ketiadaan endpoint input manual operator pada laporan validasi Digital Twin (`S4-05`), atau tambahkan endpoint override jika disetujui PM.
9. **Prioritas Perbaikan:** `Medium`

---

### Komponen 7: Emergency Push Notification (FCM/APNs)
1. **Nama Komponen:** `notification_stub`
2. **Lokasi Source Code:** `sprint-3/backend/app/services/notification_stub.py`, `sprint-3/mobile-app/lib/core/config.dart`
3. **Status Implementasi:** `MOCKED`
4. **Ringkasan Cara Kerja:** `trigger_emergency_hooks` hanya mencatat log (`logger.info`) dengan daftar hook `["digital_twin_engine", "routing_engine", "push_notification_fcm_apns"]` tanpa integrasi Firebase Admin SDK / APNs. Di sisi mobile (`config.dart:14-17`), `FCM_TOKEN` menggunakan default string `'fcm-not-configured'`.
5. **Masalah yang Ditemukan:** Tidak ada pengiriman push notification nyata ke perangkat warga (FR-03).
6. **Risiko Teknis:** Peringatan darurat tidak akan sampai secara *real-time* ke ponsel warga saat aplikasi tertutup.
7. **Bukti Pemeriksaan:** `sprint-3/backend/app/services/notification_stub.py:9-19`, `sprint-3/mobile-app/lib/core/config.dart:14-17`.
8. **Rekomendasi Perbaikan:** Tetap tandai sebagai batasan resmi (out-of-scope / stub) atau lengkapi dengan dokumentasi jelas di Sprint 4 agar tidak diklaim sebagai fitur aktif saat demo.
9. **Prioritas Perbaikan:** `Medium`

---

### Komponen 8: Frontend Dashboard BPBD
1. **Nama Komponen:** Web Command Dashboard Operator BPBD
2. **Lokasi Source Code:** `sprint-3/frontend-dashboard/src/` (`api/client.ts`, `pages/DashboardPage.tsx`, `components/*`, `hooks/*`, `config/rwOptions.ts`)
3. **Status Implementasi:** `UNVERIFIED`
4. **Ringkasan Cara Kerja:** Aplikasi React 18 + TypeScript + Vite + TanStack Query + React-Leaflet. Terhubung ke `/v1/hazards`, `/v1/twin/{rw_id}`, `/v1/routes/evacuation`, `/v1/admin/routes/segments`, `/v1/health`, `/v1/admin/reports`, serta aksi verifikasi (`PATCH /v1/admin/reports/{id}`) dan blokir/buka ruas manual (`POST/DELETE /v1/admin/routes/block`). Token operator disimpan di `window.sessionStorage` (`client.ts:30-41`).
5. **Masalah yang Ditemukan:**
   - `node_modules` tidak terpasang di workspace lokal sehingga `npm run lint` gagal (`'oxlint' is not recognized`) dan `npm run build` tidak dapat dijalankan pada audit ini.
   - Tidak terdapat unit/integration test otomatis (Vitest/Playwright/RTL) di `sprint-3/frontend-dashboard/`.
   - `DashboardPage.tsx:32` memanggil `useDigitalTwin(rw)` yang juga memanggil `fetchEvacuationRoutes(rw.lat, rw.lng)` secara periodik untuk pusat RW—berinteraksi dengan efek samping `pengguna_aktif += 1` di backend.
6. **Risiko Teknis:** Kualitas UI, *type-checking* TypeScript, dan integrasi API aktual pada build lokal belum terverifikasi.
7. **Bukti Pemeriksaan:** `sprint-3/frontend-dashboard/package.json:1-34`, `sprint-3/frontend-dashboard/src/api/client.ts:13-117`, output `npm run lint` (exit code 1, `oxlint` not recognized).
8. **Rekomendasi Perbaikan:** Jalankan `npm install`, `npm run lint`, `npm run build`, serta susun skenario pengujian integrasi manual/otomatis terhadap backend di Sprint 4 (`S4-04`).
9. **Prioritas Perbaikan:** `High`

---

### Komponen 9: Mobile App Warga & SOS Offline Sync
1. **Nama Komponen:** Aplikasi Mobile Warga (Flutter) & `OfflineQueueService`
2. **Lokasi Source Code:** `sprint-3/mobile-app/lib/`, `sprint-3/mobile-app/test/`
3. **Status Implementasi:** `IMPLEMENTED`
4. **Ringkasan Cara Kerja:** Menggunakan Riverpod, Dio, `flutter_map`, `geolocator`, `hive_flutter`, dan `connectivity_plus`. `HazardMapScreen` menampilkan peta bahaya dan tombol pencarian rute/SOS. `OfflineQueueService` menyimpan laporan `RoadReportPayload` ke Hive box (`offline_reports_box`) saat offline atau gagal jaringan (`isNetworkFailure`), lalu otomatis mem-flush antrean saat konektivitas kembali (`_handleConnectivity` -> `flush()`).
5. **Masalah yang Ditemukan:**
   - Pada audit ini, `flutter test` masih dalam tahap unduh/kompilasi dependensi (`task-77` belum selesai saat laporan ditulis) sehingga hasil eksekusi lokal belum tercatat `PASS` di sesi ini.
   - `SosReportModal` (`sos_report_modal.dart:54-56`) mengandalkan daftar segmen dari `_lastSession` (yang hanya terisi setelah pengguna menekan pencarian rute) atau input manual UUID segmen oleh warga—kurang praktis dalam kondisi darurat jika rute belum pernah dimuat.
   - Pengujian offline/sync (`offline_queue_service_test.dart`) masih menggunakan `_FakeReportRepository`, belum diuji terhadap backend nyata.
6. **Risiko Teknis:** Pengguna yang langsung membuka SOS tanpa mencari rute terlebih dahulu harus memasukkan UUID 36 karakter secara manual.
7. **Bukti Pemeriksaan:** `sprint-3/mobile-app/lib/data/services/offline_queue_service.dart:37-191`, `sprint-3/mobile-app/lib/presentation/widgets/sos_report_modal.dart:52-57, 190-257`, `sprint-3/mobile-app/test/offline_queue_service_test.dart:1-85`.
8. **Rekomendasi Perbaikan:** Verifikasi `flutter analyze` dan `flutter test`, uji skenario SOS offline-to-online terhadap backend nyata (`S4-06`), dan evaluasi UX pemilihan ruas terdekat di `SosReportModal`.
9. **Prioritas Perbaikan:** `High`

---

### Komponen 10: Load Testing (Locust)
1. **Nama Komponen:** Skrip Load Test Locust
2. **Lokasi Source Code:** `sprint-3/backend/loadtests/locustfile.py`
3. **Status Implementasi:** `UNVERIFIED`
4. **Ringkasan Cara Kerja:** Mendefinisikan `HyperEvacUser` untuk menguji beban `/v1/hazards`, `/v1/routes/evacuation`, `/v1/reports`, dan `/v1/health` menggunakan ID default dari `seed.sql`.
5. **Masalah yang Ditemukan:** `locust` tidak tercantum di `requirements.txt` maupun `requirements-dev.txt` (perlu dicek/dipasang terpisah) dan belum ada bukti hasil eksekusi load test.
6. **Risiko Teknis:** Klaim performa/SLA di bawah beban pengguna bersamaan belum terbukti.
7. **Bukti Pemeriksaan:** `sprint-3/backend/loadtests/locustfile.py:1-43`, `sprint-3/backend/requirements.txt:1-14`.
8. **Rekomendasi Perbaikan:** Jalankan skenario load test terbatas terhadap staging/lokal di Sprint 4 atau dokumentasikan sebagai non-blocking bila di luar scope.
9. **Prioritas Perbaikan:** `Medium`

---

### Komponen 11: CI/CD & Deployment Config
1. **Nama Komponen:** GitHub Actions APK Build & Vercel Rewrites
2. **Lokasi Source Code:** `.github/workflows/build-apk.yml`, `sprint-3/backend/vercel.json`, `sprint-3/backend/api/index.py`
3. **Status Implementasi:** `UNVERIFIED`
4. **Ringkasan Cara Kerja:** `build-apk.yml` memicu `flutter build apk --release --dart-define=API_BASE_URL=https://hyperevac-api.vercel.app/v1` secara manual (`workflow_dispatch`) dengan `working-directory: sprint-3/mobile-app`. `vercel.json` mengarahkan semua rute ke `api/index.py`.
5. **Masalah yang Ditemukan:** Deployment live (`hyperevac-api.vercel.app`, `hyperevac-dashboard.vercel.app`) dan artefak APK GitHub Actions tidak diuji konektivitasnya dalam audit lokal ini.
6. **Risiko Teknis:** Perubahan jalur folder (misal memindahkan `sprint-3/mobile-app` ke root) akan mematahkan `build-apk.yml` dan konfigurasi Vercel root directory.
7. **Bukti Pemeriksaan:** `.github/workflows/build-apk.yml:1-26`, `sprint-3/backend/vercel.json:1-8`.
8. **Rekomendasi Perbaikan:** Pertahankan lokasi folder kode di `sprint-3/` dan uji endpoint live / smoke test pada Sprint 4.
9. **Prioritas Perbaikan:** `Medium`

---

### Komponen 12: Dokumentasi Proyek (`README.md` & `PROJECT_OVERVIEW.md`)
1. **Nama Komponen:** Dokumentasi Root & Navigasi Berkas
2. **Lokasi Source Code:** `README.md`, `PROJECT_OVERVIEW.md`, `sprint-3/README.md`
3. **Status Implementasi:** `PARTIALLY IMPLEMENTED`
4. **Ringkasan Cara Kerja:** Menjelaskan arsitektur, fitur FR-01 s.d. FR-10, tech stack, dan tautan navigasi.
5. **Masalah yang Ditemukan:**
   - `README.md:31` menautkan `./docs/plans/` yang tidak ada di `docs/`.
   - `README.md:61-63` menautkan `./backend/`, `./frontend-dashboard/`, `./mobile-app/` di root, padahal folder tersebut berada di `sprint-3/`.
   - `PROJECT_OVERVIEW.md:24, 33-45, 87-105` masih merujuk struktur root (`backend/`, `frontend-dashboard/`, `mobile-app/`) dan `docs/Setup-Code/` (bukan `sprint-3/Setup-Code/`).
   - Sebaliknya, `sprint-3/README.md:31-37` sudah akurat mencerminkan struktur di bawah `sprint-3/`.
6. **Risiko Teknis:** Pengembang atau penguji baru akan tersesat mengikuti tautan mati di `README.md` dan `PROJECT_OVERVIEW.md`.
7. **Bukti Pemeriksaan:** `README.md:31, 61-63`, `PROJECT_OVERVIEW.md:24, 33-45`, `sprint-3/README.md:31-37`.
8. **Rekomendasi Perbaikan:** Sinkronkan seluruh tautan dan pohon direktori di `README.md` dan `PROJECT_OVERVIEW.md` pada work package `S4-09`.
9. **Prioritas Perbaikan:** `High`

---

## 3. Audit Keamanan & Kebersihan Konfigurasi

| Aspek | Hasil Pemeriksaan | Bukti Lokasi File | Catatan / Risiko |
|---|---|---|---|
| **File `.env` Terkomit** | Aman (tidak ada `.env` terkomit) | Hanya `.env.example` di `sprint-3/backend/`, `sprint-3/frontend-dashboard/`, `sprint-3/Setup-Code/` | Kebersihan Git terjaga. |
| **Hardcoded Secret / Password** | Aman pada production secret; ada default dev DB password di `config.py` & `docker-compose.yml` | `sprint-3/backend/app/core/config.py:8-9`, `sprint-3/Setup-Code/docker-compose.yml:9` | `operator_api_token` dan `auth_jwt_secret` default `""` di `config.py:22-24`. Default DB password `hyperevac_dev_pass` hanya untuk lokal, wajib di-override di produksi. |
| **Autentikasi & Otorisasi** | Diimplementasikan untuk endpoint `/admin/*` dan `/twin/*` | `sprint-3/backend/app/core/auth.py:77-104` | Mendukung static Bearer token (`hmac.compare_digest`) dan HS256 JWT. Jika `OPERATOR_API_TOKEN` diset tanpa `OPERATOR_USER_ID`, akses ditolak (`401`). |
| **Konfigurasi CORS** | Terbatas pada localhost secara default | `sprint-3/backend/app/core/config.py:25`, `sprint-3/backend/app/main.py:28-34` | Default `["http://localhost:5173", "http://127.0.0.1:5173"]`, `allow_credentials=True`, `allow_methods=["*"]`, `allow_headers=["*"]`. Untuk deployment Vercel dashboard, `CORS_ORIGINS` wajib diset di environment server. |
| **Penyimpanan Token Frontend** | Menggunakan `sessionStorage` | `sprint-3/frontend-dashboard/src/api/client.ts:13, 30-41` | Lebih aman daripada `localStorage` untuk sesi tab, namun rentan jika ada celah XSS. |

---

## 4. Hasil Validasi `plan.md` vs Kondisi Aktual Repository

### 4.1 Perbandingan Struktur Direktori
Usulan struktur di `plan.md` Bagian 11 menempatkan `docs/`, `sprint-1/`, `sprint-2/`, `sprint-3/`, `sprint-4/`, namun di workspace aktual seluruh kode aplikasi berada di dalam `sprint-3/`.

| Jalur Usulan `plan.md` (Bagian 11) | Kondisi Aktual Workspace | Penyesuaian yang Diperlukan |
|---|---|---|
| `backend/`, `frontend-dashboard/`, `mobile-app/`, `Setup-Code/` (dianggap di root pada prompt/README) | Berada di `sprint-3/backend/`, `sprint-3/frontend-dashboard/`, `sprint-3/mobile-app/`, `sprint-3/Setup-Code/` | **JANGAN memindahkan folder kode** dari `sprint-3/` karena `.github/workflows/build-apk.yml` (`working-directory: sprint-3/mobile-app`) dan konfigurasi Vercel bergantung pada jalur ini. |
| `docs/technical-audit/INITIAL-TECHNICAL-AUDIT.md` | Baru dibuat pada audit ini | Sesuai dengan `plan.md`. |
| `sprint-3/planning/`, `implementation/`, `integration/`, `SPRINT-3-REPORT.md` | **Tidak ada** di `sprint-3/` | Buat `sprint-3/SPRINT-3-REPORT.md` atau dokumentasi retrospektif ringan tanpa mengganggu folder kode di `sprint-3/`. |
| `sprint-4/` (`planning/`, `test-cases/`, `test-results/`, `bug-reports/`, `validation/`, `SPRINT-4-REPORT.md`) | **Belum ada** | Siap dibuat pada fase Sprint 4 Planning/Testing. |

### 4.2 Ketersediaan Prasyarat Sprint 4
- **Spesifikasi Sprint 1–2:** **Tersedia lengkap** (`sprint-1/USER-STORY.md`, `API-SPEC.md`, `FLOWCHART.md`, `DEPLOYMENT.md`, `UI-UX-WIREFRAME.md`, `sprint-2/CLASS-DAN-DATABASE.md`, `SEQUENCE-DIAGRAM.md`, `STATE-DIAGRAM.md`, `USE-CASE.md`, `CONTEXT-DIAGRAM.md`).
- **`SPRINT-3-REPORT.md`:** **Belum tersedia** di `sprint-3/`. Audit ini berfungsi mengisi gap baseline Sprint 3 tersebut.
- **Fixture & Data Uji:** Sebagian sudah ada di `sprint-3/Setup-Code/seed.sql`, `sprint-3/Setup-Code/aggregator/test_parse.py`, dan `sprint-3/backend/tests/`. Belum ada koleksi skenario pengujian terpadu (misal Postman/pytest integration suite untuk PostGIS nyata).

### 4.3 Realitas Teknis Ruang Lingkup Sprint 4 (`S4-01` s.d. `S4-09`)

| Work Package (`plan.md`) | Fondasi Kode Sprint 3 | Penyesuaian Strategi Pengujian Sprint 4 |
|---|---|---|
| **S4-01 Backend API Testing** | Fondasi endpoint lengkap (11 endpoint), tetapi test saat ini memakai fake DB/Redis. | Wajib ditambah pengujian terhadap PostgreSQL/PostGIS + Redis nyata (via Docker Compose) untuk memvalidasi query spasial dan error DB (`503`). |
| **S4-02 Data Aggregator Validation** | `DataAggregator` lengkap dengan retry & Redis fallback, plus CLI prototipe. | Uji dengan payload valid/invalid BMKG & USGS, simulasi timeout/partial failure, dan verifikasi flag `data_kedaluwarsa`. |
| **S4-03 Evacuation Routing Testing** | `RoutingEngine` (K-shortest paths, anti-bottleneck, vertical evacuation) tersedia. | Tambahkan skenario uji multi-rute, blokir manual, dan perhatikan efek samping kenaikan `pengguna_aktif` pada setiap request `GET`. |
| **S4-04 Frontend & Mobile Integration** | Kode UI lengkap, tetapi `frontend-dashboard` belum ter-install/build di lokal dan belum ada integration test. | Wajib jalankan `npm install` + `npm run build` di frontend, `flutter analyze` + `flutter test` di mobile, lalu uji koneksi ke backend lokal/live. |
| **S4-05 Digital Twin Validation** | `DigitalTwinService` tersedia (100% software-based). | Verifikasi kalkulasi snapshot dari curah hujan BMKG & laporan warga; catat ketiadaan endpoint input manual operator dan kesetaraan `estimasi_warga_terdampak == perangkat_aktif`. |
| **S4-06 SOS Offline & Sync Testing** | `OfflineQueueService` (Hive + `connectivity_plus`) tersedia & memiliki unit test fake. | Uji skenario offline → antre lokal → online → auto-sync terhadap backend nyata, termasuk penanganan duplikasi/error 4xx. |
| **S4-07 Security & Reliability Review** | Auth Bearer/JWT, CORS, `.env.example` tersedia. | Audit token operator, CORS origin untuk Vercel, validasi input, dan error handling `INTERNAL_SERVER_ERROR`. |
| **S4-08 Bug Fixing & Refinement** | Belum dijalankan. | Fokus pada temuan high/medium (efek samping `pengguna_aktif`, UX SOS tanpa rute, partial failure aggregator). |
| **S4-09 Documentation & Final Demo** | `README.md` & `PROJECT_OVERVIEW.md` masih memiliki tautan/path lama. | Perbaiki seluruh tautan path ke `sprint-3/...`, hapus tautan mati `./docs/plans/`, dan susun panduan demo yang dapat diulang. |

---

## 5. Gap Analysis Sprint 3 → Sprint 4 (Prioritas Tindak Lanjut)

1. **[HIGH] Pengujian Integrasi Backend–PostGIS–Redis Nyata:** Menghilangkan ketergantungan penuh pada `FakeSession`/`FakeRedis` agar query spasial (`ST_Intersects`, `ST_Contains`, `ST_Distance`, `ST_UnaryUnion`) terverifikasi nyata.
2. **[HIGH] Verifikasi Build & Integrasi Frontend Dashboard:** Menjalankan instalasi dependensi, lint, type-check, build Vite, dan pengujian integrasi UI dengan backend.
3. **[HIGH] Verifikasi Mobile App & Uji Offline-Sync End-to-End:** Memastikan `flutter test` & `flutter analyze` lulus serta menguji alur SOS offline-ke-online terhadap API nyata.
4. **[HIGH] Efek Samping `pengguna_aktif` pada `GET /v1/routes/evacuation`:** Meninjau dan menguji dampak penambahan counter pada setiap pemanggilan endpoint `GET` (termasuk dari polling dashboard).
5. **[HIGH] Sinkronisasi Dokumentasi (`README.md`, `PROJECT_OVERVIEW.md`):** Memperbaiki seluruh jalur folder yang masih menunjuk root/path lama agar selaras dengan struktur aktual `sprint-3/`.
6. **[MEDIUM] Konsolidasi Status `notification_stub.py` & Input Manual Digital Twin:** Mendokumentasikan secara eksplisit sebagai batasan/stub pada laporan Sprint 4 atau menjadwalkan penyempurnaan terbatas jika disetujui PM.
