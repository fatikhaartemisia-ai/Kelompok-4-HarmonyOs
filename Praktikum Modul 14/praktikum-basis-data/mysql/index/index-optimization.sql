-- ============================================================================
-- Pembuatan Indeks Komposit dan Pembaruan Statistik Tabel
-- Database: bank_sampah_digital (MySQL/MariaDB)
-- ============================================================================

CREATE INDEX idx_jemput_status_tgl ON transaksi_jemput (status_jemput, tanggal_jemput);
CREATE INDEX idx_jemput_status_req ON transaksi_jemput (status_jemput, tanggal_request);

ANALYZE TABLE transaksi_jemput;
