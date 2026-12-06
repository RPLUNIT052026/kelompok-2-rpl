# Rencana Eksekusi Sprint 4 — HyperEvac System
**System Testing, Validation, Refinement, and Demonstration**

**Repository:** `RPLUNIT052026/kelompok-2-rpl` (branch `main`)  
**Tanggal Penyusunan:** 2026-12-06  
**Dokumen Acuan:** `docs/technical-audit/INITIAL-TECHNICAL-AUDIT.md`, `plan.md` (Bagian 8, 11, 12)  
**Status Dokumen:** Siap Ditinjau (Menunggu Persetujuan sebelum Eksekusi Pengujian)

---

## 1. Strategi & Ruang Lingkup Sprint 4

Sprint 4 berfokus pada **VERIFY** — menguji, memvalidasi, memperbaiki bug prioritas tinggi/menengah yang disetujui, serta menyusun dokumentasi dan skenario demonstrasi yang dapat diulang berdasarkan bukti aktual.

**Sprint Goal:** Menghasilkan prototipe teruji end-to-end (Backend + PostGIS + Redis, Frontend Dashboard, Mobile App Flutter), dengan seluruh temuan bug terdokumentasi, perbaikan terverifikasi melalui *regression test*, dan panduan demo yang akurat sesuai kondisi implementasi.

> **Aturan Struktur Repository:** Seluruh *source code* aplikasi (`sprint-3/backend/`, `sprint-3/frontend-dashboard/`, `sprint-3/mobile-app/`, `sprint-3/Setup-Code/`) **dipertahankan di dalam direktori `sprint-3/`** dan tidak dipindahkan agar pipeline CI/CD APK (`.github/workflows/build-apk.yml`) dan konfigurasi deployment Vercel (`sprint-3/backend/vercel.json`) tetap utuh. Seluruh artefak perencanaan, kasus uji, hasil pengujian, laporan bug, dan validasi Sprint 4 disimpan di bawah `sprint-4/`.

### Pemetaan Work Package (`S4-01` s.d. `S4-09`) Terhadap Temuan Audit

