CREATE DATABASE IF NOT EXISTS banksampah_crdb;
SET database = banksampah_crdb;

CREATE TYPE enum_pemilahan AS ENUM ('bersih', 'tercampur');
CREATE TYPE enum_status_jemput AS ENUM
    ('menunggu', 'ditugaskan', 'dijemput', 'selesai', 'dibatalkan');

CREATE TABLE wilayah_rtrw (
    id_wilayah UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rt         STRING NOT NULL,
    rw         STRING NOT NULL,
    kelurahan  STRING NOT NULL,
    UNIQUE (rt, rw, kelurahan)
);

CREATE TABLE users (
    id_user         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_wilayah      UUID REFERENCES wilayah_rtrw (id_wilayah),
    nik             STRING UNIQUE CHECK (nik IS NULL OR length(nik) = 16),
    nama            STRING NOT NULL,
    password_hash   STRING NOT NULL,
    peran           STRING NOT NULL
        CHECK (peran IN ('admin', 'ketua_rtrw', 'nasabah', 'kurir', 'pembeli')),
    status_akun     STRING NOT NULL DEFAULT 'menunggu'
        CHECK (status_akun IN ('menunggu', 'aktif', 'nonaktif')),
    profil_tambahan JSONB
);

CREATE TABLE kategori_sampah (
    id_kategori     INT PRIMARY KEY,
    nama_kategori   STRING NOT NULL UNIQUE,
    harga_bersih    DECIMAL(10,2) NOT NULL CHECK (harga_bersih >= 0),
    harga_tercampur DECIMAL(10,2) NOT NULL CHECK (harga_tercampur >= 0)
);

CREATE TABLE transaksi_jemput (
    id_jemput       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_nasabah      UUID NOT NULL REFERENCES users (id_user),
    id_kurir        UUID REFERENCES users (id_user),
    tanggal_request TIMESTAMP NOT NULL DEFAULT now(),
    tanggal_jemput  TIMESTAMP,
    estimasi_berat  DECIMAL(6,2) NOT NULL CHECK (estimasi_berat >= 3),
    status_jemput   enum_status_jemput NOT NULL DEFAULT 'menunggu',
    total_rupiah    DECIMAL(14,2) NOT NULL DEFAULT 0 CHECK (total_rupiah >= 0),
    INDEX idx_jemput_status_tgl (status_jemput, tanggal_jemput)
);

CREATE TABLE detail_jemput (
    id_detail         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_jemput         UUID NOT NULL REFERENCES transaksi_jemput (id_jemput),
    id_kategori       INT NOT NULL REFERENCES kategori_sampah (id_kategori),
    berat_aktual      DECIMAL(6,2) NOT NULL CHECK (berat_aktual > 0),
    status_pemilahan  enum_pemilahan NOT NULL,
    harga_satuan      DECIMAL(10,2) NOT NULL,
    subtotal          DECIMAL(14,2) NOT NULL,
    catatan_pemilahan JSONB,
    CHECK (subtotal = round(berat_aktual * harga_satuan, 2)),
    INDEX idx_detail_jemput (id_jemput)
        STORING (id_kategori, berat_aktual, status_pemilahan, subtotal)
);

CREATE TABLE dompet_saldo (
    id_dompet       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_user         UUID NOT NULL UNIQUE REFERENCES users (id_user),
    saldo           DECIMAL(14,2) NOT NULL DEFAULT 0 CHECK (saldo >= 0),
    saldo_mengendap DECIMAL(14,2) NOT NULL DEFAULT 10000
);

CREATE TABLE penarikan_saldo (
    id_penarikan      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_dompet         UUID NOT NULL REFERENCES dompet_saldo (id_dompet),
    jumlah            DECIMAL(14,2) NOT NULL CHECK (jumlah > 0),
    metode            STRING NOT NULL CHECK (metode IN ('online', 'offline')),
    kode_unik         STRING CHECK (kode_unik IS NULL OR length(kode_unik) = 6),
    status            STRING NOT NULL
        CHECK (status IN ('diajukan', 'disetujui', 'dicairkan', 'ditolak')),
    tanggal_pengajuan TIMESTAMP NOT NULL DEFAULT now(),
    CHECK (metode = 'online' OR kode_unik IS NOT NULL)
);

CREATE VIEW v_setoran_wilayah AS
SELECT w.rt, w.rw,
       date_trunc('month', t.tanggal_jemput) AS bulan,
       k.nama_kategori, d.status_pemilahan,
       SUM(d.berat_aktual) AS total_kg,
       SUM(d.subtotal)     AS total_rupiah
FROM detail_jemput d
JOIN transaksi_jemput t ON t.id_jemput   = d.id_jemput
JOIN users u            ON u.id_user     = t.id_nasabah
JOIN wilayah_rtrw w     ON w.id_wilayah  = u.id_wilayah
JOIN kategori_sampah k  ON k.id_kategori = d.id_kategori
WHERE t.status_jemput = 'selesai'
GROUP BY w.rt, w.rw, date_trunc('month', t.tanggal_jemput),
         k.nama_kategori, d.status_pemilahan;
