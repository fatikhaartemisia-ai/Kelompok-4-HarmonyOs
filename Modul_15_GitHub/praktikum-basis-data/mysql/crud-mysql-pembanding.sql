-- Pembanding Modul 15: perintah yang sama pada MySQL/MariaDB (DBMS sumber).
-- Dijalankan pada salinan/uji saja; DBMS tujuan tetap CockroachDB.
USE bank_sampah_digital;

SELECT t.id_jemput, u.nama AS nasabah, w.id_wilayah,
       t.tanggal_request, t.estimasi_berat, t.status_jemput
FROM transaksi_jemput t
JOIN users u        ON u.id_user    = t.id_nasabah
JOIN wilayah_rtrw w ON w.id_wilayah = u.id_wilayah
WHERE t.status_jemput = 'menunggu' AND w.id_wilayah = 101
ORDER BY t.tanggal_request
LIMIT 10;

INSERT INTO transaksi_jemput
  (id_jemput, id_nasabah, id_kurir, tanggal_request, tanggal_jemput,
   estimasi_berat, status_jemput, total_rupiah)
VALUES
  (90001, 1001, NULL, '2026-12-14 08:00:00', NULL, 6, 'menunggu', 0),
  (90002, 1002, NULL, '2026-12-14 08:15:00', NULL, 4, 'menunggu', 0);
SELECT ROW_COUNT();   -- 2

UPDATE transaksi_jemput SET id_kurir = 3001, status_jemput = 'dijemput' WHERE id_jemput = 90001;
UPDATE transaksi_jemput SET estimasi_berat = 8 WHERE id_jemput = 90002;

DELETE FROM transaksi_jemput WHERE id_jemput IN (90001, 90002);
SELECT ROW_COUNT();   -- 2
SELECT * FROM transaksi_jemput WHERE id_jemput >= 90001;   -- 0 baris