| Work Package | Ruang Lingkup & Penyesuaian dari Audit (`INITIAL-TECHNICAL-AUDIT.md`) | Target Artefak Output |
|---|---|---|
| **S4-01 — Backend API Testing** | Memvalidasi seluruh 11 endpoint `/v1` tidak hanya dengan *in-memory fakes* (`FakeSession`/`FakeRedis`), tetapi juga terhadap instance **PostgreSQL 16 + PostGIS 3.4 & Redis 7 nyata** via `sprint-3/Setup-Code/docker-compose.yml` (uji query spasial `ST_Contains`, `ST_Distance`, `ST_Intersects`, `ST_UnaryUnion`, `INSERT ... ON CONFLICT`, error `422/401/404`, serta simulasi DB/Redis down `503`/`degraded`). | `sprint-4/test-results/S4-01-api-results.md` |
| **S4-02 — Data Aggregator Validation** | Menguji `DataAggregator` (`sprint-3/backend/app/services/aggregator.py`) menggunakan fixture valid/invalid BMKG & USGS, simulasi timeout/retry (`2**retry_count`), skenario *partial failure* (salah satu sumber gagal), penandaan `data_kedaluwarsa`, serta pencatatan perbedaan dengan prototipe Siklus 1 (`fetch_bmkg.py`) dan risiko scheduler serverless Vercel. | `sprint-4/test-results/S4-02-aggregator-results.md` |
| **S4-03 — Evacuation Routing Testing** | Menguji `RoutingEngine` (`sprint-3/backend/app/services/routing_engine.py`) pada data `seed.sql` Kota Langsa: rute normal, penghindaran hazard `SIAGA`/`AWAS`, blokir manual operator, logika *anti-bottleneck* (`> 0.8 * kapasitas_maks`), kondisi buntu (`evakuasi_vertikal: true`, `alert_sar: true`), serta mengukur dampak efek samping `pengguna_aktif += 1`. | `sprint-4/test-results/S4-03-routing-results.md` |
| **S4-04 — Frontend & Mobile Integration Testing** | Menjalankan `npm install`, `npm run lint` (`oxlint`), dan `npm run build` (`tsc -b && vite build`) pada `sprint-3/frontend-dashboard/` yang sebelumnya `UNVERIFIED`, menguji koneksi UI ke backend (state data, kosong, error jaringan), serta menjalankan `flutter analyze` dan `flutter test` pada `sprint-3/mobile-app/`. | `sprint-4/test-results/S4-04-integration-results.md` |
| **S4-05 — Digital Twin Validation** | Menguji `GET /v1/twin/{rw_id}` (`DigitalTwinService`) untuk konsistensi kalkulasi `tinggi_genangan_cm` dari curah hujan + laporan warga koreksi (`+5 cm` per laporan), kejelasan timestamp & sumber data, serta mendokumentasikan kesetaraan `estimasi_warga_terdampak == perangkat_aktif` dan belum tereksposnya endpoint input manual `manual_override_cm`. | `sprint-4/validation/S4-05-digital-twin-validation.md` |
| **S4-06 — SOS Offline & Synchronization Testing** | Menguji alur pelaporan SOS di `sprint-3/mobile-app/` (`OfflineQueueService` + Hive `offline_reports_box` + `connectivity_plus`): pengiriman online langsung, penyimpanan lokal saat offline, *auto-sync* saat koneksi pulih terhadap backend nyata, penanganan error `4xx`, dan pencegahan duplikasi. | `sprint-4/test-results/S4-06-sos-sync-results.md` |
| **S4-07 — Security & Reliability Review** | Audit keamanan langsung: proteksi token Bearer/JWT pada `/admin/*` & `/twin/*`, verifikasi `CORS_ORIGINS`, pengecekan tidak adanya secret/`.env` terkomit, sanitasi pesan error `INTERNAL_SERVER_ERROR` (500), serta evaluasi penyimpanan token di `sessionStorage` frontend. | `sprint-4/validation/S4-07-security-reliability.md` |
| **S4-08 — Bug Fixing & Refinement** | Perbaikan terarah untuk kandidat bug/refinement hasil audit yang disetujui PM, diikuti *regression test* pada pytest, frontend build, dan Flutter test. | `sprint-4/bug-reports/BUG-REGISTER.md` |
| **S4-09 — Documentation & Final Demonstration** | Sinkronisasi tautan direktori `README.md`, `PROJECT_OVERVIEW.md`, dan komentar `schema.sql` ke jalur aktual `sprint-3/...`, penyusunan skenario demo berulang (*repeatable demo script*), daftar *Known Limitations*, serta laporan akhir `sprint-4/SPRINT-4-REPORT.md`. | `sprint-4/SPRINT-4-REPORT.md`, `sprint-4/validation/DEMO-CHECKLIST.md` |

---

## 2. Pembagian Tugas, PIC, dan Definition of Ready / Done

Mengacu pada struktur tim di `plan.md` Bagian 4:
- **Raihan Noor** — *Project Manager*: Koordinasi, prioritas bug, validasi requirement, dokumentasi akhir, dan persetujuan perubahan.
- **Muhammad Najwan Jabir A.** — *Backend Developer*: Pengujian & perbaikan API, PostgreSQL/PostGIS, Redis, DataAggregator, RoutingEngine, Digital Twin, dan keamanan backend.
- **Deby Syahdan** — *Mobile Developer*: Pengujian `flutter analyze`/`flutter test`, verifikasi integrasi mobile–backend, pengujian SOS offline-sync Hive, dan evaluasi UX `SosReportModal`.
- **M. Julian Saputra** — *Frontend Developer*: Instalasi, lint, build `frontend-dashboard`, pengujian integrasi dashboard–backend, state error/kosong, dan verifikasi tampilan demo.

### Matriks PIC, Definition of Ready (DoR), dan Definition of Done (DoD) per Work Package

