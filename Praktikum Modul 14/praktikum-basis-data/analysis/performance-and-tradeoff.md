# Analisis Performa dan Trade-Off (Modul 14)

## 1. Perbandingan Hasil Optimisasi Query (MySQL/MariaDB)

| Query | Metrik | Sebelum Optimisasi | Sesudah Optimisasi | Perubahan |
| :--- | :--- | :--- | :--- | :--- |
| **Query A** (Rekap RT/RW, KF-11) | Access Type (`transaksi_jemput`) | `ref` (`id_nasabah`) | `range` (`idx_jemput_status_tgl`) | Akses langsung berdasarkan status & rentang tanggal |
| **Query A** (Rekap RT/RW, KF-11) | Rata-rata Waktu Eksekusi | 78,9 ms | 36,1 ms | **Lebih cepat ~54%** |
| **Query A** (Rekap RT/RW, KF-11) | Hasil Query | 272 baris; 23.961,00 kg; Rp27.159.750,00 | Identik | Valid & konsisten |
| **Query B** (Antrean Jemput, KF-03) | Access Type (`transaksi_jemput`) | `ALL` (60.131 baris) | `ref` (`idx_jemput_status_req`, 1.801 baris) | Full table scan & `filesort` hilang |
| **Query B** (Antrean Jemput, KF-03) | Rata-rata Waktu Eksekusi | 8,8 ms | 2,4 ms | **Lebih cepat ~73%** |

## 2. Trade-Off Penambahan Indeks
* **Ukuran Penyimpanan:** Ukuran indeks pada tabel `transaksi_jemput` meningkat dua kali lipat dari **3.104 KB** menjadi **6.208 KB** (melebihi ukuran data tabel sebesar 3.600 KB).
* **Kecepatan Penulisan (`INSERT`):** Waktu penyisipan 60.000 baris meningkat dari **191,9 ms** menjadi **386,5 ms** (~2x lebih lambat) karena DBMS harus memperbarui struktur B-tree pada setiap operasi tulis.
* **Syarat Optimisasi:** Penulisan ulang query tanpa indeks tidak mengubah rencana eksekusi, sedangkan penambahan indeks tanpa menghilangkan fungsi `DATE_FORMAT` justru memperlambat Query A menjadi 118,9 ms.

## 3. Keandalan Transaksi ACID (InnoDB)
* **Atomicity:** Skenario 3 mengeksekusi 2 `INSERT` dan 2 `UPDATE` dalam satu unit transaksi (`COMMIT`), sedangkan Skenario 2 dan 4 membatalkan seluruh perubahan parsial menggunakan `ROLLBACK`.
* **Consistency:** Constraint `CHECK (berat_aktual > 0)` menolak input berat nol, dan `UPDATE` bersyarat menjaga aturan saldo mengendap minimal Rp10.000 (KF-06).
* **Isolation & Durability:** Perubahan saldo baru terlihat oleh sesi/koneksi lain setelah `COMMIT` dijalankan dan tersimpan permanen.

## 4. Evaluasi Arsitektur Multi-DBMS (MySQL/MariaDB vs CockroachDB)
* **CockroachDB (NewSQL):** Menangani tabel inti alur setoran, saldo, dan penarikan (`wilayah_rtrw`, `users`, `kategori_sampah`, `transaksi_jemput`, `detail_jemput`, `dompet_saldo`, `penarikan_saldo`) yang menuntut konsistensi tinggi (`SERIALIZABLE`) dan ketersediaan 24/7.
* **MySQL/MariaDB:** Menangani modul produksi, stok, dan penjualan kompos yang tidak membutuhkan transaksi terdistribusi.
* **Trade-Off Arsitektur:** Mencegah *single point of failure* pada layanan saldo, tetapi menambah kompleksitas operasional, kebutuhan penanganan *transaction retry* (`SQLSTATE 40001`), duplikasi tabel referensi (`users`), serta larangan transaksi lintas DBMS.
