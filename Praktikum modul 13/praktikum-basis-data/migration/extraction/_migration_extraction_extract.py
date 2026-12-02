import mysql.connector


def ekstrak_tabel(cur_my, tabel: str) -> list[dict]:
    """Mengambil seluruh baris dari tabel sumber di MySQL."""
    cur_my.execute(f"SELECT * FROM {tabel}")
    return cur_my.fetchall()


def ekstrak_semua(my_conn, daftar_tabel: list[str]) -> dict[str, list[dict]]:
    """Mengambil data untuk seluruh tabel terpilih dari koneksi MySQL."""
    cur_my = my_conn.cursor(dictionary=True)
    try:
        hasil = {}
        for tabel in daftar_tabel:
            hasil[tabel] = ekstrak_tabel(cur_my, tabel)
        return hasil
    finally:
        cur_my.close()
