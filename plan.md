# HyperEvac --- Master Improvement Plan

## Roadmap Sprint 3 dan Sprint 4

**Project:** HyperEvac System\
**Repository:** `RPLUNIT052026/kelompok-2-rpl`\
**Dokumen:** Master Improvement Plan\
**Peran dokumen:** Panduan Project Manager, Technical Lead, Developer,
dan QA\
**Bahasa:** Bahasa Indonesia\
**Status:** Draft untuk ditinjau dan disetujui tim

------------------------------------------------------------------------

## 1. Ringkasan Eksekutif

Dokumen ini menjadi panduan pelaksanaan perbaikan HyperEvac secara
bertahap, mulai dari audit kondisi repository, penyelesaian implementasi
dan integrasi pada Sprint 3, hingga pengujian, validasi, penyempurnaan,
dan demonstrasi pada Sprint 4.

Strategi utama:

-   **Sprint 3 --- BUILD:** menyelesaikan komponen inti yang belum
    tersedia dan mengintegrasikan komponen yang sudah ada.
-   **Sprint 4 --- VERIFY:** menguji, memvalidasi, memperbaiki, dan
    mendokumentasikan sistem berdasarkan bukti.
-   **Audit terlebih dahulu:** status fitur harus diperiksa melalui
    source code, bukan hanya berdasarkan README atau klaim dokumentasi.
-   **Perubahan terkendali:** AI coding agent tidak boleh mengubah
    banyak bagian project sekaligus tanpa rencana dan persetujuan.

Dokumen ini merupakan rencana kerja, bukan bukti bahwa seluruh fitur
telah selesai atau berjalan. Semua status implementasi dan hasil
pengujian wajib diisi berdasarkan kondisi sebenarnya.

## 2. Tujuan

1.  Mengetahui kondisi aktual seluruh komponen HyperEvac.
2.  Menyamakan dokumentasi dengan implementasi source code.
3.  Menentukan pekerjaan Sprint 3 berdasarkan gap yang ditemukan.
4.  Memastikan komponen inti terintegrasi.
5.  Memastikan fungsi penting diuji dengan skenario yang dapat diulang.
6.  Memperbaiki bug dan risiko teknis yang ditemukan.
7.  Menyiapkan dokumentasi dan demonstrasi yang dapat
    dipertanggungjawabkan.

## 3. Prinsip Pelaksanaan

1.  Jangan menganggap fitur selesai hanya karena tercantum dalam README.
2.  Setiap fitur harus diklasifikasikan sebagai `IMPLEMENTED`,
    `PARTIALLY IMPLEMENTED`, `MOCKED`, `PLANNED`, atau `UNVERIFIED`.
3.  Jangan menghapus atau menimpa file yang sudah ada tanpa persetujuan.
4.  Pertahankan arsitektur dan dependensi yang sudah digunakan kecuali
    ada alasan teknis yang jelas.
5.  Jangan membuat implementasi palsu, hasil pengujian fiktif, atau
    respons sukses tiruan yang tidak ditandai sebagai mock.
6.  Pisahkan data nyata, data simulasi, data mock, dan data cache.
7.  Catat perubahan source code dan hasil pengujian.
8.  Jangan menyimpan API key, password, token, atau secret ke
    repository.
9.  Jangan mengklaim sistem siap produksi atau aman untuk evakuasi nyata
    tanpa validasi yang memadai.
10. Setiap pekerjaan memiliki PIC, prioritas, dependensi, output, dan
    acceptance criteria.
11. Pekerjaan dilakukan bertahap dan diperiksa sebelum tahap berikutnya.
12. Fitur yang sudah selesai dan terbukti tidak perlu dibuat ulang.

## 4. Peran dan Tanggung Jawab Tim

Pembagian berikut mengikuti tanggung jawab yang telah direncanakan dan
harus dikonfirmasi kembali oleh anggota tim.

  -----------------------------------------------------------------------
  Anggota                 Peran utama             Tanggung jawab
  ----------------------- ----------------------- -----------------------
  Raihan Noor             Project Manager         Koordinasi, backlog,
                                                  prioritas, pemantauan
                                                  progres, requirement
                                                  validation, dokumentasi
                                                  hasil, dan persetujuan
                                                  perubahan

  Muhammad Najwan Jabir   Backend Developer       Backend API, database,
  A.                                              aggregator, pemrosesan
                                                  hazard, routing, dan
                                                  pengujian backend

  Deby Syahdan            Mobile Developer        Aplikasi Flutter,
                                                  integrasi API mobile,
                                                  pelaporan SOS, dan
                                                  pengujian
                                                  offline/sinkronisasi

  M. Julian Saputra       Frontend Developer      Dashboard React,
                                                  integrasi API, peta,
                                                  tampilan informasi
                                                  bahaya, dan pengujian
                                                  frontend
  -----------------------------------------------------------------------

