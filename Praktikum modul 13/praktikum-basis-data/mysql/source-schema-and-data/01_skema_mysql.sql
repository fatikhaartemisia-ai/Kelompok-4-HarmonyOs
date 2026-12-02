CREATE DATABASE IF NOT EXISTS bank_sampah_digital CHARACTER SET utf8mb4;
USE bank_sampah_digital;

CREATE TABLE wilayah_rtrw (
    id_wilayah INT AUTO_INCREMENT PRIMARY KEY,
    rt         VARCHAR(5)  NOT NULL,
    rw         VARCHAR(5)  NOT NULL,
    kelurahan  VARCHAR(60) NOT NULL,
    UNIQUE KEY uq_wilayah (rt, rw, kelurahan)
) ENGINE=InnoDB;

CREATE TABLE users (
    id_user         INT AUTO_INCREMENT PRIMARY KEY,
    id_wilayah      INT NULL,
    nik             CHAR(16) NULL UNIQUE,
    nama            VARCHAR(100) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    peran           ENUM('admin','ketua_rtrw','nasabah','kurir','pembeli') NOT NULL,
    status_akun     ENUM('menunggu','aktif','nonaktif') NOT NULL DEFAULT 'menunggu',
    profil_tambahan JSON NULL,
    FOREIGN KEY (id_wilayah) REFERENCES wilayah_rtrw (id_wilayah)
) ENGINE=InnoDB;

CREATE TABLE kategori_sampah (
    id_kategori     INT PRIMARY KEY,
    nama_kategori   VARCHAR(50) NOT NULL UNIQUE,
    harga_bersih    DECIMAL(10,2) NOT NULL CHECK (harga_bersih >= 0),
    harga_tercampur DECIMAL(10,2) NOT NULL CHECK (harga_tercampur >= 0)
) ENGINE=InnoDB;

CREATE TABLE transaksi_jemput (
    id_jemput       INT AUTO_INCREMENT PRIMARY KEY,
    id_nasabah      INT NOT NULL,
    id_kurir        INT NULL,
    tanggal_request DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tanggal_jemput  DATETIME NULL,
    estimasi_berat  DECIMAL(6,2) NOT NULL CHECK (estimasi_berat >= 3),
    status_jemput   ENUM('menunggu','ditugaskan','dijemput','selesai','dibatalkan')
                    NOT NULL DEFAULT 'menunggu',
    total_rupiah    DECIMAL(14,2) NOT NULL DEFAULT 0 CHECK (total_rupiah >= 0),
    FOREIGN KEY (id_nasabah) REFERENCES users (id_user),
    FOREIGN KEY (id_kurir)   REFERENCES users (id_user)
) ENGINE=InnoDB;

CREATE TABLE detail_jemput (
    id_detail         INT AUTO_INCREMENT PRIMARY KEY,
    id_jemput         INT NOT NULL,
    id_kategori       INT NOT NULL,
    berat_aktual      DECIMAL(6,2) NOT NULL CHECK (berat_aktual > 0),
    status_pemilahan  ENUM('bersih','tercampur') NOT NULL,
    harga_satuan      DECIMAL(10,2) NOT NULL,
    subtotal          DECIMAL(14,2) NOT NULL,
    catatan_pemilahan JSON NULL,
    CHECK (subtotal = ROUND(berat_aktual * harga_satuan, 2)),
    FOREIGN KEY (id_jemput)   REFERENCES transaksi_jemput (id_jemput),
    FOREIGN KEY (id_kategori) REFERENCES kategori_sampah (id_kategori)
) ENGINE=InnoDB;

CREATE TABLE dompet_saldo (
    id_dompet       INT AUTO_INCREMENT PRIMARY KEY,
    id_user         INT NOT NULL UNIQUE,
    saldo           DECIMAL(14,2) NOT NULL DEFAULT 0 CHECK (saldo >= 0),
    saldo_mengendap DECIMAL(14,2) NOT NULL DEFAULT 10000,
    FOREIGN KEY (id_user) REFERENCES users (id_user)
) ENGINE=InnoDB;

CREATE TABLE penarikan_saldo (
    id_penarikan      INT AUTO_INCREMENT PRIMARY KEY,
    id_dompet         INT NOT NULL,
    jumlah            DECIMAL(14,2) NOT NULL CHECK (jumlah > 0),
    metode            ENUM('online','offline') NOT NULL,
    kode_unik         CHAR(6) NULL,
    status            ENUM('diajukan','disetujui','dicairkan','ditolak') NOT NULL,
    tanggal_pengajuan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (metode = 'online' OR kode_unik IS NOT NULL),
    FOREIGN KEY (id_dompet) REFERENCES dompet_saldo (id_dompet)
) ENGINE=InnoDB;
