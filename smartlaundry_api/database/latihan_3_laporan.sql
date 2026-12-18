-- Latihan 3 Modul 12 - laporan transaksi dan pembayaran.
-- Jalankan: mysql -u root smart_laundry < database/latihan_3_laporan.sql

USE smart_laundry;

-- Ringkasan keseluruhan transaksi (tidak menggandakan nilai akibat JOIN pembayaran).
SELECT
  COUNT(*) AS jumlah_transaksi,
  COALESCE(SUM(t.total), 0) AS total_tagihan,
  (SELECT COALESCE(SUM(p.nominal), 0) FROM pembayaran p) AS total_pemasukan,
  COALESCE(
    SUM(
      GREATEST(
        CAST(t.total AS SIGNED) - CAST(COALESCE(b.dibayar, 0) AS SIGNED),
        0
      )
    ),
    0
  ) AS total_piutang
FROM transaksi t
LEFT JOIN (
  SELECT transaksi_id, SUM(nominal) AS dibayar
  FROM pembayaran
  GROUP BY transaksi_id
) b ON b.transaksi_id = t.id;

-- Jumlah transaksi per status laundry.
SELECT status_laundry, COUNT(*) AS jumlah_transaksi
FROM transaksi
GROUP BY status_laundry
ORDER BY FIELD(status_laundry, 'Diterima', 'Dicuci', 'Disetrika', 'Siap Diambil', 'Selesai');
