import uuid

# Namespace tetap: id lama (INT) selalu menghasilkan UUID yang sama,
# sehingga migrasi dapat diulang dan hubungan FK tetap terjaga.
NS = uuid.UUID("6f1c2b5e-3c7a-4d51-9a0e-5b1d2c3e4f60")

# Kolom berisi id (PK/FK) yang diubah dari INT menjadi UUID: kolom -> tabel asal id
# Urutan tabel: induk lebih dulu, anak kemudian (dict menjaga urutan).
PETA_UUID = {
    "wilayah_rtrw":     {"id_wilayah": "wilayah_rtrw"},
    "users":            {"id_user": "users", "id_wilayah": "wilayah_rtrw"},
    "kategori_sampah":  {},  # id_kategori tetap INT
    "transaksi_jemput": {"id_jemput": "transaksi_jemput",
                         "id_nasabah": "users", "id_kurir": "users"},
    "detail_jemput":    {"id_detail": "detail_jemput", "id_jemput": "transaksi_jemput"},
    "dompet_saldo":     {"id_dompet": "dompet_saldo", "id_user": "users"},
    "penarikan_saldo":  {"id_penarikan": "penarikan_saldo", "id_dompet": "dompet_saldo"},
}


def uid(tabel: str, nilai):
    return None if nilai is None else uuid.uuid5(NS, f"{tabel}:{nilai}")


def ubah(nilai):
    # Kolom JSON dari MySQL bisa berupa bytes; JSONB menerima teks JSON
    if isinstance(nilai, (bytes, bytearray)):
        return nilai.decode("utf-8")
    return nilai


def transformasi_baris(baris: list[dict], peta: dict[str, str]) -> tuple[list[str], list[tuple]]:
    """Mengubah baris hasil query MySQL menjadi tuple siap muat untuk CockroachDB."""
    if not baris:
        return [], []
    kolom = list(baris[0].keys())
    data = [
        tuple(uid(peta[k], r[k]) if k in peta else ubah(r[k]) for k in kolom)
        for r in baris
    ]
    return kolom, data