| ID | Work Package | PIC Utama | Pendukung | Definition of Ready (DoR) | Definition of Done (DoD) |
|---|---|---|---|---|---|
| **S4-01** | Backend API Testing | Muhammad Najwan Jabir A. | Raihan Noor | Docker Desktop/Engine tersedia; `TEST-CASES-MASTER.md` disetujui; `schema.sql` & `seed.sql` siap dimuat. | Seluruh `TC-API-01` s.d. `TC-API-08` dieksekusi pada PostGIS/Redis nyata & unit suite; hasil aktual dan log tercatat. |
| **S4-02** | Data Aggregator Validation | Muhammad Najwan Jabir A. | Raihan Noor | Fixture payload BMKG/USGS valid & invalid siap; Redis test aktif. | Seluruh `TC-AGG-01` s.d. `TC-AGG-05` dieksekusi; perilaku *partial failure* & flag `data_kedaluwarsa` terdokumentasi dengan bukti. |
| **S4-03** | Evacuation Routing Testing | Muhammad Najwan Jabir A. | M. Julian Saputra | Data graf `seed.sql` (RW 05, 06, 07) termuat di PostGIS; skenario hazard/blokir siap. | Seluruh `TC-RTE-01` s.d. `TC-RTE-05` dieksekusi; perilaku anti-bottleneck, vertical evacuation, & batasan akademis tercatat. |
| **S4-04** | Frontend & Mobile Integration | M. Julian Saputra (Web), Deby Syahdan (Mobile) | Muhammad Najwan Jabir A. | Node.js/npm & Flutter SDK terpasang; backend lokal atau staging dapat diakses. | `npm run lint` & `npm run build` lulus; `flutter analyze` & `flutter test` lulus; `TC-INT-01` s.d. `TC-INT-05` tercatat dengan bukti. |
| **S4-05** | Digital Twin Validation | Muhammad Najwan Jabir A. | M. Julian Saputra | Token operator tersedia; data curah hujan & laporan warga uji siap. | Seluruh `TC-DTW-01` s.d. `TC-DTW-03` lulus; rumus, sumber data, timestamp, & keterbatasan software-based terdokumentasi. |
| **S4-06** | SOS Offline & Sync Testing | Deby Syahdan | Muhammad Najwan Jabir A. | Build/test environment Flutter siap; endpoint `POST /v1/reports` aktif. | Seluruh `TC-SOS-01` s.d. `TC-SOS-04` lulus; status lokal vs server terverifikasi tanpa klaim palsu sebelum konfirmasi API. |
| **S4-07** | Security & Reliability Review | Muhammad Najwan Jabir A. | Raihan Noor | Checklist keamanan (`TC-SEC-01` s.d. `TC-SEC-04`) siap; akses config/env tersedia. | Seluruh skenario auth, CORS, secret scan, dan error sanitization diperiksa; temuan diprioritaskan. |
| **S4-08** | Bug Fixing & Refinement | Sesuai komponen bug (Najwan / Deby / Julian) | Raihan Noor (Approval) | Bug tercatat di `BUG-REGISTER.md` dengan severity & root cause; persetujuan PM diperoleh. | Perbaikan diterapkan terbatas pada scope yang disetujui, *regression test* lulus tanpa regresi baru. |
| **S4-09** | Documentation & Final Demo | Raihan Noor | Seluruh Tim | Hasil `S4-01` s.d. `S4-08` lengkap dan terverifikasi. | `README.md`, `PROJECT_OVERVIEW.md`, `DEMO-CHECKLIST.md`, & `SPRINT-4-REPORT.md` selesai dan direview PM. |

---

## 3. Daftar Kandidat Bug / Refinement (`S4-08`) dari Temuan Audit

Berdasarkan `docs/technical-audit/INITIAL-TECHNICAL-AUDIT.md`, berikut kandidat bug dan penyempurnaan yang dijadwalkan untuk dievaluasi dan diperbaiki pada tahap `S4-08` (setelah fase pengujian awal `S4-01` s.d. `S4-07` mengonfirmasi perilakunya):

