-- Query Rekap Setoran per RT/RW November 2026 (KF-11)
SELECT w.rt, w.rw, k.nama_kategori, d.status_pemilahan,
       SUM(d.berat_aktual) AS total_kg,
       SUM(d.subtotal)     AS total_rupiah
FROM detail_jemput d
JOIN transaksi_jemput t ON t.id_jemput   = d.id_jemput
JOIN users u            ON u.id_user     = t.id_nasabah
JOIN wilayah_rtrw w     ON w.id_wilayah  = u.id_wilayah
JOIN kategori_sampah k  ON k.id_kategori = d.id_kategori
WHERE t.status_jemput = 'selesai'
  AND t.tanggal_jemput >= '2026-11-01'
  AND t.tanggal_jemput <  '2026-12-01'
GROUP BY w.rt, w.rw, k.nama_kategori, d.status_pemilahan
ORDER BY w.rt, w.rw, k.nama_kategori, d.status_pemilahan;

-- Query via View v_setoran_wilayah
SELECT rt, rw, nama_kategori, status_pemilahan, total_kg, total_rupiah
FROM v_setoran_wilayah
WHERE bulan >= '2026-11-01' AND bulan < '2026-12-01'
ORDER BY rt, rw, nama_kategori, status_pemilahan;

-- Validasi Keberhasilan Migrasi
SELECT 'wilayah_rtrw' AS tabel, COUNT(*) AS jumlah FROM wilayah_rtrw
UNION ALL SELECT 'users',            COUNT(*) FROM users
UNION ALL SELECT 'kategori_sampah',  COUNT(*) FROM kategori_sampah
UNION ALL SELECT 'transaksi_jemput', COUNT(*) FROM transaksi_jemput
UNION ALL SELECT 'detail_jemput',    COUNT(*) FROM detail_jemput
UNION ALL SELECT 'dompet_saldo',     COUNT(*) FROM dompet_saldo
UNION ALL SELECT 'penarikan_saldo',  COUNT(*) FROM penarikan_saldo;

SELECT COUNT(*) AS baris, SUM(berat_aktual) AS total_kg, SUM(subtotal) AS total_rupiah
FROM detail_jemput;

SELECT (SELECT SUM(total_rupiah) FROM transaksi_jemput WHERE status_jemput = 'selesai')
     - (SELECT SUM(jumlah) FROM penarikan_saldo WHERE status = 'dicairkan') AS dari_transaksi,
       (SELECT SUM(saldo) FROM dompet_saldo) AS total_saldo;
