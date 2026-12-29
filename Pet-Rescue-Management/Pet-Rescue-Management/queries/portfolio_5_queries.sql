USE TrungTamCuuTroThuCung_V3;

-- Q1. Basic filtering + sorting: active employees.
SELECT NhanVienID, HoTen, ChucVu, ChuyenMon, NgayVaoLam
FROM NHAN_VIEN
WHERE NgayNghiViec IS NULL
ORDER BY ChucVu, HoTen;

-- Q2. JOIN + GROUP BY + HAVING: current occupancy by shelter area.
SELECT k.KhuID, k.TenKhu, k.SucChua,
       COUNT(DISTINCT lt.ThuCungID) AS SoThuDangLuuTru,
       ROUND(COUNT(DISTINCT lt.ThuCungID) * 100.0 / k.SucChua, 2) AS TyLeLapDayPhanTram
FROM KHU_NUOI k
LEFT JOIN LUU_TRU lt
       ON lt.KhuID = k.KhuID AND lt.NgayRa IS NULL
GROUP BY k.KhuID, k.TenKhu, k.SucChua
HAVING COUNT(DISTINCT lt.ThuCungID) > 0
ORDER BY TyLeLapDayPhanTram DESC, k.TenKhu;

-- Q3. NOT EXISTS: pets currently staying without an active care assignment.
SELECT tc.ThuCungID, tc.TenThuCung, k.TenKhu, lt.NgayVao
FROM THU_CUNG tc
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
JOIN KHU_NUOI k ON k.KhuID = lt.KhuID
WHERE lt.NgayRa IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM PHAN_CONG_CHAM_SOC pc
      WHERE pc.ThuCungID = tc.ThuCungID
        AND pc.NgayKetThuc IS NULL
  )
ORDER BY lt.NgayVao, tc.ThuCungID;

-- Q4. Nested query + aggregation: breeds with above-average adoption application volume.
SELECT l.TenLoai, g.GiongID, g.TenGiong,
       COUNT(d.DonNhanNuoiID) AS TongSoDon
FROM GIONG_THU_CUNG g
JOIN LOAI_THU_CUNG l ON l.LoaiID = g.LoaiID
JOIN THU_CUNG tc ON tc.GiongID = g.GiongID
JOIN DON_NHAN_NUOI d ON d.ThuCungID = tc.ThuCungID
GROUP BY l.TenLoai, g.GiongID, g.TenGiong
HAVING COUNT(d.DonNhanNuoiID) > (
    SELECT AVG(x.SoDon)
    FROM (
        SELECT COUNT(d2.DonNhanNuoiID) AS SoDon
        FROM GIONG_THU_CUNG g2
        JOIN THU_CUNG tc2 ON tc2.GiongID = g2.GiongID
        JOIN DON_NHAN_NUOI d2 ON d2.ThuCungID = tc2.ThuCungID
        GROUP BY g2.GiongID
    ) AS x
)
ORDER BY TongSoDon DESC, g.TenGiong;

-- Q5. Window function: rank active care staff by number of pets assigned.
SELECT NhanVienID, HoTen, SoThuCungDangChamSoc,
       DENSE_RANK() OVER (ORDER BY SoThuCungDangChamSoc DESC) AS XepHang
FROM (
    SELECT nv.NhanVienID, nv.HoTen,
           COUNT(DISTINCT pc.ThuCungID) AS SoThuCungDangChamSoc
    FROM NHAN_VIEN nv
    LEFT JOIN PHAN_CONG_CHAM_SOC pc
           ON pc.NhanVienID = nv.NhanVienID AND pc.NgayKetThuc IS NULL
    WHERE nv.NgayNghiViec IS NULL
    GROUP BY nv.NhanVienID, nv.HoTen
) AS thong_ke
ORDER BY XepHang, HoTen;
