-- Create: request jemput baru (id, status, dan waktu request terisi otomatis)
INSERT INTO transaksi_jemput (id_nasabah, estimasi_berat)
VALUES ((SELECT id_user FROM users WHERE nama = 'Dewi Lestari'), 4.50);

-- Read: antrean jemput yang menunggu, alamat dibaca dari kolom JSONB
SELECT u.nama, t.estimasi_berat, t.status_jemput,
       u.profil_tambahan ->> 'alamat' AS alamat
FROM transaksi_jemput t
JOIN users u ON u.id_user = t.id_nasabah
WHERE t.status_jemput = 'menunggu'
ORDER BY t.tanggal_request;

-- Update: pembatalan request
UPDATE transaksi_jemput
SET status_jemput = 'dibatalkan'
WHERE id_nasabah = (SELECT id_user FROM users WHERE nama = 'Dewi Lestari')
  AND estimasi_berat = 4.50
  AND status_jemput = 'menunggu';

-- Delete: hapus request uji (hanya baris uji, bukan data sumber)
DELETE FROM transaksi_jemput
WHERE id_nasabah = (SELECT id_user FROM users WHERE nama = 'Dewi Lestari')
  AND estimasi_berat = 4.50
  AND status_jemput = 'dibatalkan';

SELECT COUNT(*) FROM transaksi_jemput;   -- kembali 8