| ID Kandidat | Severity | Komponen & Lokasi | Deskripsi Masalah (Temuan Audit) | Rencana Perbaikan / Refinement | PIC |
|---|---|---|---|---|---|
| **BUG-01** | `High` | `RoutingEngine` (`sprint-3/backend/app/services/routing_engine.py:97-99`) & `DashboardPage.tsx:32` | Setiap pemanggilan `GET /v1/routes/evacuation` menaikkan `segment.pengguna_aktif += 1` tanpa mekanisme *decrement*/TTL atau mode *read-only*, sehingga polling dashboard atau refresh berulang membuat beban ruas melebihi `kapasitas_maks` secara artifisial. | Tambahkan parameter query opsional (mis. `simulate_load: bool = false` atau `readonly: bool = true` untuk dashboard/preview, atau mekanisme reset/cap aman) sehingga polling dashboard tidak mengotori counter kapasitas ruas, sambil mempertahankan simulasi anti-bottleneck saat diuji eksplisit. | Muhammad Najwan Jabir A. |
| **BUG-02** | `High` | `DataAggregator` (`sprint-3/backend/app/services/aggregator.py:372-406`) & `vercel.json` | (1) `fallbackToCache` menandai seluruh RW `data_kedaluwarsa = True` meskipun hanya salah satu sumber (`bmkg` atau `usgs`) yang gagal (*partial failure*). (2) Pada deployment serverless Vercel, `APScheduler` di `lifespan` tidak menjamin eksekusi periodik stabil. | Perjelas metadata status per sumber (`bmkg_status`, `usgs_status`) pada respons/cache saat *partial failure* sehingga data sumber yang sukses tetap terbaca statusnya, dan sediakan endpoint/mekanisme pemicu refresh terkontrol (cron-compatible) jika diperlukan untuk deployment serverless. | Muhammad Najwan Jabir A. |
| **BUG-03** | `High` | `SosReportModal` (`sprint-3/mobile-app/lib/presentation/widgets/sos_report_modal.dart:52-57`) | Daftar segmen jalan pada modal SOS bergantung pada `_lastSession` (hanya terisi setelah pengguna mencari rute) atau memaksa warga mengetik UUID 36 karakter secara manual saat kondisi darurat. | Evaluasi dan tingkatkan UX pemilihan segmen jalan pada `SosReportModal`: muat daftar segmen ruas terdekat / daftar segmen dari endpoint atau fallback daftar ruas RW aktif agar warga tidak perlu mengetik UUID manual saat mengirim SOS sebelum mencari rute. | Deby Syahdan |
| **BUG-04** | `High` | Dokumentasi Root (`README.md:31,61-63`, `PROJECT_OVERVIEW.md:24,33-45`, `schema.sql:3`) | Tautan direktori di `README.md` dan `PROJECT_OVERVIEW.md` masih menunjuk `./backend/`, `./frontend-dashboard/`, `./mobile-app/`, `docs/Setup-Code/`, serta `./docs/plans/` yang tidak ada; header `schema.sql` juga menyebut jalur lama. | Sinkronkan seluruh tautan dan pohon direktori di `README.md`, `PROJECT_OVERVIEW.md`, dan komentar `schema.sql` ke jalur aktual `sprint-3/...`, serta hapus tautan mati `./docs/plans/`. | Raihan Noor |

*(Catatan: Bug baru yang ditemukan selama eksekusi `TC-API-*` s.d. `TC-SEC-*` akan ditambahkan ke `sprint-4/bug-reports/BUG-REGISTER.md` dengan klasifikasi `Critical` / `High` / `Medium` / `Low`.)*

---

## 4. Batasan Resmi (*Known Limitations*)

Batasan berikut harus dinyatakan secara transparan dalam seluruh laporan pengujian dan demonstrasi Sprint 4 (tidak boleh diklaim sebagai fitur produksi aktif):

1. **Emergency Push Notification (`notification_stub.py` & `config.dart`):**
   - Komponen `sprint-3/backend/app/services/notification_stub.py` berstatus **`MOCKED`** — hanya mencatat log (`logger.info`) dengan daftar hook tanpa integrasi nyata ke Firebase Cloud Messaging (FCM) maupun Apple Push Notification service (APNs).
   - Di sisi mobile (`sprint-3/mobile-app/lib/core/config.dart`), `FCM_TOKEN` menggunakan nilai default `'fcm-not-configured'`. Sistem tidak mengirimkan *push notification* nyata ke perangkat warga saat aplikasi tertutup.
2. **Keterbatasan Akademis Rute Evakuasi (`RoutingEngine`):**
   - Pengujian dan demonstrasi akademik menggunakan data geometri ilustratif (`sprint-3/Setup-Code/seed.sql`, Kota Langsa) dan **tidak membuktikan kelayakan atau keamanan rute untuk keadaan darurat nyata**.
   - Validasi lapangan, kelengkapan peta jalan resmi, kondisi struktur fisik jalan, serta otorisasi BPBD/otoritas kebencanaan tetap diperlukan sebelum penggunaan operasional.
3. **Digital Twin 100% Software-Based (`DigitalTwinService`):**
   - Tidak ada integrasi perangkat keras/sensor IoT fisik; `tinggi_genangan_cm` dihitung dari estimasi curah hujan dan laporan warga.
   - `estimasi_warga_terdampak` saat ini disetarakan 1:1 dengan `perangkat_aktif` (24 jam terakhir).
   - Parameter `manual_override_cm` tersedia pada level service, namun belum terekspos sebagai endpoint API/UI operator.
4. **Load Testing (`locustfile.py`):**
   - Skrip `sprint-3/backend/loadtests/locustfile.py` merupakan uji beban dasar dengan ID statis dari `seed.sql` dan tidak mencerminkan kapasitas skala kota penuh.

