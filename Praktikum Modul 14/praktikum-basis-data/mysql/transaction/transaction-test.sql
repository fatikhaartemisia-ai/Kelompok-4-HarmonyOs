-- ============================================================================
-- Pengujian Transaksi ACID pada InnoDB (Persiapan & Skenario 1-5)
-- Database: bank_sampah_digital (MySQL/MariaDB)
-- ============================================================================

-- F.1 Persiapan Tabel Uji (Salinan dari data latihan id <= 8)
DROP TABLE IF EXISTS detail_jemput_uji;
DROP TABLE IF EXISTS transaksi_jemput_uji;
DROP TABLE IF EXISTS dompet_saldo_uji;

CREATE TABLE dompet_saldo_uji LIKE dompet_saldo;
INSERT INTO dompet_saldo_uji SELECT * FROM dompet_saldo;

CREATE TABLE transaksi_jemput_uji LIKE transaksi_jemput;
INSERT INTO transaksi_jemput_uji SELECT * FROM transaksi_jemput WHERE id_jemput <= 8;

CREATE TABLE detail_jemput_uji LIKE detail_jemput;
INSERT INTO detail_jemput_uji SELECT * FROM detail_jemput WHERE id_jemput <= 8;

ALTER TABLE dompet_saldo_uji
  ADD CONSTRAINT chk_saldo_nonneg CHECK (saldo >= 0);
ALTER TABLE detail_jemput_uji
  ADD CONSTRAINT chk_berat_positif CHECK (berat_aktual > 0);

-- ----------------------------------------------------------------------------
-- Skenario 1: Transaksi berhasil (UPDATE + COMMIT) - KF-05
-- ----------------------------------------------------------------------------
START TRANSACTION;
UPDATE dompet_saldo_uji SET saldo = saldo + 5000.00 WHERE id_user = 3;
SELECT id_user, saldo FROM dompet_saldo_uji WHERE id_user = 3; -- 16860.00
COMMIT;
-- Cek dari sesi/koneksi baru:
SELECT id_user, saldo FROM dompet_saldo_uji WHERE id_user = 3; -- tetap 16860.00

-- ----------------------------------------------------------------------------
-- Skenario 2: Transaksi dibatalkan (UPDATE + ROLLBACK)
-- ----------------------------------------------------------------------------
START TRANSACTION;
UPDATE dompet_saldo_uji SET saldo = saldo + 5000.00 WHERE id_user = 5;
SELECT id_user, saldo FROM dompet_saldo_uji WHERE id_user = 5; -- 11240.00
ROLLBACK;
SELECT id_user, saldo FROM dompet_saldo_uji WHERE id_user = 5; -- kembali 6240.00

-- ----------------------------------------------------------------------------
-- Skenario 3: Beberapa operasi dalam satu transaksi (KF-04 & KF-05)
-- ----------------------------------------------------------------------------
START TRANSACTION;
INSERT INTO detail_jemput_uji (id_jemput, id_kategori, berat_aktual,
                               status_pemilahan, harga_satuan, subtotal) VALUES
 (6, 3, 5.00, 'bersih', 1200.00, 6000.00),
 (6, 1, 3.00, 'tercampur', 1000.00, 3000.00);

UPDATE transaksi_jemput_uji
SET status_jemput = 'selesai',
    tanggal_jemput = '2026-12-01 08:30:00',
    total_rupiah = 9000.00
WHERE id_jemput = 6;

UPDATE dompet_saldo_uji SET saldo = saldo + 9000.00 WHERE id_user = 4;
COMMIT;

SELECT saldo FROM dompet_saldo_uji WHERE id_user = 4;           -- 19200.00
SELECT status_jemput, total_rupiah FROM transaksi_jemput_uji
WHERE id_jemput = 6;                                            -- selesai, 9000.00
SELECT COUNT(*), SUM(subtotal) FROM detail_jemput_uji
WHERE id_jemput = 6;                                            -- 2 baris, 9000.00

-- ----------------------------------------------------------------------------
-- Skenario 4: Transaksi dengan kesalahan sebelum COMMIT (Pelanggaran CHECK)
-- ----------------------------------------------------------------------------
START TRANSACTION;
UPDATE dompet_saldo_uji SET saldo = saldo + 5000.00 WHERE id_user = 5;
INSERT INTO detail_jemput_uji (id_jemput, id_kategori, berat_aktual,
                               status_pemilahan, harga_satuan, subtotal)
VALUES (7, 3, 0, 'bersih', 1200.00, 0);
-- Akan memicu error CHECK constraint (berat_aktual > 0)
SELECT id_user, saldo FROM dompet_saldo_uji WHERE id_user = 5;  -- 11240.00 (belum di-rollback)
ROLLBACK;
SELECT id_user, saldo FROM dompet_saldo_uji WHERE id_user = 5;  -- kembali 6240.00
SELECT COUNT(*) FROM detail_jemput_uji WHERE id_jemput = 7;     -- 0

-- ----------------------------------------------------------------------------
-- Skenario 5: Aturan saldo mengendap Rp10.000 (KF-06)
-- ----------------------------------------------------------------------------
UPDATE dompet_saldo_uji SET saldo = saldo - 3000.00
WHERE id_user = 5 AND saldo - 3000.00 >= saldo_mengendap;
SELECT ROW_COUNT(); -- 0 baris berubah
