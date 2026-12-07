# Laporan Sprint 2 — Initial Development

**HyperEvac System**  
**Periode:** Oktober 2026  
**Metodologi:** Model Spiral — Siklus 2 (*System Design and Architecture*)  
**Status:** Selesai dengan catatan pemetaan artefak lintas direktori

---

## 1. Sprint Goal

Menetapkan rancangan sistem HyperEvac secara konsisten, mencakup batas sistem, aktor, use case, model kelas dan basis data, alur interaksi, kontrak API/database, serta prototipe awal agregasi data BMKG sebagai bukti kelayakan awal.

## 2. Sprint Backlog Sprint 2

| ID | Pekerjaan | Output / Bukti | Status |
|---|---|---|---|
| S2-01 | Pemodelan konteks dan batas sistem | [CONTEXT-DIAGRAM.md](./CONTEXT-DIAGRAM.md) | Selesai |
| S2-02 | Pemodelan use case dan aktor | [USE-CASE.md](./USE-CASE.md) | Selesai |
| S2-03 | Pemodelan class dan model data | [CLASS-DAN-DATABASE.md](./CLASS-DAN-DATABASE.md) | Selesai |
| S2-04 | Pemodelan alur interaksi | [SEQUENCE-DIAGRAM.md](./SEQUENCE-DIAGRAM.md) | Selesai |
| S2-05 | Pemodelan keadaan sistem | [STATE-DIAGRAM.md](./STATE-DIAGRAM.md) | Selesai |
| S2-06 | Kontrak REST API target | [API-SPEC.md](../sprint-1/API-SPEC.md) | Selesai |
| S2-07 | Kontrak model database target | [CLASS-DAN-DATABASE.md](./CLASS-DAN-DATABASE.md) dan [schema.sql](../sprint-3/Setup-Code/schema.sql) | Selesai |
| S2-08 | Prototipe awal pengambilan dan parser data BMKG | [fetch_bmkg.py](../sprint-3/Setup-Code/aggregator/fetch_bmkg.py) | Selesai sebagai artefak lintas Sprint 1–2 |
| S2-09 | Pengujian parser dan fallback cache awal | [test_parse.py](../sprint-3/Setup-Code/aggregator/test_parse.py) | Selesai, **10 passed** |
| S2-10 | DDL skema data awal | [schema.sql](../sprint-3/Setup-Code/schema.sql) | Selesai pada fase implementasi lanjutan |

---

## 3. Development Documentation

### 3.1 Modul tahap awal

#### Aggregator BMKG

Prototipe [`fetch_bmkg.py`](../sprint-3/Setup-Code/aggregator/fetch_bmkg.py) merupakan bukti implementasi awal modul agregasi. Modul ini mencakup:

- pengambilan gempa terbaru dari endpoint BMKG;
- pengambilan prakiraan cuaca berdasarkan kode wilayah administrasi `adm4`;
- normalisasi data gempa dan cuaca menjadi dataclass;
- penilaian heuristik `AMAN`, `WASPADA`, dan `SIAGA`;
- retry dengan exponential backoff;
- penyimpanan cache file lokal;
- fallback ke cache terakhir apabila sumber jaringan gagal;
- keluaran tabel CLI atau JSON;
- atribusi sumber BMKG.

Prototipe ini secara eksplisit merupakan referensi Siklus 1 dan **bukan sistem peringatan resmi**.

#### Kontrak API

Kontrak REST pada [`API-SPEC.md`](../sprint-1/API-SPEC.md) mendefinisikan endpoint target untuk hazard, routing, laporan, perangkat, kontrol operator, Digital Twin, dan health check. Kontrak ini menjadi dasar sinkronisasi desain dan implementasi backend pada Sprint 3.

#### Model database

[`CLASS-DAN-DATABASE.md`](./CLASS-DAN-DATABASE.md) mendefinisikan entitas dan relasi sistem, sedangkan [`schema.sql`](../sprint-3/Setup-Code/schema.sql) merupakan DDL PostgreSQL/PostGIS yang merealisasikan model tersebut dengan PostGIS SRID 4326.

Entitas kunci meliputi `rw`, `hazard`, `digital_twin`, `road_segment`, `evacuation_route`, `perangkat_warga`, dan `road_report`.

### 3.2 Lokasi source code dan bukti commit

