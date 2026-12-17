# Praktikum Basis Data - Modul 15: Proyek Perancangan Basis Data

Mata kuliah: Praktik Basis Data (RPL24108), Pertemuan 15
Kelompok 4 - Aplikasi Bank Sampah Organik & Penjualan Kompos Digital Berbasis Kemitraan RT/RW (SDG 12)

## Ringkasan
- **Proses bisnis:** request jemput -> penimbangan dan validasi pemilahan -> saldo dan penarikan -> laporan setoran RT/RW; produksi dan penjualan kompos berjalan terpisah.
- **DBMS sumber:** MySQL/MariaDB (InnoDB), database `bank_sampah_digital`.
- **DBMS tujuan migrasi:** CockroachDB, 7 tabel alur setoran-saldo-penarikan (hasil Modul 13). Tabel kompos tetap di MySQL.
- **Fokus Modul 15:** pemetaan proses bisnis ke struktur database dan unjuk kerja SELECT, INSERT, UPDATE, DELETE pada CockroachDB.

## Struktur Repositori
```text
praktikum-basis-data/
├── README.md                          # ringkasan dan panduan menjalankan
├── design/
│   └── proses-bisnis-ke-database.md   # pemetaan proses bisnis -> tabel
├── mysql/
│   ├── crud-mysql-pembanding.sql      # perintah CRUD yang sama di MySQL
│   └── source-schema-and-data/        # 01_skema_mysql.sql, 02_data_latihan_mysql.sql, 03_data_uji.sql (Modul 13-14)
├── target-db/
│   └── crud-cockroachdb.sql           # skrip SELECT/INSERT/UPDATE/DELETE di CockroachDB
├── evidence/                          # screenshot bukti CRUD (lihat evidence/README.md)
│   ├── select/  insert/  update/  delete/
└── docs/
    └── lembar_kerja_modul_15.md
```
Folder `mysql/query`, `mysql/index`, `mysql/transaction`, `analysis/` dari Modul 14 tetap dipertahankan.

## Cara Menjalankan
1. Pastikan CockroachDB aktif dan database `bank_sampah_digital` berisi 7 tabel hasil Modul 13 beserta data uji Modul 14.
2. Buka klien SQL (DBeaver atau `cockroach sql`) dan jalankan `target-db/crud-cockroachdb.sql` per bagian (0-5).
3. Ambil screenshot tiap bagian dan simpan ke `evidence/`.
4. Skrip dapat diulang: bagian 4 menghapus seluruh data uji CRUD (`id_jemput >= 90001`).

## Mengunggah ke GitHub
```bash
git add .
git commit -m "Menambahkan praktikum modul 15: unjuk kerja CRUD pada CockroachDB"
git push origin main
```
Repository: https://github.com/fatikhaartemisia-ai/Kelompok-4-HarmonyOs.git

Password, sertifikat, dan connection string asli tidak diunggah (lihat `.gitignore`).