**Catatan:** penugasan final harus disepakati oleh tim. Satu orang dapat
membantu pekerjaan lintas komponen, tetapi setiap task harus memiliki
satu PIC utama.

## 5. Alur Besar Pengembangan

  -----------------------------------------------------------------------
  Tahap                   Fokus                   Hasil utama
  ----------------------- ----------------------- -----------------------
  Sprint 1                Planning & Requirements Tujuan, ruang lingkup,
                                                  requirement, user story

  Sprint 2                System Design &         Arsitektur, desain
                          Architecture            database, UI/UX, API
                                                  specification, UML

  Sprint 3                Core Development &      Komponen inti selesai
                          Integration             dan terintegrasi

  Sprint 4                Testing, Validation &   Hasil pengujian, bug
                          Refinement              fix, validasi,
                                                  dokumentasi, demo
  -----------------------------------------------------------------------

Sprint 1 dan Sprint 2 menjadi fondasi. Rencana ini berfokus pada
pembagian dan pengendalian Sprint 3 serta Sprint 4.

------------------------------------------------------------------------

# 6. Tahap Persiapan --- Repository Audit

## 6.1 Tujuan

Memeriksa kondisi aktual repository sebelum melakukan perubahan. Audit
harus mencakup source code, konfigurasi, dokumentasi, dan test yang
tersedia.

## 6.2 Area Audit

-   Struktur folder dan file.
-   Backend dan REST API.
-   Skema dan konfigurasi database.
-   Integrasi data BMKG dan USGS.
-   Normalisasi dan pemrosesan data hazard.
-   Algoritma dan implementasi evacuation routing.
-   Dashboard React.
-   Aplikasi Flutter.
-   Digital Twin.
-   SOS reporting dan sinkronisasi.
-   Unit test dan integration test.
-   Environment configuration dan dependencies.
-   README, API documentation, dan dokumen sprint.
-   Git history, issue, dan pembagian pekerjaan jika tersedia.

## 6.3 Klasifikasi Status

  -----------------------------------------------------------------------
  Status                              Definisi
  ----------------------------------- -----------------------------------
  IMPLEMENTED                         Implementasi tersedia dan dapat
                                      diverifikasi

  PARTIALLY IMPLEMENTED               Sebagian fungsi tersedia, tetapi
                                      belum lengkap

  MOCKED                              Menggunakan mock atau simulasi,
                                      bukan integrasi nyata

  PLANNED                             Baru direncanakan atau
                                      didokumentasikan

  UNVERIFIED                          Belum dapat dipastikan melalui
                                      pemeriksaan atau pengujian
  -----------------------------------------------------------------------

## 6.4 Output Audit

Buat dokumen:

`docs/technical-audit/INITIAL-TECHNICAL-AUDIT.md`

Isi minimum:

1.  Nama komponen.
2.  Lokasi source code.
3.  Status implementasi.
4.  Ringkasan cara kerja.
5.  Masalah yang ditemukan.
6.  Risiko teknis.
7.  Bukti pemeriksaan.
8.  Rekomendasi.
9.  Prioritas perbaikan.

## 6.5 Aturan Persetujuan

-   Audit tidak boleh mengubah source code.
-   Temuan harus disertai lokasi file atau bukti.
-   Fitur yang tidak dapat dijalankan harus dinyatakan belum
    terverifikasi.
-   Project Manager meninjau audit sebelum Sprint 3 Plan difinalisasi.

------------------------------------------------------------------------

# 7. Sprint 3 --- CORE DEVELOPMENT AND INTEGRATION

## 7.1 Tujuan Sprint

Menyelesaikan komponen inti HyperEvac yang belum selesai dan
mengintegrasikan komponen yang telah tersedia agar alur utama sistem
dapat didemonstrasikan menggunakan data uji yang konsisten.

**Sprint goal:** komponen inti HyperEvac dapat dijalankan dan saling
bertukar data melalui kontrak API yang konsisten.

