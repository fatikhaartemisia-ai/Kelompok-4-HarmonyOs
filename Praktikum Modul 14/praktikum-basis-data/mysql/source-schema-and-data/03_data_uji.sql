-- ============================================================================
-- Data Uji Volume Besar (60 Wilayah, 2.020 Users, 60.000 Transaksi, ~110.400 Detail)
-- Catatan: Gunakan syntax sesuai DBMS (MariaDB SEQUENCE / MySQL 8 CTE / CockroachDB generate_series)
-- ============================================================================

-- 60 wilayah RT/RW uji
INSERT INTO wilayah_rtrw (id_wilayah, rt, rw, kelurahan)
SELECT 100 + seq,
       LPAD((1 + ((seq - 1) % 10)), 2, '0'),
       LPAD((1 + ((seq - 1) / 10)), 2, '0'),
       'Kelurahan Uji'
FROM seq_1_to_60 AS seq;

-- 2.000 nasabah uji (id 1001-3000) dan 20 kurir uji (id 3001-3020)
INSERT INTO users (id_user, id_wilayah, nik, nama, password_hash, peran, status_akun)
SELECT 1000 + seq,
       101 + (seq % 60),
       LPAD((seq + 100), 16, '9'),
       CONCAT('Nasabah Uji ', seq),
       'hash_dummy',
       'nasabah',
       'aktif'
FROM seq_1_to_2000 AS seq;

INSERT INTO users (id_user, id_wilayah, nik, nama, password_hash, peran, status_akun)
SELECT 3000 + seq,
       NULL,
       LPAD((seq + 5000), 16, '8'),
       CONCAT('Kurir Uji ', seq),
       'hash_dummy',
       'kurir',
       'aktif'
FROM seq_1_to_20 AS seq;

-- 60.000 request jemput uji (Januari-Desember 2026)
INSERT INTO transaksi_jemput (id_jemput, id_nasabah, id_kurir, tanggal_request,
                              tanggal_jemput, estimasi_berat, status_jemput, total_rupiah)
SELECT 10000 + seq,
       1001 + ((seq * 7919) % 2000),
       CASE WHEN seq % 100 >= 97 THEN NULL ELSE 3001 + (seq % 20) END,
       TIMESTAMP '2026-01-01 07:00:00'
         + INTERVAL (seq % 345) DAY
         + INTERVAL (seq % 9) HOUR,
       CASE WHEN seq % 100 < 92 THEN
         TIMESTAMP '2026-01-02 08:00:00'
           + INTERVAL (seq % 345) DAY
           + INTERVAL (seq % 9) HOUR
       ELSE NULL END,
       3 + (seq % 12),
       CASE
         WHEN seq % 100 < 92 THEN 'selesai'
         WHEN seq % 100 < 96 THEN 'dibatalkan'
         WHEN seq % 100 < 97 THEN 'dijemput'
         ELSE 'menunggu'
       END,
       0
FROM seq_1_to_60000 AS seq;

-- 2 baris detail untuk setiap transaksi uji yang selesai
INSERT INTO detail_jemput (id_jemput, id_kategori, berat_aktual, status_pemilahan,
                           harga_satuan, subtotal)
SELECT x.id_jemput,
       k.id_kategori,
       x.berat,
       x.sp,
       CASE WHEN x.sp = 'bersih' THEN k.harga_bersih ELSE k.harga_tercampur END,
       ROUND(
         x.berat * CASE WHEN x.sp = 'bersih' THEN k.harga_bersih ELSE k.harga_tercampur END,
         2
       )
FROM (
  SELECT t.id_jemput,
         (1 + ((t.id_jemput + s.seq) % 3)) AS kat,
         (1 + ((t.id_jemput + s.seq * 3) % 7) * 0.5) AS berat,
         CASE WHEN (t.id_jemput + s.seq) % 4 = 0 THEN 'tercampur' ELSE 'bersih' END AS sp
  FROM transaksi_jemput t
  CROSS JOIN (SELECT 0 AS seq UNION ALL SELECT 1) s
  WHERE t.id_jemput > 10000
    AND t.status_jemput = 'selesai'
) x
JOIN kategori_sampah k ON k.id_kategori = x.kat;

-- Update total_rupiah pada transaksi_jemput
UPDATE transaksi_jemput t
JOIN (
  SELECT id_jemput, SUM(subtotal) AS tot
  FROM detail_jemput
  WHERE id_jemput > 10000
  GROUP BY id_jemput
) d ON d.id_jemput = t.id_jemput
SET t.total_rupiah = d.tot;

ANALYZE TABLE wilayah_rtrw, users, kategori_sampah, transaksi_jemput, detail_jemput;