Seluruh kode implementasi ditempatkan pada struktur aktual `sprint-3/` agar tidak bercampur dengan artefak desain. Artefak yang relevan dengan Sprint 2 adalah:

- [`sprint-3/Setup-Code/aggregator/fetch_bmkg.py`](../sprint-3/Setup-Code/aggregator/fetch_bmkg.py)
- [`sprint-3/Setup-Code/aggregator/test_parse.py`](../sprint-3/Setup-Code/aggregator/test_parse.py)
- [`sprint-3/Setup-Code/schema.sql`](../sprint-3/Setup-Code/schema.sql)
- [`sprint-3/Setup-Code/docker-compose.yml`](../sprint-3/Setup-Code/docker-compose.yml)
- [`sprint-3/Setup-Code/README.md`](../sprint-3/Setup-Code/README.md)

Untuk rekam jejak commit Git pada lingkungan dengan Git tersedia, jalankan:

```bash
git log --oneline --decorate
git rev-parse HEAD
git status --short
```

Repository juga menyimpan bukti hasil pengujian pada [`TEST-EXECUTION-LOG.md`](../sprint-4/test-results/TEST-EXECUTION-LOG.md). Hash commit tidak ditulis secara manual pada laporan ini agar tidak berisiko menjadi referensi yang tidak diverifikasi.

---

## 4. Testing Report Awal

### 4.1 Lingkup pengujian

Pengujian awal dilakukan oleh `test_parse.py` secara *offline* menggunakan data contoh dan pengganti HTTP. Pengujian tidak mengandalkan koneksi internet.

Pengujian mencakup:

- parsing data gempa;
- parsing data cuaca;
- ambang tingkat bahaya gempa;
- potensi tsunami;
- data cuaca kosong;
- nilai curah hujan `None`;
- retry lalu sukses;
- kegagalan jaringan dengan fallback cache;
- kegagalan jaringan tanpa cache.

### 4.2 Hasil

Rekap eksekusi yang terdokumentasi pada Sprint 4:

```text
$ cd sprint-3/Setup-Code/aggregator
$ python -m pytest -v

collected 10 items
10 passed in 0.13s
AGG_CLI_EXIT=0
```

| Suite | Hasil |
|---|---|
| Gempa | Lulus |
| Cuaca | Lulus |
| Retry dan fallback cache | Lulus |
| Kasus struktur data salah | Lulus |
| Kasus data kosong/tidak tersedia | Lulus |

Status ringkas: **10 PASS / 0 FAIL**.

### 4.3 Temuan awal dan daftar bug

| Temuan | Dampak | Status/respons awal |
|---|---|---|
| Struktur JSON API dapat berubah atau tidak lengkap | Parser dapat gagal bila respons tidak sesuai format yang diharapkan | Penanganan defensif dan test untuk struktur salah sudah ada |
| API publik dapat timeout atau turun | Agregasi prototipe kehilangan data | Retry dan cache file lokal ditambahkan |
| Cache dapat rusak atau tidak ada | Fallback tidak dapat dilakukan | Cache rusak ditangani sebagai kegagalan dan tanpa cache akan mengembalikan `RuntimeError` |
| Ambang bahaya merupakan heuristik | Tidak boleh diklaim sebagai standar peringatan resmi | Dipertahankan sebagai prototipe dengan catatan BMKG/standar darurat resmi |
| Lokasi database dan prototipe awal dipisah | Risiko artefak dianggap hilang atau tidak dalam Sprint 2 | Ditangani melalui laporan ini dan tautan lintas direktori |

Tidak ada register bug sumber-kode Sprint 2 terpisah yang belum diringkas. Temuan bug implementasi yang lebih lengkap dicatat pada [`BUG-REPORT.md`](../sprint-4/bug-reports/BUG-REPORT.md) sebagai hasil pengujian berikutnya.

---

## 5. Progress Report