## 7.2 Sprint 3A --- Core Implementation

Fokus pada penyelesaian implementasi masing-masing komponen.

  ------------------------------------------------------------------------
  ID                Pekerjaan         Output yang        PIC utama
                                      diharapkan         
  ----------------- ----------------- ------------------ -----------------
  S3A-01            Backend API       Endpoint inti dan  Backend
                                      validasi           
                                      request/response   

  S3A-02            Database          Skema, koneksi,    Backend
                                      dan operasi        
                                      penyimpanan        

  S3A-03            Data aggregator   Pengambilan,       Backend
                                      parsing, dan       
                                      normalisasi data   
                                      BMKG/USGS          

  S3A-04            Hazard processing Pemrosesan dan     Backend
                                      penyimpanan        
                                      informasi bahaya   

  S3A-05            Dashboard         Tampilan peta dan  Frontend
                                      informasi bahaya   

  S3A-06            Mobile app        Tampilan informasi Mobile
                                      dan pelaporan      
                                      warga              
  ------------------------------------------------------------------------

### Acceptance Criteria Sprint 3A

-   Komponen yang menjadi ruang lingkup tersedia pada source code.
-   Konfigurasi lokal dan dependensi terdokumentasi.
-   Validasi input dan penanganan error dasar tersedia.
-   Data mock diberi penanda dan tidak disamarkan sebagai data nyata.
-   Setiap komponen memiliki pemeriksaan atau test dasar.
-   Fitur yang sudah selesai sebelum sprint tidak dibuat ulang tanpa
    alasan.

## 7.3 Sprint 3B --- Core Integration

Fokus pada alur data antar-komponen.

  --------------------------------------------------------------------------
  ID                Pekerjaan            Output yang       PIC utama
                                         diharapkan        
  ----------------- -------------------- ----------------- -----------------
  S3B-01            Backend--Database    API menggunakan   Backend
                    Integration          penyimpanan yang  
                                         sesuai            

  S3B-02            Aggregator           Data sumber       Backend
                    Integration          eksternal         
                                         diproses dan      
                                         disimpan          

  S3B-03            Dashboard--Backend   Dashboard         Frontend
                    Integration          mengambil data    
                                         melalui API       

  S3B-04            Mobile--Backend      Aplikasi mobile   Mobile
                    Integration          berkomunikasi     
                                         dengan API        

  S3B-05            Evacuation Routing   Routing           Backend
                    Integration          menggunakan data  
                                         jalan dan bahaya  

  S3B-06            Digital Twin         Snapshot kondisi  Backend
                    Integration          wilayah dari      
                                         input yang        
                                         tersedia          

  S3B-07            SOS Integration      Laporan SOS       Mobile/Backend
                                         tersimpan dan     
                                         memiliki alur     
                                         sinkronisasi      
  --------------------------------------------------------------------------

### Acceptance Criteria Sprint 3B

-   Alur data utama antar-komponen dapat ditelusuri.
-   Dashboard dan mobile menggunakan kontrak API yang konsisten.
-   Data yang ditampilkan memiliki sumber dan waktu pembaruan yang
    jelas.
-   Routing dapat diuji menggunakan skenario data jalan dan hazard.
-   SOS memiliki status penyimpanan dan sinkronisasi yang dapat
    diperiksa.
-   Digital Twin membedakan data terukur, data laporan, dan data
    simulasi.
-   Kegagalan API eksternal tidak menyebabkan aplikasi gagal tanpa
    penanganan.
-   Hasil integrasi memiliki bukti pengujian.

## 7.4 Alur Demo Sprint 3

Skenario demo yang disarankan:

1.  Sistem menerima data BMKG/USGS atau fixture data uji yang diberi
    label.
2.  Backend memvalidasi dan memproses data.
3.  Informasi hazard disimpan.
4.  Dashboard menampilkan informasi hazard.
5.  Aplikasi mobile mengambil informasi dari backend.
6.  Pengguna mengirim laporan atau SOS menggunakan skenario uji.
7.  Sistem memperbarui data atau snapshot sesuai aturan yang
    diimplementasikan.
8.  Pengguna menguji rekomendasi rute pada skenario yang telah
    disiapkan.

Demo tidak boleh menyatakan hasil simulasi sebagai data kejadian nyata.

## 7.5 Sprint 3 Review

Pada akhir Sprint 3, tim harus menyiapkan:

