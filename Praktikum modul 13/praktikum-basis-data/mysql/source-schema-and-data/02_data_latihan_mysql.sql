USE bank_sampah_digital;

INSERT INTO wilayah_rtrw (id_wilayah, rt, rw, kelurahan) VALUES
    (1, '01', '03', 'Oro-oro Ombo'),
    (2, '02', '03', 'Oro-oro Ombo'),
    (3, '05', '01', 'Kartoharjo');

INSERT INTO users (id_user, id_wilayah, nik, nama, password_hash, peran, status_akun, profil_tambahan) VALUES
    (1, NULL, '3577000000000001', 'Admin Pusat',   'hash_dummy', 'admin',      'aktif', NULL),
    (2, 1,    '3577000000000002', 'Hartono',       'hash_dummy', 'ketua_rtrw', 'aktif', NULL),
    (3, 1,    '3577000000000003', 'Siti Aminah',   'hash_dummy', 'nasabah',    'aktif',
        '{"alamat": "Jl. Pahlawan No. 12", "telepon": "081200000003"}'),
    (4, 1,    '3577000000000004', 'Budi Santoso',  'hash_dummy', 'nasabah',    'aktif',
        '{"alamat": "Jl. Pahlawan No. 18", "telepon": "081200000004"}'),
    (5, 2,    '3577000000000005', 'Dewi Lestari',  'hash_dummy', 'nasabah',    'aktif',
        '{"alamat": "Jl. Mawar No. 5", "telepon": "081200000005"}'),
    (6, 3,    '3577000000000006', 'Siti Rahayu',   'hash_dummy', 'nasabah',    'aktif',
        '{"alamat": "Jl. Kartini No. 21", "telepon": "081200000006"}'),
    (7, NULL, '3577000000000007', 'Agus Prasetyo', 'hash_dummy', 'kurir',      'aktif', NULL),
    (8, NULL, '3577000000000008', 'Joko Wahyudi',  'hash_dummy', 'pembeli',    'aktif', NULL);

INSERT INTO kategori_sampah (id_kategori, nama_kategori, harga_bersih, harga_tercampur) VALUES
    (1, 'Kotoran Ternak', 1500, 1000),
    (2, 'Sampah Kebun',   1000,  700),
    (3, 'Sampah Dapur',   1200,  800);

INSERT INTO transaksi_jemput
    (id_jemput, id_nasabah, id_kurir, tanggal_request, tanggal_jemput, estimasi_berat, status_jemput, total_rupiah) VALUES
    (1, 3, 7,    '2026-11-02 07:00:00', '2026-11-03 08:00:00',  6.00, 'selesai',    6700.00),
    (2, 4, 7,    '2026-11-04 07:30:00', '2026-11-05 08:30:00', 10.00, 'selesai',   12200.00),
    (3, 5, 7,    '2026-11-10 07:00:00', '2026-11-11 09:00:00',  5.00, 'selesai',    6240.00),
    (4, 6, 7,    '2026-11-12 07:00:00', '2026-11-13 08:00:00',  8.00, 'selesai',    9550.00),
    (5, 3, 7,    '2026-11-18 07:00:00', '2026-11-19 08:15:00',  4.00, 'selesai',    5160.00),
    (6, 4, NULL, '2026-11-28 08:00:00', NULL,                   7.00, 'menunggu',      0.00),
    (7, 5, NULL, '2026-10-30 07:00:00', NULL,                   3.50, 'dibatalkan',    0.00),
    (8, 3, 7,    '2026-10-27 07:00:00', '2026-10-28 08:00:00',  5.00, 'selesai',    5000.00);

INSERT INTO detail_jemput
    (id_detail, id_jemput, id_kategori, berat_aktual, status_pemilahan, harga_satuan, subtotal) VALUES
    (1, 1, 3, 3.50, 'bersih',    1200.00, 4200.00),
    (2, 1, 2, 2.50, 'bersih',    1000.00, 2500.00),
    (3, 2, 1, 6.00, 'bersih',    1500.00, 9000.00),
    (4, 2, 3, 4.00, 'tercampur',  800.00, 3200.00),
    (5, 3, 3, 5.20, 'bersih',    1200.00, 6240.00),
    (6, 4, 2, 4.00, 'tercampur',  700.00, 2800.00),
    (7, 4, 1, 4.50, 'bersih',    1500.00, 6750.00),
    (8, 5, 3, 4.30, 'bersih',    1200.00, 5160.00),
    (9, 8, 2, 5.00, 'bersih',    1000.00, 5000.00);

INSERT INTO dompet_saldo (id_dompet, id_user, saldo, saldo_mengendap) VALUES
    (1, 3, 11860.00, 10000),
    (2, 4, 10200.00, 10000),
    (3, 5,  6240.00, 10000),
    (4, 6,  9550.00, 10000);

INSERT INTO penarikan_saldo (id_penarikan, id_dompet, jumlah, metode, kode_unik, status, tanggal_pengajuan) VALUES
    (1, 1, 5000.00, 'online',  NULL,     'dicairkan', '2026-11-20 10:00:00'),
    (2, 3, 3000.00, 'online',  NULL,     'ditolak',   '2026-11-22 09:30:00'),
    (3, 2, 2000.00, 'offline', '482913', 'dicairkan', '2026-11-25 10:15:00');
