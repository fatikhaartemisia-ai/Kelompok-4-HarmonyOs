# Praktikum Basis Data – Modul 14
**Optimisasi Query, Transaksi, dan Evaluasi Jenis Basis Data**

* **Mata Kuliah:** Praktik Basis Data (RPL24108)
* **Kelompok:** Kelompok 4 (Kelas TRPL 1A)
  * Fakhriyatul Muzakkina (264311015)
  * Fatikha Artemisia (264311016)
  * Nashwa Nadia N. (264311023)
* **Proyek:** Aplikasi Bank Sampah Organik & Penjualan Kompos Digital Berbasis Kemitraan RT/RW
* **DBMS:** MySQL/MariaDB (InnoDB) sebagai DBMS utama & CockroachDB sebagai DBMS tambahan

---

## Struktur Direktori

```text
praktikum-basis-data/
│
├── mysql/
│   ├── query/
│   │   ├── query-before.sql          # Query A dan B sebelum optimisasi
│   │   └── query-after.sql           # Query A dan B sesudah optimisasi
│   ├── index/
│   │   └── index-optimization.sql    # CREATE INDEX dan ANALYZE TABLE
│   ├── transaction/
│   │   └── transaction-test.sql      # Skenario pengujian transaksi ACID (1-5)
│   └── source-schema-and-data/
│       ├── 01_skema_mysql.sql        # Skema tabel bank_sampah_digital
│       ├── 02_data_latihan_mysql.sql # Data latihan awal (Modul 13)
│       └── 03_data_uji.sql           # Generator data uji skala besar
│
├── evidence/
│   ├── explain-before/               # Screenshot EXPLAIN sebelum optimisasi
│   ├── explain-after/                # Screenshot EXPLAIN & ANALYZE sesudah optimisasi
│   └── transaction/                  # Screenshot hasil skenario transaksi 1-5
│
├── analysis/
│   └── performance-and-tradeoff.md   # Analisis performa, biaya indeks, dan evaluasi DBMS
│
└── README.md
```

## Urutan Eksekusi Script SQL
1. Jalankan `mysql/source-schema-and-data/01_skema_mysql.sql` untuk membuat struktur database `bank_sampah_digital`.
2. Jalankan `mysql/source-schema-and-data/02_data_latihan_mysql.sql` dan `03_data_uji.sql` untuk mengisi data uji.
3. Jalankan `mysql/query/query-before.sql` bersama `EXPLAIN` untuk mencatat baseline rencana eksekusi.
4. Jalankan `mysql/index/index-optimization.sql` untuk menambahkan indeks komposit dan memperbarui statistik tabel.
5. Jalankan `mysql/query/query-after.sql` bersama `EXPLAIN` untuk memverifikasi peningkatan rencana eksekusi.
6. Jalankan `mysql/transaction/transaction-test.sql` untuk menguji skenario `COMMIT`, `ROLLBACK`, pelanggaran `CHECK`, dan aturan saldo mengendap.

> **Catatan Keamanan:** Kredensial, password database, dan konfigurasi sensitif tidak disertakan di dalam repository ini.