-   Daftar pekerjaan selesai dan belum selesai.
-   Daftar fitur yang masih mock atau belum terverifikasi.
-   Bukti integrasi.
-   Hasil test yang benar-benar dijalankan.
-   Daftar bug dan blocker.
-   Perubahan scope jika ada.
-   Rekomendasi backlog Sprint 4.

------------------------------------------------------------------------

# 8. Sprint 4 --- SYSTEM TESTING, VALIDATION AND REFINEMENT

## 8.1 Tujuan Sprint

Memastikan komponen HyperEvac yang telah dikembangkan dapat bekerja
sesuai requirement, menangani kondisi gagal, dan memberikan hasil yang
konsisten pada skenario pengujian.

**Sprint goal:** menghasilkan prototipe yang telah diuji, temuan bug
terdokumentasi, perbaikan terverifikasi, dan demonstrasi yang dapat
diulang.

## 8.2 Work Package Sprint 4

### S4-01 --- Backend API Testing

Aktivitas:

-   Menguji endpoint inti.
-   Menguji request valid dan tidak valid.
-   Menguji parameter wajib yang hilang.
-   Menguji respons ketika database gagal.
-   Memeriksa konsistensi status code dan struktur response.
-   Menguji autentikasi dan otorisasi jika sudah diimplementasikan.

Output:

-   API test cases.
-   Hasil pengujian.
-   Daftar bug backend.

Acceptance criteria:

-   Endpoint inti memiliki test case.
-   Hasil aktual dicatat.
-   Kegagalan ditangani secara konsisten.
-   Tidak ada klaim test lulus tanpa bukti.

### S4-02 --- Data Aggregator Validation

Aktivitas:

-   Memeriksa parsing data BMKG/USGS.
-   Memeriksa normalisasi field dan satuan.
-   Menguji timeout API.
-   Menguji retry sesuai kebijakan.
-   Menguji cache fallback jika tersedia.
-   Menguji penandaan data kedaluwarsa.
-   Memeriksa sumber dan timestamp data.

Output:

-   Data validation report.
-   Contoh input dan output uji.
-   Catatan batasan integrasi eksternal.

Acceptance criteria:

-   Format data divalidasi.
-   Data invalid ditangani.
-   Status data real, mock, dan cache dapat dibedakan.
-   Timestamp dan sumber data tidak hilang.

### S4-03 --- Evacuation Routing Testing

Aktivitas:

-   Menguji rute normal.
-   Menguji penghindaran ruas jalan berbahaya.
-   Menguji ruas jalan ditutup.
-   Menguji kondisi tidak ada rute aman.
-   Menguji alternatif lokasi evakuasi sesuai aturan sistem.
-   Memeriksa input koordinat dan batas wilayah.

Output:

-   Routing test scenarios.
-   Hasil rute dan bukti visual.
-   Daftar keterbatasan algoritma.

Acceptance criteria:

-   Hasil sesuai ekspektasi pada skenario uji.
-   Ruas yang ditandai tidak dapat dilalui diperlakukan sesuai aturan.
-   Kondisi tanpa rute tidak menghasilkan klaim rute aman.
-   Hasil rute menyertakan batasan dan asumsi yang relevan.

**Catatan keselamatan:** pengujian akademik tidak membuktikan bahwa rute
aman untuk keadaan darurat nyata. Validasi lapangan, kualitas data
jalan, hazard, dan otoritas terkait tetap diperlukan.

### S4-04 --- Frontend and Mobile Integration Testing

Aktivitas:

-   Menguji koneksi dashboard ke API.
-   Menguji koneksi mobile ke API.
-   Menguji tampilan data kosong dan error.
-   Menguji pembaruan informasi.
-   Menguji pengiriman laporan.
-   Menguji perilaku offline dan sinkronisasi jika tersedia.

Output:

-   Integration test report.
-   Screenshot atau rekaman demo.
-   Daftar bug UI dan integrasi.

Acceptance criteria:

-   Data dari backend ditampilkan dengan benar.
-   Error jaringan memiliki feedback yang jelas.
-   Data mock diberi label.
-   Perilaku offline tidak mengklaim berhasil sinkron sebelum server
    mengonfirmasi.

### S4-05 --- Digital Twin Validation

Aktivitas:

-   Menguji pembentukan snapshot.
-   Memeriksa konsistensi input dan output.
-   Menguji pembaruan berdasarkan laporan warga atau input operator jika
    tersedia.
