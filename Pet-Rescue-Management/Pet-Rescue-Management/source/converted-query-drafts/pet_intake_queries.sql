-- MySQL 8.0+ | Truy vấn nghiệp vụ

-- NHÓM 1: HỒ SƠ THÚ CƯNG 


-- CÂU 1: Liệt kê các ca tiếp nhận thú đi lạc trong tháng 11/2026, mới nhất trước.
SELECT ThuCungID, NgayTiepNhan, DiaDiemTiepNhan, TinhTrangBanDau
FROM TIEP_NHAN
WHERE NguonTiepNhan = 'Đi lạc được tìm thấy'
  AND YEAR(NgayTiepNhan) = 2026 AND MONTH(NgayTiepNhan) = 11
ORDER BY NgayTiepNhan DESC, ThuCungID;
-- Ý nghĩa: Giúp lễ tân tra cứu theo thời gian và địa điểm khi người dân báo mất thú.

-- CÂU 2: Tìm mèo đực lông trắng–nâu đi lạc còn ở trung tâm theo mô tả của người báo mất.
SELECT tc.ThuCungID, tc.TenThuCung, g.TenGiong, tc.MauLong,
       tn.NgayTiepNhan, tn.DiaDiemTiepNhan, lt.KhuID
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN LOAI_THU_CUNG l ON g.LoaiID = l.LoaiID
JOIN TIEP_NHAN tn ON tn.ThuCungID = tc.ThuCungID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
WHERE l.TenLoai = 'Mèo' AND tc.GioiTinh = 'Đực'
  AND tc.MauLong = 'Trắng-nâu'
  AND tn.NguonTiepNhan = 'Đi lạc được tìm thấy'
  AND lt.NgayRa IS NULL
ORDER BY tn.NgayTiepNhan DESC, tc.ThuCungID;
-- Ý nghĩa: Giúp nhân viên chọn đúng hồ sơ để đối chiếu với ảnh do người báo mất cung cấp.

-- CÂU 3: Liệt kê thú đang ở trung tâm chưa từng có đơn nhận nuôi, ưu tiên hồ sơ cũ.
SELECT tc.ThuCungID, tc.TenThuCung, g.TenGiong, tc.MucThanThien,
       tn.NgayTiepNhan
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN TIEP_NHAN tn ON tn.ThuCungID = tc.ThuCungID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID AND lt.NgayRa IS NULL
LEFT JOIN DON_NHAN_NUOI d ON d.ThuCungID = tc.ThuCungID
WHERE d.DonNhanNuoiID IS NULL
ORDER BY tn.NgayTiepNhan, tc.ThuCungID;
-- Ý nghĩa: Giúp bộ phận truyền thông chọn hồ sơ cần cập nhật ảnh và đăng lại bài giới thiệu.

-- CÂU 4: Liệt kê thú còn ở trung tâm chưa có ngày sinh, kèm nguồn và nhân viên tiếp nhận.
SELECT tc.ThuCungID, tc.TenThuCung, g.TenGiong, tn.NgayTiepNhan,
       tn.NguonTiepNhan, nv.HoTen AS NhanVienTiepNhan
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN TIEP_NHAN tn ON tn.ThuCungID = tc.ThuCungID
JOIN NHAN_VIEN nv ON nv.NhanVienID = tn.NhanVienID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
WHERE lt.NgayRa IS NULL AND tc.NgaySinh IS NULL
ORDER BY nv.HoTen, tn.NgayTiepNhan, tc.ThuCungID;
-- Ý nghĩa: Giúp nhân viên đối chiếu giấy tờ bàn giao để bổ sung ngày sinh nếu có căn cứ.

-- CÂU 5: Thống kê số thú theo tình trạng ban đầu của từng loài trong tháng 11/2026.
SELECT l.TenLoai, tn.TinhTrangBanDau, COUNT(*) AS SoThu
FROM TIEP_NHAN tn
JOIN THU_CUNG tc ON tc.ThuCungID = tn.ThuCungID
JOIN GIONG_THU_CUNG g ON g.GiongID = tc.GiongID
JOIN LOAI_THU_CUNG l ON l.LoaiID = g.LoaiID
WHERE YEAR(tn.NgayTiepNhan) = 2026 AND MONTH(tn.NgayTiepNhan) = 11
GROUP BY l.LoaiID, l.TenLoai, tn.TinhTrangBanDau
ORDER BY l.TenLoai, SoThu DESC, tn.TinhTrangBanDau;
-- Ý nghĩa: Giúp trung tâm lập báo cáo tháng về tình trạng thú khi mới tiếp nhận.

-- CÂU 6: Liệt kê thú nhạy cảm với tiếng ồn theo khu đang ở trước đợt sửa chữa chuồng.
SELECT k.TenKhu, tc.ThuCungID, tc.TenThuCung, g.TenGiong, tc.MauLong
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN THU_CUNG_TINH_CACH a ON a.ThuCungID = tc.ThuCungID
JOIN TINH_CACH c ON c.TinhCachID = a.TinhCachID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
JOIN KHU_NUOI k ON k.KhuID = lt.KhuID
WHERE lt.NgayRa IS NULL AND c.TenTinhCach = 'Nhạy cảm tiếng ồn'
ORDER BY k.TenKhu, tc.ThuCungID;
-- Ý nghĩa: Giúp nhân viên bố trí chỗ tạm yên tĩnh cho thú ở khu sắp thi công.

