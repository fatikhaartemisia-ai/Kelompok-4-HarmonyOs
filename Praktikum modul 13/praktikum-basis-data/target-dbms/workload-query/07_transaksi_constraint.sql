-- 1) Transaksi berhasil (KF-04 dan KF-05)
BEGIN;

INSERT INTO detail_jemput
    (id_jemput, id_kategori, berat_aktual, status_pemilahan, harga_satuan, subtotal)
VALUES
 ((SELECT id_jemput FROM transaksi_jemput WHERE status_jemput = 'menunggu'
     AND id_nasabah = (SELECT id_user FROM users WHERE nama = 'Budi Santoso')),
   3, 5.00, 'bersih',    1200.00, 6000.00),
 ((SELECT id_jemput FROM transaksi_jemput WHERE status_jemput = 'menunggu'
     AND id_nasabah = (SELECT id_user FROM users WHERE nama = 'Budi Santoso')),
   1, 3.00, 'tercampur', 1000.00, 3000.00);

UPDATE transaksi_jemput
SET status_jemput = 'selesai', tanggal_jemput = '2026-12-01 08:30:00', total_rupiah = 9000.00
WHERE status_jemput = 'menunggu'
  AND id_nasabah = (SELECT id_user FROM users WHERE nama = 'Budi Santoso');

UPDATE dompet_saldo
SET saldo = saldo + 9000.00
WHERE id_user = (SELECT id_user FROM users WHERE nama = 'Budi Santoso');

COMMIT;

SELECT saldo FROM dompet_saldo
WHERE id_user = (SELECT id_user FROM users WHERE nama = 'Budi Santoso');  -- 19200.00

-- 2) Transaksi dibatalkan (rollback)
BEGIN;

UPDATE dompet_saldo SET saldo = saldo + 5000.00
WHERE id_user = (SELECT id_user FROM users WHERE nama = 'Dewi Lestari');

INSERT INTO detail_jemput
    (id_jemput, id_kategori, berat_aktual, status_pemilahan, harga_satuan, subtotal)
VALUES
 ((SELECT id_jemput FROM transaksi_jemput WHERE status_jemput = 'dibatalkan'
     AND id_nasabah = (SELECT id_user FROM users WHERE nama = 'Dewi Lestari')),
   3, 0, 'bersih', 1200.00, 0);      -- galat CHECK (SQLSTATE 23514)

ROLLBACK;

SELECT saldo FROM dompet_saldo
WHERE id_user = (SELECT id_user FROM users WHERE nama = 'Dewi Lestari');  -- tetap 6240.00

-- 3) Aturan saldo mengendap (KF-06)
UPDATE dompet_saldo
SET saldo = saldo - 3000.00
WHERE id_user = (SELECT id_user FROM users WHERE nama = 'Dewi Lestari')
  AND saldo - 3000.00 >= saldo_mengendap;      -- UPDATE 0

-- 4) Constraint relasional
INSERT INTO transaksi_jemput (id_nasabah, estimasi_berat)
VALUES ((SELECT id_user FROM users WHERE nama = 'Dewi Lestari'), 2.00);   -- 23514

INSERT INTO detail_jemput
    (id_jemput, id_kategori, berat_aktual, status_pemilahan, harga_satuan, subtotal)
VALUES (gen_random_uuid(), 1, 1.00, 'bersih', 1500.00, 1500.00);          -- 23503

-- 5) Rekap setelah pengujian (Desember 2026)
SELECT rt, rw, nama_kategori, status_pemilahan, total_kg, total_rupiah
FROM v_setoran_wilayah
WHERE bulan >= '2026-12-01' AND bulan < '2027-01-01'
ORDER BY rt, rw, nama_kategori;