-   Memeriksa timestamp snapshot.
-   Membedakan data sensor, laporan, estimasi, dan simulasi.

Output:

-   Digital Twin validation report.
-   Contoh snapshot.
-   Daftar asumsi dan keterbatasan.

Acceptance criteria:

-   Snapshot dapat ditelusuri ke inputnya.
-   Timestamp tersedia.
-   Nilai estimasi dan simulasi diberi label.
-   Tidak ada klaim sensor aktual jika data berasal dari simulasi.

### S4-06 --- SOS Offline and Synchronization Testing

Aktivitas:

-   Menguji pembuatan laporan SOS.
-   Menguji penyimpanan lokal jika fitur tersedia.
-   Menguji kondisi jaringan terputus.
-   Menguji sinkronisasi setelah koneksi pulih.
-   Menguji kemungkinan pengiriman duplikat.
-   Menguji status laporan.

Output:

-   SOS test report.
-   Hasil skenario offline/online.
-   Daftar bug sinkronisasi.

Acceptance criteria:

-   Status lokal dan status server dibedakan.
-   Laporan tidak dinyatakan terkirim ke server sebelum ada konfirmasi.
-   Mekanisme duplikasi ditangani jika telah menjadi bagian
    implementasi.

### S4-07 --- Security and Reliability Review

Aktivitas:

-   Memeriksa validasi input.
-   Memeriksa autentikasi dan otorisasi.
-   Memeriksa pengelolaan secret.
-   Memeriksa konfigurasi CORS.
-   Memeriksa logging dan penanganan error.
-   Memeriksa paparan data sensitif.
-   Memeriksa dependensi dan konfigurasi aplikasi.

Output:

-   Security checklist.
-   Reliability findings.
-   Daftar risiko dan rekomendasi.

Acceptance criteria:

-   Tidak ada secret yang sengaja dimasukkan ke repository.
-   Temuan keamanan dicatat dan diprioritaskan.
-   Perbaikan yang dilakukan memiliki bukti.
-   Keterbatasan yang belum ditangani dijelaskan.

### S4-08 --- Bug Fixing and Refinement

Aktivitas:

-   Mengelompokkan bug berdasarkan tingkat keparahan.
-   Menemukan akar masalah.
-   Memperbaiki bug yang disetujui.
-   Menjalankan regression test.
-   Memastikan perbaikan tidak merusak fungsi lain.

Prioritas:

  Prioritas   Definisi
  ----------- ---------------------------------------------------------
  Critical    Menghentikan fungsi inti atau menyebabkan risiko serius
  High        Fungsi penting tidak berjalan atau hasil salah
  Medium      Fungsi terganggu tetapi ada workaround
  Low         Masalah kosmetik atau peningkatan minor

Output:

-   Bug report.
-   Catatan root cause.
-   Bukti perbaikan dan regression test.

### S4-09 --- Documentation and Final Demonstration

Aktivitas:

-   Memperbarui README.
-   Memperbarui project overview.
-   Memperbarui dokumentasi API.
-   Menambahkan panduan instalasi yang telah diuji.
-   Menambahkan screenshot.
-   Menyiapkan skenario demo.
-   Mendokumentasikan known limitations.
-   Menyusun Sprint Review Report.

Output:

-   Dokumentasi final.
-   Demo checklist.
-   Sprint 4 review report.
-   Final project status report.

## 8.3 Acceptance Criteria Sprint 4

  -----------------------------------------------------------------------
  ID                                  Kriteria
  ----------------------------------- -----------------------------------
  AC-01                               Endpoint inti memiliki hasil
                                      pengujian yang terdokumentasi

  AC-02                               Data aggregator diuji dengan input
                                      valid dan tidak valid

  AC-03                               Skenario kegagalan sumber data
                                      diuji

  AC-04                               Routing diuji pada skenario jalan
                                      normal dan berbahaya

  AC-05                               Dashboard dan mobile diuji terhadap
                                      backend

  AC-06                               SOS diuji sesuai kemampuan
                                      offline/sinkronisasi yang
                                      benar-benar tersedia

  AC-07                               Digital Twin membedakan data
                                      aktual, laporan, estimasi, dan
                                      simulasi

  AC-08                               Bug critical dan high ditangani
                                      atau dicatat sebagai blocker dengan
                                      alasan

  AC-09                               Dokumentasi sesuai dengan kondisi
                                      implementasi

  AC-10                               Demo dapat diulang mengikuti
                                      panduan
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 9. Timeline Rekomendasi

