-- =====================================================================
-- Modul 15 - Unjuk kerja CRUD pada DBMS tujuan (CockroachDB)
-- Proyek : Aplikasi Bank Sampah Organik & Penjualan Kompos Digital (SDG 12)
-- Database: bank_sampah_digital (hasil migrasi selektif Modul 13)
-- Data uji CRUD memakai id_jemput >= 90001 agar tidak bentrok dengan
-- data latihan (id <= 8) dan data uji Modul 14 (id 10001-70000).
-- Skrip dapat dijalankan ulang: bagian 5 menghapus semua data uji CRUD.
-- =====================================================================
SET DATABASE = bank_sampah_digital;

-- 0. KONDISI AWAL ------------------------------------------------------
SELECT version();
SELECT COUNT(*) AS total_jemput     FROM transaksi_jemput;                                  -- 60008
SELECT COUNT(*) AS antrean_menunggu FROM transaksi_jemput WHERE status_jemput = 'menunggu'; -- 1801
SELECT COUNT(*) AS data_crud        FROM transaksi_jemput WHERE id_jemput >= 90001;          -- 0

-- 1. SELECT : antrean jemput berstatus menunggu di satu wilayah (KF-03) --
SELECT t.id_jemput, u.nama AS nasabah, w.id_wilayah,
       t.tanggal_request, t.estimasi_berat, t.status_jemput
FROM transaksi_jemput t
JOIN users u         ON u.id_user    = t.id_nasabah
JOIN wilayah_rtrw w  ON w.id_wilayah = u.id_wilayah
WHERE t.status_jemput = 'menunggu'
  AND w.id_wilayah = 101
ORDER BY t.tanggal_request
LIMIT 10;

-- 2. INSERT : dua request jemput baru dari nasabah uji (KF-03) ----------
INSERT INTO transaksi_jemput
  (id_jemput, id_nasabah, id_kurir, tanggal_request, tanggal_jemput,
   estimasi_berat, status_jemput, total_rupiah)
VALUES
  (90001, 1001, NULL, '2026-12-14 08:00:00+07', NULL, 6, 'menunggu', 0),
  (90002, 1002, NULL, '2026-12-14 08:15:00+07', NULL, 4, 'menunggu', 0)
RETURNING id_jemput, id_nasabah, status_jemput;

SELECT COUNT(*) AS total_jemput     FROM transaksi_jemput;                                  -- 60010
SELECT COUNT(*) AS antrean_menunggu FROM transaksi_jemput WHERE status_jemput = 'menunggu'; -- 1803

-- 3. UPDATE : petugas menugaskan kurir & koreksi estimasi berat ----------
UPDATE transaksi_jemput
SET id_kurir = 3001, status_jemput = 'dijemput'
WHERE id_jemput = 90001
RETURNING id_jemput, id_kurir, status_jemput;

UPDATE transaksi_jemput
SET estimasi_berat = 8
WHERE id_jemput = 90002
RETURNING id_jemput, estimasi_berat;

SELECT id_jemput, id_kurir, estimasi_berat, status_jemput
FROM transaksi_jemput
WHERE id_jemput IN (90001, 90002)
ORDER BY id_jemput;
SELECT COUNT(*) AS antrean_menunggu FROM transaksi_jemput WHERE status_jemput = 'menunggu'; -- 1802

-- 4. DELETE : hapus data uji CRUD secara terkontrol -----------------------
-- Bila suatu request sudah punya baris di detail_jemput, hapus detail lebih dulu
-- (foreign key), mis.: DELETE FROM detail_jemput WHERE id_jemput IN (90001, 90002);
DELETE FROM transaksi_jemput
WHERE id_jemput IN (90001, 90002)
RETURNING id_jemput;

-- 5. VERIFIKASI SETELAH DELETE -------------------------------------------
SELECT * FROM transaksi_jemput WHERE id_jemput >= 90001;                                     -- 0 baris
SELECT COUNT(*) AS total_jemput     FROM transaksi_jemput;                                  -- 60008
SELECT COUNT(*) AS antrean_menunggu FROM transaksi_jemput WHERE status_jemput = 'menunggu'; -- 1801
