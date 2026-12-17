-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 16, 2026 at 01:46 PM
-- Server version: 8.4.3
-- PHP Version: 8.3.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_bank_sampah_organik`
--

-- --------------------------------------------------------

--
-- Table structure for table `detail_jemput`
--

CREATE TABLE `detail_jemput` (
  `id_detail` int NOT NULL,
  `id_jemput` int NOT NULL,
  `id_kategori` int NOT NULL,
  `status_pemilahan` enum('terpilah_bersih','tercampur') NOT NULL,
  `harga_satuan_dipakai` decimal(10,2) NOT NULL,
  `berat_kg` decimal(8,2) NOT NULL,
  `subtotal_rupiah` decimal(12,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `detail_jemput`
--

INSERT INTO `detail_jemput` (`id_detail`, `id_jemput`, `id_kategori`, `status_pemilahan`, `harga_satuan_dipakai`, `berat_kg`, `subtotal_rupiah`) VALUES
(1, 1, 1, 'terpilah_bersih', 1000.00, 20.00, 20000.00),
(2, 1, 2, 'terpilah_bersih', 600.00, 5.00, 3000.00),
(3, 2, 3, 'tercampur', 150.00, 10.00, 1500.00),
(4, 2, 2, 'terpilah_bersih', 600.00, 6.00, 3600.00);

-- --------------------------------------------------------

--
-- Table structure for table `dompet_saldo`
--

CREATE TABLE `dompet_saldo` (
  `id_dompet` int NOT NULL,
  `id_user` int NOT NULL,
  `total_saldo` decimal(12,2) DEFAULT '0.00',
  `saldo_mengendap` decimal(12,2) DEFAULT '10000.00',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `dompet_saldo`
--

INSERT INTO `dompet_saldo` (`id_dompet`, `id_user`, `total_saldo`, `saldo_mengendap`, `updated_at`) VALUES
(1, 4, 45000.00, 10000.00, '2026-11-17 07:23:48'),
(2, 5, 18500.00, 10000.00, '2026-11-17 07:23:48');

-- --------------------------------------------------------

--
-- Table structure for table `kategori_sampah`
--

CREATE TABLE `kategori_sampah` (
  `id_kategori` int NOT NULL,
  `nama_kategori` varchar(50) NOT NULL,
  `harga_bersih_per_kg` decimal(10,2) NOT NULL,
  `harga_tercampur_per_kg` decimal(10,2) NOT NULL,
  `panduan_pemilahan` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `kategori_sampah`
--

INSERT INTO `kategori_sampah` (`id_kategori`, `nama_kategori`, `harga_bersih_per_kg`, `harga_tercampur_per_kg`, `panduan_pemilahan`) VALUES
(1, 'Kotoran Ternak', 1000.00, 500.00, 'Kotoran sapi, kambing, atau ayam murni tanpa campuran plastik/batu'),
(2, 'Sampah Kebun', 600.00, 300.00, 'Daun kering, rumput, dan ranting kecil tanpa sampah plastik'),
(3, 'Sampah Dapur', 400.00, 150.00, 'Sisa sayur, kulit buah, nasi basi. Dilarang plastik, kaca, tulang besar, & minyak');

-- --------------------------------------------------------

--
-- Table structure for table `penarikan_saldo`
--

CREATE TABLE `penarikan_saldo` (
  `id_tarik` int NOT NULL,
  `id_warga` int NOT NULL,
  `id_petugas_pencair` int DEFAULT NULL,
  `nominal_tarik` decimal(12,2) NOT NULL,
  `metode_tarik` enum('online_transfer','offline_tunai') NOT NULL,
  `info_rekening` varchar(100) DEFAULT NULL,
  `kode_verifikasi_offline` varchar(10) DEFAULT NULL,
  `status_tarik` enum('diajukan','disetujui','selesai','ditolak') DEFAULT 'diajukan',
  `tanggal_pengajuan` datetime DEFAULT CURRENT_TIMESTAMP,
  `tanggal_pencairan` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `penarikan_saldo`
--

INSERT INTO `penarikan_saldo` (`id_tarik`, `id_warga`, `id_petugas_pencair`, `nominal_tarik`, `metode_tarik`, `info_rekening`, `kode_verifikasi_offline`, `status_tarik`, `tanggal_pengajuan`, `tanggal_pencairan`) VALUES
(1, 4, NULL, 20000.00, 'online_transfer', 'BCA - 1770981234 a.n Siti Aminah', NULL, 'selesai', '2026-11-13 13:00:00', '2026-11-13 15:30:00'),
(2, 5, 3, 10000.00, 'offline_tunai', NULL, '849201', 'selesai', '2026-11-14 08:45:00', '2026-11-14 10:20:00');

-- --------------------------------------------------------

--
-- Table structure for table `penjualan_kompos`
--

CREATE TABLE `penjualan_kompos` (
  `id_penjualan` int NOT NULL,
  `id_pembeli` int NOT NULL,
  `id_kompos` int NOT NULL,
  `jumlah_unit` int NOT NULL,
  `total_berat_kg` decimal(10,2) NOT NULL,
  `harga_satuan_dipakai` decimal(10,2) NOT NULL,
  `total_bayar` decimal(12,2) NOT NULL,
  `metode_bayar` enum('tunai','transfer') DEFAULT 'tunai',
  `status_bayar` enum('belum_lunas','lunas') DEFAULT 'lunas',
  `tanggal_penjualan` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `penjualan_kompos`
--

INSERT INTO `penjualan_kompos` (`id_penjualan`, `id_pembeli`, `id_kompos`, `jumlah_unit`, `total_berat_kg`, `harga_satuan_dipakai`, `total_bayar`, `metode_bayar`, `status_bayar`, `tanggal_penjualan`) VALUES
(1, 7, 3, 4, 100.00, 37500.00, 150000.00, 'tunai', 'lunas', '2026-11-11 09:30:00'),
(2, 8, 1, 3, 3.00, 3500.00, 10500.00, 'transfer', 'lunas', '2026-11-15 16:10:00');

-- --------------------------------------------------------

--
-- Table structure for table `produksi_kompos`
--

CREATE TABLE `produksi_kompos` (
  `id_produksi` int NOT NULL,
  `id_kompos` int NOT NULL,
  `kode_batch` varchar(30) NOT NULL,
  `berat_bahan_baku_kg` decimal(10,2) NOT NULL,
  `tanggal_mulai` date NOT NULL,
  `estimasi_panen` date NOT NULL,
  `tanggal_panen_aktual` date DEFAULT NULL,
  `hasil_kompos_jadi_kg` decimal(10,2) DEFAULT '0.00',
  `status_produksi` enum('fermentasi','panen_selesai') DEFAULT 'fermentasi'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `produksi_kompos`
--

INSERT INTO `produksi_kompos` (`id_produksi`, `id_kompos`, `kode_batch`, `berat_bahan_baku_kg`, `tanggal_mulai`, `estimasi_panen`, `tanggal_panen_aktual`, `hasil_kompos_jadi_kg`, `status_produksi`) VALUES
(1, 3, 'BATCH-2026-001', 1500.00, '2026-10-15', '2026-11-05', '2026-11-05', 850.00, 'panen_selesai'),
(2, 1, 'BATCH-2026-002', 400.00, '2026-11-08', '2026-11-29', NULL, 0.00, 'fermentasi');

-- --------------------------------------------------------

--
-- Table structure for table `stok_kompos`
--

CREATE TABLE `stok_kompos` (
  `id_kompos` int NOT NULL,
  `nama_produk` varchar(100) NOT NULL,
  `berat_kemasan_kg` decimal(8,2) NOT NULL,
  `stok_tersedia_unit` int DEFAULT '0',
  `harga_jual_satuan` decimal(10,2) NOT NULL,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `stok_kompos`
--

INSERT INTO `stok_kompos` (`id_kompos`, `nama_produk`, `berat_kemasan_kg`, `stok_tersedia_unit`, `harga_jual_satuan`, `updated_at`) VALUES
(1, 'Pupuk Kompos Organik - Eceran (1 kg)', 1.00, 120, 3500.00, '2026-11-17 07:23:48'),
(2, 'Pupuk Kompos Organik - Paket Kebun (5 kg)', 5.00, 45, 15000.00, '2026-11-17 07:23:48'),
(3, 'Pupuk Kompos Organik - Karung Tani (25 kg)', 25.00, 30, 37500.00, '2026-11-17 07:23:48');

-- --------------------------------------------------------

--
-- Table structure for table `transaksi_jemput`
--

CREATE TABLE `transaksi_jemput` (
  `id_jemput` int NOT NULL,
  `id_warga` int NOT NULL,
  `id_petugas` int DEFAULT NULL,
  `estimasi_berat_kg` decimal(8,2) NOT NULL,
  `waktu_request` datetime DEFAULT CURRENT_TIMESTAMP,
  `waktu_dijemput` datetime DEFAULT NULL,
  `status_jemput` enum('menunggu','diproses','selesai','ditolak') DEFAULT 'menunggu',
  `total_berat_aktual_kg` decimal(8,2) DEFAULT '0.00',
  `total_rupiah` decimal(12,2) DEFAULT '0.00',
  `catatan_petugas` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `transaksi_jemput`
--

INSERT INTO `transaksi_jemput` (`id_jemput`, `id_warga`, `id_petugas`, `estimasi_berat_kg`, `waktu_request`, `waktu_dijemput`, `status_jemput`, `total_berat_aktual_kg`, `total_rupiah`, `catatan_petugas`) VALUES
(1, 4, 3, 25.00, '2026-11-10 08:30:00', '2026-11-10 10:15:00', 'selesai', 27.00, 23000.00, 'Sampah sudah dipilah rapi dalam karung terpisah'),
(2, 5, 3, 15.00, '2026-11-12 09:00:00', '2026-11-12 11:00:00', 'selesai', 16.00, 5100.00, 'Sampah dapur masih tercampur sedikit kantong plastik'),
(3, 4, NULL, 5.50, '2026-11-16 14:20:00', NULL, 'menunggu', 0.00, 0.00, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id_user` int NOT NULL,
  `id_wilayah` int DEFAULT NULL,
  `nik` varchar(20) DEFAULT NULL,
  `nama_lengkap` varchar(100) NOT NULL,
  `no_hp` varchar(20) NOT NULL,
  `password` varchar(255) NOT NULL,
  `alamat_lengkap` text,
  `koordinat_maps` varchar(100) DEFAULT NULL,
  `role` enum('admin','rtrw','warga','petugas','pembeli') NOT NULL,
  `status_akun` enum('pending','aktif','nonaktif') DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id_user`, `id_wilayah`, `nik`, `nama_lengkap`, `no_hp`, `password`, `alamat_lengkap`, `koordinat_maps`, `role`, `status_akun`, `created_at`) VALUES
(1, NULL, '3577010101900001', 'Admin Bank Sampah Pusat', '081111111101', '$2y$10$hashpasswordadmin', 'Jl. Raya Demangan No. 10, Madiun', '-7.6412, 111.5234', 'admin', 'aktif', '2026-11-17 07:23:48'),
(2, 1, '3577010202800002', 'Bapak Sutrisno (Ketua RT 01)', '081234567801', '$2y$10$hashpasswordrt01', 'Jl. Melati No. 05 RT 01/RW 03', '-7.6420, 111.5240', 'rtrw', 'aktif', '2026-11-17 07:23:48'),
(3, NULL, '3577010303950003', 'Rizky Pratama (Kurir)', '081333333303', '$2y$10$hashpasswordkurir', 'Jl. Anggrek No. 12, Madiun', '-7.6405, 111.5220', 'petugas', 'aktif', '2026-11-17 07:23:48'),
(4, 1, '3577014404850004', 'Ibu Siti Aminah', '081444444404', '$2y$10$hashpasswordwarga1', 'Jl. Melati Gang 2 No. 14 RT 01', '-7.6425, 111.5245', 'warga', 'aktif', '2026-11-17 07:23:48'),
(5, 1, '3577010505780005', 'Bapak Joko Susilo', '081555555505', '$2y$10$hashpasswordwarga2', 'Jl. Melati Gang 3 No. 08 RT 01', '-7.6430, 111.5250', 'warga', 'aktif', '2026-11-17 07:23:48'),
(6, 2, '3577014606920006', 'Ibu Dewi Lestari (Menunggu Verifikasi)', '081666666606', '$2y$10$hashpasswordwarga3', 'Jl. Kenanga No. 21 RT 02', '-7.6440, 111.5260', 'warga', 'pending', '2026-11-17 07:23:48'),
(7, NULL, '3577010707750007', 'Pak Slamet (Petani / Pembeli)', '081777777707', '$2y$10$hashpasswordpembeli1', 'Desa Banjarsari, Kab. Madiun', '-7.6510, 111.5310', 'pembeli', 'aktif', '2026-11-17 07:23:48'),
(8, NULL, '3577014808940008', 'Mbak Nabila (Pehobi Tanaman)', '081888888808', '$2y$10$hashpasswordpembeli2', 'Perum Griya Indah Blok C-4, Madiun', '-7.6380, 111.5190', 'pembeli', 'aktif', '2026-11-17 07:23:48');

-- --------------------------------------------------------

--
-- Table structure for table `wilayah_rtrw`
--

CREATE TABLE `wilayah_rtrw` (
  `id_wilayah` int NOT NULL,
  `nama_rt` varchar(10) NOT NULL,
  `nama_rw` varchar(10) NOT NULL,
  `kelurahan` varchar(100) NOT NULL,
  `nama_ketua_rt` varchar(100) NOT NULL,
  `no_hp_rt` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `wilayah_rtrw`
--

INSERT INTO `wilayah_rtrw` (`id_wilayah`, `nama_rt`, `nama_rw`, `kelurahan`, `nama_ketua_rt`, `no_hp_rt`) VALUES
(1, 'RT 01', 'RW 03', 'Kelurahan Demangan', 'Bapak Sutrisno', '081234567801'),
(2, 'RT 02', 'RW 03', 'Kelurahan Demangan', 'Bapak Hendra Wijaya', '081234567802');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `detail_jemput`
--
ALTER TABLE `detail_jemput`
  ADD PRIMARY KEY (`id_detail`),
  ADD KEY `id_jemput` (`id_jemput`),
  ADD KEY `id_kategori` (`id_kategori`);

--
-- Indexes for table `dompet_saldo`
--
ALTER TABLE `dompet_saldo`
  ADD PRIMARY KEY (`id_dompet`),
  ADD UNIQUE KEY `id_user` (`id_user`);

--
-- Indexes for table `kategori_sampah`
--
ALTER TABLE `kategori_sampah`
  ADD PRIMARY KEY (`id_kategori`);

--
-- Indexes for table `penarikan_saldo`
--
ALTER TABLE `penarikan_saldo`
  ADD PRIMARY KEY (`id_tarik`),
  ADD KEY `id_warga` (`id_warga`),
  ADD KEY `id_petugas_pencair` (`id_petugas_pencair`);

--
-- Indexes for table `penjualan_kompos`
--
ALTER TABLE `penjualan_kompos`
  ADD PRIMARY KEY (`id_penjualan`),
  ADD KEY `id_pembeli` (`id_pembeli`),
  ADD KEY `id_kompos` (`id_kompos`);

--
-- Indexes for table `produksi_kompos`
--
ALTER TABLE `produksi_kompos`
  ADD PRIMARY KEY (`id_produksi`),
  ADD UNIQUE KEY `kode_batch` (`kode_batch`),
  ADD KEY `id_kompos` (`id_kompos`);

--
-- Indexes for table `stok_kompos`
--
ALTER TABLE `stok_kompos`
  ADD PRIMARY KEY (`id_kompos`);

--
-- Indexes for table `transaksi_jemput`
--
ALTER TABLE `transaksi_jemput`
  ADD PRIMARY KEY (`id_jemput`),
  ADD KEY `id_warga` (`id_warga`),
  ADD KEY `id_petugas` (`id_petugas`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id_user`),
  ADD UNIQUE KEY `no_hp` (`no_hp`),
  ADD UNIQUE KEY `nik` (`nik`),
  ADD KEY `id_wilayah` (`id_wilayah`);