Contoh timeline adalah dua minggu untuk setiap sprint. Sesuaikan dengan
kalender dan instruksi dosen.

## Sprint 3 --- 2 Minggu

  -----------------------------------------------------------------------
  Waktu                               Aktivitas
  ----------------------------------- -----------------------------------
  Minggu 1 --- awal                   Review audit, finalisasi backlog,
                                      core implementation

  Minggu 1 --- akhir                  Backend, database, aggregator,
                                      dashboard, dan mobile

  Minggu 2 --- awal                   Integrasi antar-komponen dan
                                      pengujian dasar

  Minggu 2 --- akhir                  Perbaikan integrasi, Sprint Review,
                                      dan laporan
  -----------------------------------------------------------------------

## Sprint 4 --- 2 Minggu

  -----------------------------------------------------------------------
  Waktu                               Aktivitas
  ----------------------------------- -----------------------------------
  Minggu 1 --- awal                   Menyiapkan test case dan test
                                      environment

  Minggu 1 --- akhir                  API, aggregator, routing, frontend,
                                      dan mobile testing

  Minggu 2 --- awal                   Digital Twin, SOS, security, dan
                                      reliability review

  Minggu 2 --- akhir                  Bug fixing, regression test,
                                      dokumentasi, dan demo
  -----------------------------------------------------------------------

Tanggal aktual ditentukan setelah tim menyepakati kalender sprint.

------------------------------------------------------------------------

# 10. GitHub Issues dan Backlog

Gunakan GitHub Issues untuk melacak pekerjaan. Setiap issue harus
memiliki:

-   ID dan judul.
-   Deskripsi.
-   PIC.
-   Prioritas.
-   Sprint/milestone.
-   Dependensi.
-   Acceptance criteria.
-   Bukti hasil.
-   Status.

## 10.1 Usulan Issues Sprint 3

-   `[S3] Finalisasi Core Backend`
-   `[S3] Database Integration`
-   `[S3] Integrasi Data Aggregator BMKG/USGS`
-   `[S3] Implementasi Hazard Processing`
-   `[S3] Integrasi Dashboard dengan Backend`
-   `[S3] Integrasi Mobile dengan Backend`
-   `[S3] Implementasi dan Integrasi Evacuation Routing`
-   `[S3] Integrasi Digital Twin`
-   `[S3] Integrasi SOS Reporting`
-   `[S3] Sprint Review dan Dokumentasi`

## 10.2 Usulan Issues Sprint 4

-   `[S4] Backend API Testing`
-   `[S4] Data Aggregator Validation`
-   `[S4] Evacuation Routing Testing`
-   `[S4] Dashboard Integration Testing`
-   `[S4] Mobile Integration Testing`
-   `[S4] Digital Twin Validation`
-   `[S4] SOS Offline and Synchronization Testing`
-   `[S4] Security and Reliability Review`
-   `[S4] Bug Fixing and Regression Testing`
-   `[S4] Final Documentation and Demonstration`

Jangan membuat issue duplikat jika pekerjaan yang sama sudah tercatat.
Hubungkan issue dengan milestone sprint yang sesuai.

------------------------------------------------------------------------

# 11. Struktur Folder Dokumentasi yang Disarankan

Struktur ini untuk artefak perencanaan, laporan, dan bukti. Jangan
memindahkan source code aplikasi hanya demi menyesuaikan struktur
dokumentasi.

``` text
kelompok-2-rpl/
├── docs/
│   └── technical-audit/
│       └── INITIAL-TECHNICAL-AUDIT.md
├── sprint-1/
├── sprint-2/
├── sprint-3/
│   ├── planning/
│   ├── implementation/
│   ├── integration/
│   └── SPRINT-3-REPORT.md
├── sprint-4/
│   ├── planning/
│   ├── test-cases/
│   ├── test-results/
│   ├── bug-reports/
│   ├── validation/
│   └── SPRINT-4-REPORT.md
├── README.md
└── PROJECT_OVERVIEW.md
```

Struktur aktual repository harus diperiksa terlebih dahulu. Jika sudah
ada konvensi folder yang berbeda, pertahankan dan sesuaikan rencana ini.

------------------------------------------------------------------------

# 12. Definition of Ready dan Definition of Done

## 12.1 Definition of Ready (DoR)

Sebuah task siap dikerjakan jika:

-   Deskripsi pekerjaan jelas.
-   PIC telah ditentukan.
-   Dependensi diketahui.
-   Acceptance criteria tersedia.
-   File atau komponen terkait telah diidentifikasi.
-   Data dan environment yang diperlukan tersedia.
-   Scope dapat diselesaikan dalam sprint.

## 12.2 Definition of Done (DoD)

Sebuah task dianggap selesai jika:

-   Implementasi sesuai scope.
-   Perubahan telah diperiksa.
-   Test relevan telah dijalankan.
-   Hasil aktual dicatat.
-   Tidak ada error baru yang belum ditangani.
-   Dokumentasi diperbarui jika diperlukan.
-   Bukti pekerjaan tersedia.
-   Project Manager atau reviewer menerima hasilnya.

Status `Done` tidak boleh diberikan hanya karena kode telah ditulis.

------------------------------------------------------------------------

# 13. Manajemen Risiko

  -----------------------------------------------------------------------
  Risiko                  Dampak                  Mitigasi
  ----------------------- ----------------------- -----------------------
  API BMKG/USGS tidak     Data tidak dapat        Fixture uji, timeout,
  tersedia                diambil                 retry, dan cache jika
                                                  tersedia

  Data eksternal berubah  Parsing gagal           Validasi schema dan
  format                                          pencatatan error

  Integrasi               Alur sistem gagal       Kontrak API dan
  antar-komponen tidak                            integration test
  cocok                                           

  Routing memakai data    Hasil tidak dapat       Skenario uji, penandaan
  tidak lengkap           dipercaya               keterbatasan, validasi
                                                  sumber

  Fitur masih mock        Demo menyesatkan        Label mock dan
                                                  pemisahan konfigurasi

  Konflik perubahan       Pekerjaan anggota       Branch, commit kecil,
  source code             hilang                  review diff

  Scope terlalu luas      Sprint tidak selesai    Prioritaskan fitur inti
                                                  dan pindahkan sisanya
                                                  ke backlog

  Secret masuk repository Risiko keamanan         Environment variables
                                                  dan pemeriksaan Git

  AI agent mengubah file  Kerusakan project       Persetujuan sebelum
  berlebihan                                      perubahan besar dan
                                                  review diff
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 14. Panduan Penggunaan Google Antigravity

Google Antigravity digunakan sebagai AI development agent untuk membantu
audit, perencanaan, implementasi, dan testing. Agent harus bekerja
bertahap.

## Aturan kerja agent

1.  Baca repository dan dokumentasi sebelum bertindak.
2.  Jangan mengubah file pada tahap audit.
3.  Buat rencana perubahan dan daftar file terdampak.
4.  Tunggu persetujuan sebelum perubahan besar.
5.  Implementasikan satu kelompok pekerjaan dalam satu waktu.
6.  Jalankan test yang relevan.
7.  Laporkan hasil aktual, bukan hasil yang diasumsikan.
8.  Perbarui dokumentasi sesuai kondisi sebenarnya.
9.  Jangan commit atau push tanpa persetujuan.
10. Berhenti dan minta arahan jika menemukan konflik arsitektur atau
    perubahan scope.

## Tahapan prompt untuk Antigravity

### Prompt 0 --- Establish Role

Tetapkan peran sebagai Senior Project Manager, Software Architect,
Technical Lead, dan QA Engineer. Minta agent membaca konteks project dan
tidak mengubah file.

### Prompt 1 --- Technical Audit

Audit seluruh repository, klasifikasikan status implementasi,
identifikasi gap, dan siapkan `INITIAL-TECHNICAL-AUDIT.md`.

### Prompt 2 --- Sprint 3 Planning

Susun backlog Sprint 3A dan Sprint 3B berdasarkan hasil audit. Tentukan
PIC, dependensi, output, dan acceptance criteria. Jangan implementasi
dahulu.

### Prompt 3 --- Sprint 3A Implementation

Implementasikan komponen inti yang belum selesai. Kerjakan satu komponen
dalam satu waktu dan jalankan test.

### Prompt 4 --- Sprint 3B Integration

Integrasikan backend, database, aggregator, dashboard, mobile, routing,
Digital Twin, dan SOS sesuai status aktual.

### Prompt 5 --- Sprint 3 Review

Buat laporan pekerjaan selesai, belum selesai, hasil pengujian, blocker,
dan backlog Sprint 4.