-- CÂU 7: Rà soát thú đang ở trung tâm chưa có bản ghi tiêm chủng.
-- Chỉ xét loài có vắc xin trong danh mục, ưu tiên hồ sơ tiếp nhận sớm.
SELECT tc.ThuCungID, tc.TenThuCung, l.TenLoai, g.TenGiong,
       tn.NgayTiepNhan, tc.NgaySinh
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN LOAI_THU_CUNG l ON g.LoaiID = l.LoaiID
JOIN TIEP_NHAN tn ON tn.ThuCungID = tc.ThuCungID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
WHERE lt.NgayRa IS NULL
  AND EXISTS (
      SELECT 1 FROM VACCINE v
      WHERE v.LoaiID = l.LoaiID
  )
  AND NOT EXISTS (
      SELECT 1 FROM TIEM_CHUNG t
      WHERE t.ThuCungID = tc.ThuCungID
  )
ORDER BY tn.NgayTiepNhan, tc.ThuCungID;
-- Ý nghĩa: Giúp bác sĩ đối chiếu sổ tiêm trước khi quyết định có cần tiêm bổ sung.

-- CÂU 8: Tìm thú trùng tên trong cùng khu nuôi, không tính thú chưa đặt tên.
SELECT lt.KhuID, tc.TenThuCung, tc.ThuCungID, g.TenGiong,
       tc.GioiTinh, tc.MauLong
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON g.GiongID = tc.GiongID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
WHERE lt.NgayRa IS NULL AND tc.TenThuCung <> 'Chưa đặt tên'
  AND tc.TenThuCung IN (
      SELECT t2.TenThuCung
      FROM THU_CUNG t2
      JOIN LUU_TRU lt2 ON lt2.ThuCungID = t2.ThuCungID
      WHERE lt2.NgayRa IS NULL AND lt2.KhuID = lt.KhuID
      GROUP BY t2.TenThuCung
      HAVING COUNT(DISTINCT t2.ThuCungID) > 1
  )
ORDER BY lt.KhuID, tc.TenThuCung, tc.ThuCungID;
-- Ý nghĩa: Giúp nhân viên ghi thêm mã thú trên thẻ chuồng để tránh nhầm khi bàn giao ca.

-- CÂU 9: Tìm thú còn ở trung tâm có hồ sơ ghi chưa triệt sản,
-- đã có đơn được duyệt nhưng chưa bàn giao theo đơn đó.
SELECT tc.ThuCungID, tc.TenThuCung, g.TenGiong, tc.GioiTinh,
       tc.NgaySinh, d.DonNhanNuoiID, d.NgayXuLy AS NgayDuyet
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON g.GiongID = tc.GiongID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
JOIN DON_NHAN_NUOI d ON d.ThuCungID = tc.ThuCungID
WHERE lt.NgayRa IS NULL AND tc.TrietSan = 'Chưa triệt sản'
  AND d.TrangThai = 'Đã duyệt'
  AND NOT EXISTS (
      SELECT 1 FROM BAN_GIAO b
      WHERE b.DonNhanNuoiID = d.DonNhanNuoiID
  )
ORDER BY d.NgayXuLy, tc.ThuCungID;
-- Ý nghĩa: Giúp nhân viên xác minh tình trạng triệt sản và thông báo cho người nhận trước ngày đón.

-- CÂU 10: Lọc hồ sơ để xem xét giới thiệu nhận nuôi: thú còn ở trung tâm, đã triệt sản,
-- có ít nhất một lần tiêm và không có đơn đang xét hoặc đã duyệt chờ bàn giao.
SELECT tc.ThuCungID, tc.TenThuCung, l.TenLoai, g.TenGiong,
       tc.GioiTinh, tn.NgayTiepNhan
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN LOAI_THU_CUNG l ON g.LoaiID = l.LoaiID
JOIN TIEP_NHAN tn ON tn.ThuCungID = tc.ThuCungID
JOIN LUU_TRU lt ON lt.ThuCungID = tc.ThuCungID
WHERE lt.NgayRa IS NULL AND tc.TrietSan = 'Đã triệt sản'
  AND EXISTS (
      SELECT 1 FROM TIEM_CHUNG v
      WHERE v.ThuCungID = tc.ThuCungID
  )
  AND NOT EXISTS (
      SELECT 1
      FROM DON_NHAN_NUOI d
      LEFT JOIN BAN_GIAO b ON b.DonNhanNuoiID = d.DonNhanNuoiID
      WHERE d.ThuCungID = tc.ThuCungID
        AND d.TrangThai IN ('Đang xét duyệt', 'Đã duyệt')
        AND b.BanGiaoID IS NULL
  )
ORDER BY tn.NgayTiepNhan, tc.ThuCungID;
-- Ý nghĩa: Giúp nhân viên tránh giới thiệu trùng những thú đã có người chờ nhận.
