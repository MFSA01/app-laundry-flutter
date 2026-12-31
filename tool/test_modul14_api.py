# Jalankan hanya pada database pengujian. Skrip ini membuat transaksi.
import json
import os
from urllib.request import Request, urlopen
from urllib.error import HTTPError
from uuid import uuid4


def request(path, method='GET', body=None, token=None, status=200):
    headers = {'Content-Type': 'application/json'}
    if token:
        headers['Authorization'] = f'Bearer {token}'
    data = json.dumps(body).encode() if body is not None else None
    req = Request(os.environ['SMARTLAUNDRY_TEST_API'] + '/' + path,
                  data=data, headers=headers, method=method)
    try:
        response = urlopen(req, timeout=10)
    except HTTPError as error:
        response = error
    with response:
        result = json.load(response)
        assert response.code == status, (path, response.code, result)
        return result['data']


def run():
    token = request('auth/login.php', 'POST', {
        'email': 'staff@laundry.com', 'password': os.environ['SMARTLAUNDRY_TEST_PASSWORD']
    })['token']
    try:
        for kind, nominal, state in [
            ('DP', 10000, 'DP'), ('Lunas', 28000, 'Lunas'),
            ('Bayar Nanti', 0, 'Belum Bayar'),
        ]:
            result = request('transaksi.php', 'POST', {
                'request_id': uuid4().hex,
                'pelanggan_id': 'P001',
                'estimasi_selesai': '2099-01-01 10:00:00',
                'items': [{'layanan_id': 'L001', 'durasi': 'Reguler',
                           'harga': 8000, 'jumlah': 3.5}],
                'pembayaran': {'jenis': kind, 'nominal': nominal,
                               'metode': 'Tunai' if nominal else None},
            }, token, 201)
            path = f"transaksi.php?id={result['id']}"
            detail = request(path, token=token)
            assert detail['total'] == 28000
            assert detail['status_pembayaran'] == state
            assert len(detail['items']) == 1
            print(kind, 'OK')
            if kind == 'DP':
                request('pembayaran.php', 'POST', {
                    'transaksi_id': result['id'], 'nominal': 18000, 'metode': 'QRIS',
                }, token, 201)
                request(path, 'PUT', {'status_laundry': 'Selesai'}, token, 409)
                for status in ['Dicuci', 'Disetrika', 'Siap Diambil', 'Selesai']:
                    request(path, 'PUT', {'status_laundry': status}, token)
                detail = request(path, token=token)
                assert detail['status_laundry'] == 'Selesai'
                assert detail['status_pembayaran'] == 'Lunas'
                assert len(detail['pembayaran']) == 2
                assert len(detail['riwayat_status']) == 4
                print('Pelunasan, transisi status dan riwayat OK')
    finally:
        request('auth/logout.php', 'POST', {}, token)
    request('auth/me.php', token=token, status=401)
    print('Pencabutan sesi OK')


if __name__ == '__main__':
    run()