### Prompt 6 --- Sprint 4 Planning

Susun test plan, skenario, acceptance criteria, pembagian tugas, dan
timeline. Jangan menjalankan pengujian dahulu.

### Prompt 7 --- Sprint 4 Testing

Jalankan test secara bertahap, catat PASS/FAIL/BLOCKED, dan sertakan
bukti aktual.

### Prompt 8 --- Bug Fixing

Perbaiki bug yang telah disetujui, jelaskan root cause, dan jalankan
regression test.

### Prompt 9 --- Final Review

Audit kembali kesesuaian README, source code, test report, dokumentasi,
dan demo.

**Penting:** prompt lengkap setiap tahap dapat dikembangkan dari dokumen
ini. Jangan mengirim semua tahap ke agent dalam satu instruksi.

------------------------------------------------------------------------

# 15. Checklist Project Manager

Gunakan checklist ini untuk memantau progres. Status harus diperbarui
berdasarkan pekerjaan nyata.

## Persiapan

-   [ ] Membuat branch khusus improvement.
-   [ ] Memastikan perubahan anggota tersimpan.
-   [ ] Menjalankan technical audit.
-   [ ] Meninjau dan menyetujui audit.
-   [ ] Menetapkan scope dan backlog sprint.

## Sprint 3

-   [ ] Menyetujui Sprint 3 Plan.
-   [ ] Menyelesaikan Sprint 3A.
-   [ ] Memeriksa hasil core implementation.
-   [ ] Menyelesaikan Sprint 3B.
-   [ ] Memeriksa hasil integrasi.
-   [ ] Melakukan Sprint Review.
-   [ ] Memperbarui dokumentasi Sprint 3.

## Sprint 4

-   [ ] Menyetujui Sprint 4 Plan.
-   [ ] Menyiapkan test cases dan environment.
-   [ ] Menjalankan API testing.
-   [ ] Menjalankan aggregator validation.
-   [ ] Menjalankan routing testing.
-   [ ] Menjalankan frontend dan mobile integration testing.
-   [ ] Menjalankan Digital Twin validation.
-   [ ] Menjalankan SOS testing sesuai implementasi.
-   [ ] Melakukan security dan reliability review.
-   [ ] Memperbaiki bug prioritas tinggi.
-   [ ] Menjalankan regression test.
-   [ ] Memperbarui dokumentasi dan menyiapkan demo.
-   [ ] Melakukan Sprint Review dan final assessment.

------------------------------------------------------------------------

# 16. Format Laporan Progres Mingguan

Gunakan format berikut untuk rapat atau laporan perkembangan tim.

``` text
HYPEREVAC — WEEKLY PROGRESS REPORT

Periode:
Sprint:
Tanggal:

1. Pekerjaan selesai:
   -

2. Pekerjaan berlangsung:
   -

3. Pekerjaan terhambat:
   -

4. Bug atau masalah:
   -

5. Hasil pengujian:
   -

6. Risiko:
   -

7. Rencana berikutnya:
   -

8. Keputusan yang dibutuhkan dari PM:
   -
```

------------------------------------------------------------------------

# 17. Target Akhir

Pada akhir Sprint 4, tim diharapkan memiliki:

1.  Repository dengan dokumentasi yang konsisten.
2.  Implementasi fitur inti yang statusnya dapat diverifikasi.
3.  Integrasi komponen yang memiliki bukti pengujian.
4.  Test report yang mencatat hasil aktual.
5.  Bug report dan daftar keterbatasan.
6.  Dokumentasi instalasi dan penggunaan.
7.  Screenshot atau video demonstrasi.
8.  Sprint 3 dan Sprint 4 review report.
9.  Daftar pekerjaan lanjutan di luar scope sprint.

## Kesimpulan

Strategi pengembangan HyperEvac adalah:

**AUDIT → PLAN → BUILD → INTEGRATE → TEST → VALIDATE → REFINE →
DEMONSTRATE**

Sprint 3 bertanggung jawab menghasilkan sistem inti yang terintegrasi.
Sprint 4 bertanggung jawab membuktikan kualitas, memperbaiki kekurangan,
dan menyiapkan hasil yang dapat dipertanggungjawabkan.

Prinsip terpenting: kualitas project dinilai dari kesesuaian antara
kebutuhan, implementasi nyata, hasil pengujian, dan dokumentasi ---
bukan dari banyaknya file atau fitur yang diklaim selesai.