---

## 5. Matriks Acceptance Criteria Sprint 4 (`AC-01` s.d. `AC-10`)

Mengacu pada `plan.md` Bagian 8.3, berikut target terukur dan bukti wajib untuk setiap kriteria kelulusan Sprint 4:

| ID | Kriteria (`plan.md`) | Target Terukur | Jenis Bukti Wajib |
|---|---|---|---|
| **AC-01** | Endpoint inti memiliki hasil pengujian yang terdokumentasi | 100% dari 11 endpoint `/v1` (`TC-API-01` s.d. `TC-API-08`) teruji pada PostgreSQL/PostGIS & Redis nyata + unit suite, dengan status code dan payload error terdokumentasi. | Log output `pytest` / integration runner & tabel hasil di `S4-01-api-results.md`. |
| **AC-02** | Data aggregator diuji dengan input valid dan tidak valid | Minimal 5 skenario (`TC-AGG-01` s.d. `TC-AGG-05`) mencakup payload valid BMKG/USGS dan payload rusak/invalid berhasil diverifikasi tanpa unhandled crash. | Sampel input/output JSON uji & log di `S4-02-aggregator-results.md`. |
| **AC-03** | Skenario kegagalan sumber data diuji | Timeout/retry, *partial failure* (1 sumber gagal), serta fallback cache Redis + flag `data_kedaluwarsa` teruji dan tercatat perilakunya. | Log retry/fallback & inspeksi key Redis di `S4-02-aggregator-results.md`. |
| **AC-04** | Routing diuji pada skenario jalan normal dan berbahaya | Seluruh 5 skenario (`TC-RTE-01` s.d. `TC-RTE-05`: normal, hazard `SIAGA/AWAS`, blokir manual, anti-bottleneck, dan buntu/vertical fallback) teruji pada graf `seed.sql`. | JSON respons rute, screenshot peta, & catatan batasan di `S4-03-routing-results.md`. |
| **AC-05** | Dashboard dan mobile diuji terhadap backend | `npm run lint` & `npm run build` lulus (`0` error); `flutter analyze` & `flutter test` lulus; UI Dashboard & Mobile terverifikasi terhubung ke API `/v1` (termasuk state kosong/error). | Output terminal lint/build/test & screenshot UI di `S4-04-integration-results.md`. |
| **AC-06** | SOS diuji sesuai kemampuan offline/sinkronisasi yang benar-benar tersedia | Alur online, penyimpanan lokal Hive saat offline, auto-sync saat koneksi pulih, serta pencegahan duplikasi/error `4xx` (`TC-SOS-01` s.d. `TC-SOS-04`) terverifikasi. | Log status antrean Hive, respons API `POST /v1/reports`, & laporan `S4-06-sos-sync-results.md`. |
| **AC-07** | Digital Twin membedakan data aktual, laporan, estimasi, dan simulasi | Snapshot `/v1/twin/{rw_id}` (`TC-DTW-01` s.d. `TC-DTW-03`) menampilkan timestamp, sumber data, dan label estimasi/simulasi secara jelas tanpa klaim sensor IoT fisik. | Contoh JSON snapshot & analisis di `S4-05-digital-twin-validation.md`. |
| **AC-08** | Bug critical dan high ditangani atau dicatat sebagai blocker dengan alasan | 100% temuan `Critical` dan `High` (termasuk `BUG-01` s.d. `BUG-04` yang disetujui) diperbaiki dan lulus *regression test*, atau dicatat resmi dengan alasan teknis jika ditunda. | `BUG-REGISTER.md`, diff/commit perbaikan, & bukti regression test. |
| **AC-09** | Dokumentasi sesuai dengan kondisi implementasi | `README.md`, `PROJECT_OVERVIEW.md`, dan dokumentasi Sprint 4 tidak memiliki tautan mati dan mencerminkan struktur aktual `sprint-3/` serta status `MOCKED` pada notifikasi. | Hasil verifikasi tautan & dokumen final di `SPRINT-4-REPORT.md`. |
| **AC-10** | Demo dapat diulang mengikuti panduan | Panduan demo langkah demi langkah (`DEMO-CHECKLIST.md`) diuji ulang dari awal hingga akhir (dry-run) dengan hasil konsisten tanpa langkah tersembunyi. | `DEMO-CHECKLIST.md` bertanda cek lengkap + bukti screenshot demo. |
