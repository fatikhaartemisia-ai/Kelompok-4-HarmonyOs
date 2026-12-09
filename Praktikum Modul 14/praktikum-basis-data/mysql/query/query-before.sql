-- ============================================================================
-- Query A dan Query B Sebelum Optimisasi
-- Database: bank_sampah_digital (MySQL/MariaDB)
-- ============================================================================

-- Query A: Rekap volume setoran sampah per RT/RW bulan November 2026 (KF-11)
SELECT w.rt, w.rw, k.nama_kategori, d.status_pemilahan,
       SUM(d.berat_aktual) AS total_kg,
       SUM(d.subtotal)     AS total_rupiah
FROM detail_jemput d
JOIN transaksi_jemput t ON t.id_jemput   = d.id_jemput
JOIN users u            ON u.id_user     = t.id_nasabah
JOIN wilayah_rtrw w     ON w.id_wilayah  = u.id_wilayah
JOIN kategori_sampah k  ON k.id_kategori = d.id_kategori
WHERE t.status_jemput = 'selesai'
  AND DATE_FORMAT(t.tanggal_jemput, '%Y-%m') = '2026-11'
GROUP BY w.rt, w.rw, k.nama_kategori, d.status_pemilahan
ORDER BY w.rt, w.rw, k.nama_kategori, d.status_pemilahan;

-- Query B: Daftar antrean penjemputan yang berstatus menunggu (KF-03)
SELECT *
FROM transaksi_jemput
WHERE status_jemput = 'menunggu'
ORDER BY tanggal_request;