--
-- Indexes for table `wilayah_rtrw`
--
ALTER TABLE `wilayah_rtrw`
  ADD PRIMARY KEY (`id_wilayah`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `detail_jemput`
--
ALTER TABLE `detail_jemput`
  MODIFY `id_detail` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `dompet_saldo`
--
ALTER TABLE `dompet_saldo`
  MODIFY `id_dompet` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `kategori_sampah`
--
ALTER TABLE `kategori_sampah`
  MODIFY `id_kategori` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `penarikan_saldo`
--
ALTER TABLE `penarikan_saldo`
  MODIFY `id_tarik` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `penjualan_kompos`
--
ALTER TABLE `penjualan_kompos`
  MODIFY `id_penjualan` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `produksi_kompos`
--
ALTER TABLE `produksi_kompos`
  MODIFY `id_produksi` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `stok_kompos`
--
ALTER TABLE `stok_kompos`
  MODIFY `id_kompos` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `transaksi_jemput`
--
ALTER TABLE `transaksi_jemput`
  MODIFY `id_jemput` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id_user` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `wilayah_rtrw`
--
ALTER TABLE `wilayah_rtrw`
  MODIFY `id_wilayah` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `detail_jemput`
--
ALTER TABLE `detail_jemput`
  ADD CONSTRAINT `detail_jemput_ibfk_1` FOREIGN KEY (`id_jemput`) REFERENCES `transaksi_jemput` (`id_jemput`),
  ADD CONSTRAINT `detail_jemput_ibfk_2` FOREIGN KEY (`id_kategori`) REFERENCES `kategori_sampah` (`id_kategori`);

--
-- Constraints for table `dompet_saldo`
--
ALTER TABLE `dompet_saldo`
  ADD CONSTRAINT `dompet_saldo_ibfk_1` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`);

