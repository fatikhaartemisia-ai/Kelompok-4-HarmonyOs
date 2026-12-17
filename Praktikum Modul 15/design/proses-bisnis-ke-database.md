# Pemetaan Proses Bisnis ke Struktur Database

Proyek: Aplikasi Bank Sampah Organik & Penjualan Kompos Digital Berbasis Kemitraan RT/RW (SDG 12)

| No | Proses bisnis utama | Kebutuhan SKPL | Tabel di MySQL/MariaDB | Struktur di CockroachDB |
|----|---------------------|----------------|------------------------|-------------------------|
| 1 | Pengelolaan nasabah, kurir, dan wilayah RT/RW | KF-03 | users, wilayah_rtrw | Tabel `users`, `wilayah_rtrw` (migrasi Modul 13) |
| 2 | Request jemput dan antrean penjemputan | KF-03 | transaksi_jemput | Tabel `transaksi_jemput` |
| 3 | Penimbangan dan validasi pemilahan | KF-04 | detail_jemput, kategori_sampah | Tabel `detail_jemput`, `kategori_sampah` |
| 4 | Pembaruan saldo dan penarikan | KF-05, KF-06, KF-07 | dompet_saldo, penarikan_saldo | Tabel `dompet_saldo`, `penarikan_saldo` |
| 5 | Laporan setoran per RT/RW | KF-11 | (join lima tabel) | View `v_setoran_wilayah` |
| 6 | Produksi dan penjualan kompos | - | produksi_kompos, stok_kompos, penjualan_kompos | Tetap di MySQL (tidak dimigrasi) |

## Relasi utama
- `users.id_wilayah` -> `wilayah_rtrw.id_wilayah`
- `transaksi_jemput.id_nasabah` dan `id_kurir` -> `users.id_user`
- `detail_jemput.id_jemput` -> `transaksi_jemput.id_jemput`
- `detail_jemput.id_kategori` -> `kategori_sampah.id_kategori`
- `dompet_saldo.id_user` -> `users.id_user`