| Target Sprint 2 | Realisasi | Status | Bukti |
|---|---|---|---|
| Context diagram | Rancangan konteks dan batas sistem dibuat | Selesai | [CONTEXT-DIAGRAM.md](./CONTEXT-DIAGRAM.md) |
| Use case | Aktor, use case, dan perilaku sistem dibuat | Selesai | [USE-CASE.md](./USE-CASE.md) |
| Class dan database | Entitas spasial dan relasi dirancang | Selesai | [CLASS-DAN-DATABASE.md](./CLASS-DAN-DATABASE.md) |
| Sequence dan state | Alur interaksi dan status kritis dimodelkan | Selesai | [SEQUENCE-DIAGRAM.md](./SEQUENCE-DIAGRAM.md), [STATE-DIAGRAM.md](./STATE-DIAGRAM.md) |
| Kontrak API | Endpoint dan payload target terdokumentasi | Selesai | [API-SPEC.md](../sprint-1/API-SPEC.md) |
| Kontrak database | Model target dan DDL PostGIS disiapkan | Selesai dengan lokasi implementasi pada Sprint 3 | [schema.sql](../sprint-3/Setup-Code/schema.sql) |
| Prototipe awal fetch BMKG | Parser, retry, dan cache prototipe tersedia | Selesai | [fetch_bmkg.py](../sprint-3/Setup-Code/aggregator/fetch_bmkg.py) |
| Pengujian awal | 10 unit test parser/fallback lulus | Selesai | [test_parse.py](../sprint-3/Setup-Code/aggregator/test_parse.py) |
| Sprint backlog dan progress report | Dokumen sprint dibuat pada perbaikan ini | Selesai | Berkas ini |

Kesimpulan: target desain dan bukti kelayakan awal Sprint 2 telah terpenuhi. Dua artefak implementasi — `schema.sql` dan `fetch_bmkg.py` — secara fisik berada pada `sprint-3/Setup-Code/` mengikuti struktur implementasi aktual repository, bukan hilang dan bukan duplikat dokumen.

---

## 6. Pemetaan Model Spiral ke Checklist Panduan

| Tahap Spiral | Pemetaan pada Sprint 2 | Bukti |
|---|---|---|
| **Communication** | Validasi kebutuhan, aktor, use case, dan API target | Dokumen use case/context/API |
| **Planning** | Penentuan target pemodelan dan prototipe awal | Sprint backlog bagian atas |
| **Risk Analysis** | Mitigasi risiko API BMKG down/timeout dan konsistensi payload | Retry, fallback cache, serta catatan mitigasi pada source code |
| **Engineering** | Rancangan class/database, alur sequence/state, prototipe parser | Diagram UML dan prototipe CLI |
| **Construction and Release** | DDL dan release prototipe tetap direferensikan sebagai artefak implementasi awal | `sprint-3/Setup-Code/` |
| **Evaluation** | Hasil uji unit, temuan awal, target vs realisasi | Testing dan progress report |

Pemetaan ini memenuhi alur siklus Sprint 2 pada panduan: analisis risiko, desain, rekayasa/purwarupa terbatas, evaluasi, serta persiapan referensi ke siklus berikutnya.

---

## 7. Bukti Demo / Prototype

Bukti prototipe dapat ditunjukkan melalui tiga jalur:

1. **Eksekusi CLI lokal**

   Jalankan dari `sprint-3/Setup-Code/`:

   ```bash
   python aggregator/fetch_bmkg.py --adm4 31.71.03.1001 --skip-cuaca
   python aggregator/fetch_bmkg.py --adm4 31.71.03.1001 --json
   python aggregator/fetch_bmkg.py --help
   ```

   Sumber implementasi: [`fetch_bmkg.py`](../sprint-3/Setup-Code/aggregator/fetch_bmkg.py).

2. **Unit test prototipe**

   ```bash
   cd sprint-3/Setup-Code/aggregator
   python -m pytest -v
   ```

   Bukti hasil: **10 passed** pada [`TEST-EXECUTION-LOG.md`](../sprint-4/test-results/TEST-EXECUTION-LOG.md).

3. **Demo/tautan produk lanjutan**

   - [Backend API dan Swagger](https://hyperevac-api.vercel.app/docs)
   - [Web Dashboard BPBD](https://hyperevac-dashboard.vercel.app/)
   - [Panduan Build dan Download APK Mobile](../sprint-3/README.md)
   - [Checklist Demonstrasi berulang](../sprint-4/validation/DEMO-CHECKLIST.md)

Tautan tag/release GitHub atau screenshot produk Sprint 2 belum tersedia sebagai artefak terpisah pada repository saat laporan ini dibuat. Buktinya dicatat sebagai source code, output test terverifikasi, dan tautan deployment produk pada siklus implementasi berikutnya.
