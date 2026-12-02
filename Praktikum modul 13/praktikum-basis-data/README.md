# Praktikum Basis Data – Modul 13
## Migrasi Selektif dan Polyglot Persistence dari MySQL ke CockroachDB (NewSQL)

**Proyek:** Aplikasi Bank Sampah Organik & Penjualan Kompos Digital Berbasis Kemitraan RT/RW untuk Mendukung Ekonomi Sirkular (SDG 12)  
**Kelompok 4 – Kelas TRPL 1A:**
- Fakhriyatul Muzakkina (264311015)
- Fatikha Artemisia (264311016)
- Nashwa Nadia N. (264311023)

---

## Ringkasan Arsitektur Polyglot Persistence
- **CockroachDB (`banksampah_crdb`)**: Menangani alur setoran sampah, saldo tabungan, dan penarikan (Data Store D1–D5 & D8): `wilayah_rtrw`, `users`, `kategori_sampah`, `transaksi_jemput`, `detail_jemput`, `dompet_saldo`, `penarikan_saldo`, serta view `v_setoran_wilayah`.
- **MySQL (`bank_sampah_digital` / `bank_sampah_latihan`)**: Tetap menangani domain produksi, stok, dan penjualan kompos (Data Store D6–D7): `produksi_kompos`, `stok_kompos`, `penjualan_kompos`.

## Struktur Direktori
```text
praktikum-basis-data/
├── mysql/
│   └── source-schema-and-data/
│       ├── 01_skema_mysql.sql
│       └── 02_data_latihan_mysql.sql
├── migration/
│   ├── extraction/        (query SELECT sumber pada 04_migrasi.py)
│   ├── transformation/    (fungsi uid() UUIDv5 dan ubah() JSONB pada 04_migrasi.py)
│   └── loading/
│       └── 04_migrasi.py
├── target-dbms/
│   ├── structure/
│   │   └── 03_skema_cockroachdb.sql
│   ├── crud/
│   │   └── 06_crud.sql
│   └── workload-query/
│       ├── 05_query_rekap.sql
│       └── 07_transaksi_constraint.sql
├── evidence/
│   └── screenshots/
└── README.md
```

## Cara Menjalankan Migrasi
1. Jalankan cluster lokal CockroachDB dan buat skema dari `target-dbms/structure/03_skema_cockroachdb.sql`.
2. Siapkan database sumber MySQL menggunakan `01_skema_mysql.sql` dan `02_data_latihan_mysql.sql`.
3. Instal dependensi Python:
   ```bash
   pip install mysql-connector-python psycopg2-binary
   ```
4. Atur *environment variable* (jangan menyimpan kredensial langsung di dalam kode) dan jalankan skrip migrasi:
   ```powershell
   $env:MYSQL_USER="root"
   $env:MYSQL_PASSWORD=""
   $env:MYSQL_DB="bank_sampah_latihan"
   $env:CRDB_URL="postgresql://root@localhost:26257/banksampah_crdb?sslmode=disable"

   python migration/loading/04_migrasi.py
   ```