--
-- Constraints for table `penarikan_saldo`
--
ALTER TABLE `penarikan_saldo`
  ADD CONSTRAINT `penarikan_saldo_ibfk_1` FOREIGN KEY (`id_warga`) REFERENCES `users` (`id_user`),
  ADD CONSTRAINT `penarikan_saldo_ibfk_2` FOREIGN KEY (`id_petugas_pencair`) REFERENCES `users` (`id_user`);

--
-- Constraints for table `penjualan_kompos`
--
ALTER TABLE `penjualan_kompos`
  ADD CONSTRAINT `penjualan_kompos_ibfk_1` FOREIGN KEY (`id_pembeli`) REFERENCES `users` (`id_user`),
  ADD CONSTRAINT `penjualan_kompos_ibfk_2` FOREIGN KEY (`id_kompos`) REFERENCES `stok_kompos` (`id_kompos`);

--
-- Constraints for table `produksi_kompos`
--
ALTER TABLE `produksi_kompos`
  ADD CONSTRAINT `produksi_kompos_ibfk_1` FOREIGN KEY (`id_kompos`) REFERENCES `stok_kompos` (`id_kompos`);

--
-- Constraints for table `transaksi_jemput`
--
ALTER TABLE `transaksi_jemput`
  ADD CONSTRAINT `transaksi_jemput_ibfk_1` FOREIGN KEY (`id_warga`) REFERENCES `users` (`id_user`),
  ADD CONSTRAINT `transaksi_jemput_ibfk_2` FOREIGN KEY (`id_petugas`) REFERENCES `users` (`id_user`);

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_ibfk_1` FOREIGN KEY (`id_wilayah`) REFERENCES `wilayah_rtrw` (`id_wilayah`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
