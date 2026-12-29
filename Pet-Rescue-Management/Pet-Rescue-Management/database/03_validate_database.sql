/* Run after schema and all four seed scripts have been imported. */
USE TrungTamCuuTroThuCung_V3;

-- 1. Confirm object counts (expected: 23 tables and 2 views).
SELECT 'BASE TABLE' AS LoaiDoiTuong, COUNT(*) AS SoLuong
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE'
UNION ALL
SELECT 'VIEW', COUNT(*)
FROM information_schema.views
WHERE table_schema = DATABASE();

-- 2. Key sample row counts. Compare with README reference counts.
SELECT 'THU_CUNG' AS Bang, COUNT(*) AS SoDong FROM THU_CUNG
UNION ALL SELECT 'LAN_KHAM', COUNT(*) FROM LAN_KHAM
UNION ALL SELECT 'CHI_PHI', COUNT(*) FROM CHI_PHI
UNION ALL SELECT 'DON_NHAN_NUOI', COUNT(*) FROM DON_NHAN_NUOI
UNION ALL SELECT 'DONG_GOP', COUNT(*) FROM DONG_GOP
UNION ALL SELECT 'BAN_GIAO', COUNT(*) FROM BAN_GIAO;

-- 3. Orphan checks. With enforced foreign keys, every result should be zero.
SELECT 'LAN_KHAM_ThuCung_khong_ton_tai' AS KiemTra, COUNT(*) AS SoLoi
FROM LAN_KHAM lk LEFT JOIN THU_CUNG tc ON tc.ThuCungID = lk.ThuCungID
WHERE tc.ThuCungID IS NULL
UNION ALL
SELECT 'TIEM_CHUNG_ThuCung_khong_ton_tai', COUNT(*)
FROM TIEM_CHUNG ti LEFT JOIN THU_CUNG tc ON tc.ThuCungID = ti.ThuCungID
WHERE tc.ThuCungID IS NULL
UNION ALL
SELECT 'LUU_TRU_ThuCung_khong_ton_tai', COUNT(*)
FROM LUU_TRU lt LEFT JOIN THU_CUNG tc ON tc.ThuCungID = lt.ThuCungID
WHERE tc.ThuCungID IS NULL
UNION ALL
SELECT 'DON_NHAN_NUOI_ThuCung_khong_ton_tai', COUNT(*)
FROM DON_NHAN_NUOI dn LEFT JOIN THU_CUNG tc ON tc.ThuCungID = dn.ThuCungID
WHERE tc.ThuCungID IS NULL;

-- 4. Date checks. Nonzero counts need domain review; historical dates are expected.
SELECT 'TIEP_NHAN_Ngay_tuong_lai' AS KiemTra, COUNT(*) AS SoLoi
FROM TIEP_NHAN WHERE NgayTiepNhan > CURDATE()
UNION ALL
SELECT 'LAN_KHAM_Ngay_tuong_lai', COUNT(*) FROM LAN_KHAM WHERE NgayKham > CURDATE()
UNION ALL
SELECT 'TIEM_CHUNG_Ngay_tuong_lai', COUNT(*) FROM TIEM_CHUNG WHERE NgayTiem > CURDATE();

-- 5. Active occupancy should not exceed each area's capacity.
SELECT k.KhuID, k.TenKhu, k.SucChua,
       COUNT(DISTINCT lt.ThuCungID) AS SoThuDangLuuTru
FROM KHU_NUOI k
LEFT JOIN LUU_TRU lt ON lt.KhuID = k.KhuID AND lt.NgayRa IS NULL
GROUP BY k.KhuID, k.TenKhu, k.SucChua
HAVING COUNT(DISTINCT lt.ThuCungID) > k.SucChua;
