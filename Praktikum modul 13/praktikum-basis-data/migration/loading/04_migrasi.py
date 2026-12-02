import os
import uuid
import mysql.connector
import psycopg2
from psycopg2.extras import execute_values, register_uuid

register_uuid()

# Namespace tetap: id lama (INT) selalu menghasilkan UUID yang sama,
# sehingga migrasi dapat diulang dan hubungan FK tetap terjaga.
NS = uuid.UUID("6f1c2b5e-3c7a-4d51-9a0e-5b1d2c3e4f60")

def uid(tabel, nilai):
    return None if nilai is None else uuid.uuid5(NS, f"{tabel}:{nilai}")

# kolom berisi id (PK/FK) yang diubah dari INT menjadi UUID: kolom -> tabel asal id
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

def ubah(nilai):
    # kolom JSON dari MySQL bisa berupa bytes; JSONB menerima teks JSON
    if isinstance(nilai, (bytes, bytearray)):
        return nilai.decode("utf-8")
    return nilai

my = mysql.connector.connect(
    host="localhost",
    database=os.environ.get("MYSQL_DB", "bank_sampah_latihan"),
    user=os.environ["MYSQL_USER"],
    password=os.environ.get("MYSQL_PASSWORD", "")
)
crdb = psycopg2.connect(os.environ["CRDB_URL"])
cur_my = my.cursor(dictionary=True)

with crdb, crdb.cursor() as cur_pg:      # satu transaksi: semua berhasil atau tidak sama sekali
    for tabel, peta in PETA_UUID.items():
        cur_my.execute(f"SELECT * FROM {tabel}")
        baris = cur_my.fetchall()
        if not baris:
            continue
        kolom = list(baris[0].keys())
        data = [tuple(uid(peta[k], r[k]) if k in peta else ubah(r[k]) for k in kolom)
                for r in baris]
        execute_values(
            cur_pg,
            f"INSERT INTO {tabel} ({', '.join(kolom)}) VALUES %s ON CONFLICT DO NOTHING",
            data)
        print(f"{tabel}: {len(data)} baris dimigrasikan")

my.close()
crdb.close()
