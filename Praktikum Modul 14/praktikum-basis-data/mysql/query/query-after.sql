-- ============================================================================
-- Query A dan Query B Sesudah Optimisasi
-- Database: bank_sampah_digital (MySQL/MariaDB)
-- ============================================================================

-- Query A (Sesudah): Mengubah filter DATE_FORMAT menjadi rentang tanggal (sargable)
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

-- Query B (Sesudah): Memilih kolom yang dibutuhkan saja tanpa SELECT *
SELECT id_jemput, id_nasabah, tanggal_request, estimasi_berat
FROM transaksi_jemput
WHERE status_jemput = 'menunggu'
ORDER BY tanggal_request;
