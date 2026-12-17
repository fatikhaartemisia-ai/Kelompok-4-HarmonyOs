# Lembar Kerja Praktikum Modul 15

## A. Identitas Proyek Kelompok
| Komponen | Keterangan |
|---|---|
| Nama kelompok | Kelompok 4 |
| Anggota kelompok | 264311015 Fakhriyatul Muzakkina; 264311016 Fatikha Artemisia; 264311023 Nashwa Nadia N. |
| Objek & proses bisnis organisasi | Bank sampah organik: request jemput, penimbangan, saldo/penarikan, produksi dan penjualan kompos berbasis RT/RW |
| DBMS sumber | MySQL/MariaDB (InnoDB), database bank_sampah_digital |
| DBMS tujuan migrasi | CockroachDB (NewSQL), database bank_sampah_digital |
| Tautan repositori Git | https://github.com/fatikhaartemisia-ai/Kelompok-4-HarmonyOs.git |

## B. Pemetaan Proses Bisnis ke Struktur Database
| No | Proses bisnis utama | Tabel di MySQL | Struktur di DBMS tujuan |
|----|---------------------|----------------|-------------------------|
| 1 | Request jemput dan antrean | transaksi_jemput, users, wilayah_rtrw | Tabel dengan nama sama |
| 2 | Penimbangan dan setoran | detail_jemput, kategori_sampah | Tabel dengan nama sama |
| 3 | Saldo dan penarikan | dompet_saldo, penarikan_saldo | Tabel dengan nama sama |

## C. Bukti Unjuk Kerja CRUD pada DBMS Tujuan
| Operasi | Perintah yang dijalankan | Hasil / kondisi data setelah eksekusi | Bukti |
|---|---|---|---|
| SELECT | `target-db/crud-cockroachdb.sql` bagian 1 | Antrean menunggu wilayah 101 (maks. 10 baris), total antrean 1.801 | evidence/select/ |
| INSERT | bagian 2 | 2 request baru (90001, 90002); total 60.010; menunggu 1.803 | evidence/insert/ |
| UPDATE | bagian 3 | 90001 menjadi dijemput oleh kurir 3001; 90002 estimasi 8; menunggu 1.802 | evidence/update/ |
| DELETE | bagian 4-5 | 2 baris dihapus; total 60.008; menunggu 1.801; SELECT id >= 90001 = 0 baris | evidence/delete/ |
