-- MySQL 8.0+ | Truy vấn nghiệp vụ

1. Liệt kê thông tin người đăng ký nhận nuôi có kinh nghiệm nuôi thú cưng, đang sinh sống tại nhà riêng có sân vườn hoặc nhà phố không có sân. Sắp xếp theo ngày đăng ký mới nhất :
SELECT
    NguoiNhanNuoiID,
    HoTen,
    SoDienThoai,
    Email,
    DiaChi,
    DieuKienSong,
    KinhNghiemNuoi,
    NgayDangKy
FROM NGUOI_NHAN_NUOI
WHERE DieuKienSong IN (
    'Nhà riêng có sân vườn',
    'Nhà phố không có sân'
)
AND KinhNghiemNuoi <> 'Chưa từng nuôi thú cưng'
ORDER BY NgayDangKy DESC;

Ý nghĩa: Hỗ trợ nhân viên nhanh chóng lọc danh sách người đăng ký có kinh nghiệm và điều kiện sinh sống phù hợp để tư vấn.

2. Thống kê 10 giống thú cưng có số lượng đơn đăng ký nhận nuôi cao nhất. Với mỗi giống, hiển thị loài, tên giống, số lượng thú cưng từng được đăng ký nhận nuôi, tổng số đơn đăng ký và số trường hợp nhận nuôi thành công. Sắp xếp theo tổng số đơn giảm dần :
SELECTl.TenLoai,
    g.GiongID,
    g.TenGiong,
    COUNT(DISTINCT tc.ThuCungID) AS SoThuCungDuocQuanTam,
    COUNT(DISTINCT d.DonNhanNuoiID) AS TongSoDon,
    COUNT(DISTINCT bg.BanGiaoID) AS SoLanNhanNuoiThanhCong
FROM GIONG_THU_CUNG g
JOIN LOAI_THU_CUNG l
    ON g.LoaiID = l.LoaiID
JOIN THU_CUNG tc
    ON g.GiongID = tc.GiongID
JOIN DON_NHAN_NUOI d
    ON tc.ThuCungID = d.ThuCungID
LEFT JOIN BAN_GIAO bg
    ON d.DonNhanNuoiID = bg.DonNhanNuoiID
GROUP BY
    l.TenLoai,
    g.GiongID,
    g.TenGiong
ORDER BY
    TongSoDon DESC,
    SoLanNhanNuoiThanhCong DESC;

Ý nghĩa: Giúp trung tâm xác định những giống thú cưng thu hút nhiều người đăng ký nhất, từ đó đánh giá nhu cầu nhận nuôi và xây dựng kế hoạch tiếp nhận, chăm sóc, quảng bá phù hợp.

3. Thống kê số lượng và tỷ lệ phần trăm đơn nhận nuôi theo từng trạng thái :
SELECT
    TrangThai,
    COUNT(*) AS SoLuongDon,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM DON_NHAN_NUOI),
        2
    ) AS TyLePhanTram
FROM DON_NHAN_NUOI
GROUP BY TrangThai
ORDER BY SoLuongDon DESC;

Ý nghĩa: Giúp trung tâm đánh giá tình hình xử lý hồ sơ, biết có bao nhiêu đơn đã duyệt, bị từ chối, bị hủy hoặc còn chờ xử lý.

4. Tính số đơn đã xử lý và thời gian xử lý trung bình của từng nhân viên duyệt đơn. Chỉ hiển thị nhân viên đã xử lý ít nhất 5 đơn :
SELECT
    nv.NhanVienID,
    nv.HoTen,
    COUNT(d.DonNhanNuoiID) AS SoDonDaXuLy,
    AVG(
        CAST(DATEDIFF(d.NgayXuLy, d.NgayNop) AS DECIMAL(10,2))
    ) AS SoNgayXuLyTrungBinh
FROM NHAN_VIEN nv
JOIN DON_NHAN_NUOI d
    ON nv.NhanVienID = d.NhanVienDuyetID
WHERE d.TrangThai <> 'Đang xét duyệt'
GROUP BY nv.NhanVienID, nv.HoTen
HAVING COUNT(d.DonNhanNuoiID) >= 5
ORDER BY SoNgayXuLyTrungBinh ASC;

Ý nghĩa: Đánh giá khối lượng công việc và tốc độ xử lý hồ sơ của nhân viên, từ đó hỗ trợ phân công nhân sự.

5. Tìm những người đã nộp ít nhất 2 đơn nhận nuôi và có ít nhất một lần được bàn giao thú cưng thành công. Thống kê tổng số đơn và số lần nhận nuôi thành công của họ :
SELECT
    n.NguoiNhanNuoiID,
    n.HoTen,
    n.SoDienThoai,
    COUNT(DISTINCT d.DonNhanNuoiID) AS TongSoDon,
    COUNT(DISTINCT bg.BanGiaoID) AS SoLanNhanNuoiThanhCong
FROM NGUOI_NHAN_NUOI n
JOIN DON_NHAN_NUOI d
    ON n.NguoiNhanNuoiID = d.NguoiNhanNuoiID
LEFT JOIN BAN_GIAO bg
    ON d.DonNhanNuoiID = bg.DonNhanNuoiID
GROUP BY
    n.NguoiNhanNuoiID,
    n.HoTen,
    n.SoDienThoai
HAVING COUNT(DISTINCT d.DonNhanNuoiID) >= 2
   AND COUNT(DISTINCT bg.BanGiaoID) >= 1
ORDER BY SoLanNhanNuoiThanhCong DESC;

Ý nghĩa: Nhận diện những người đã có lịch sử nhận nuôi thành công, có thể ưu tiên tham khảo khi trung tâm cần tìm người nhận nuôi cho thú cưng phù hợp.

6. Liệt kê các đơn nhận nuôi đã được duyệt nhưng chưa có biên bản bàn giao. Hiển thị thông tin người nhận nuôi, thú cưng, ngày duyệt, nhân viên phụ trách và số ngày kể từ khi đơn được duyệt :
SELECT
    d.DonNhanNuoiID,
    n.HoTen AS NguoiNhanNuoi,
    n.SoDienThoai,
    tc.TenThuCung,
    d.NgayXuLy AS NgayDuyet,
    nv.HoTen AS NhanVienDuyet,
    DATEDIFF(NOW(), d.NgayXuLy)
        AS SoNgayChoBanGiao
FROM DON_NHAN_NUOI d
JOIN NGUOI_NHAN_NUOI n
    ON d.NguoiNhanNuoiID = n.NguoiNhanNuoiID
JOIN THU_CUNG tc
    ON d.ThuCungID = tc.ThuCungID
JOIN NHAN_VIEN nv
    ON d.NhanVienDuyetID = nv.NhanVienID
WHERE d.TrangThai = 'Đã duyệt'
AND NOT EXISTS (
    SELECT 1
    FROM BAN_GIAO bg
    WHERE bg.DonNhanNuoiID = d.DonNhanNuoiID
)
ORDER BY SoNgayChoBanGiao DESC;

Ý nghĩa: Giúp trung tâm phát hiện các hồ sơ đã được chấp thuận nhưng chưa hoàn tất thủ tục bàn giao, từ đó chủ động liên hệ người nhận nuôi, sắp xếp lịch bàn giao và tránh để hồ sơ bị tồn đọng.

7. Liệt kê các trường hợp thú cưng bị trả lại trung tâm, gồm người nhận nuôi, thú cưng, ngày bàn giao, ngày trả lại, số ngày được nuôi và lý do trả lại :
SELECT
    tl.TraLaiID,
    n.HoTen AS NguoiNhanNuoi,
    tc.TenThuCung,
    bg.NgayBanGiao,
    tl.NgayTra,
    DATEDIFF(tl.NgayTra, bg.NgayBanGiao)
        AS SoNgayDuocNuoi,
    tl.LyDoTra,
    tl.TinhTrangKhiTra
FROM TRA_LAI_NHAN_NUOI tl
JOIN BAN_GIAO bg
    ON tl.BanGiaoID = bg.BanGiaoID
JOIN DON_NHAN_NUOI d
    ON bg.DonNhanNuoiID = d.DonNhanNuoiID
JOIN NGUOI_NHAN_NUOI n
    ON d.NguoiNhanNuoiID = n.NguoiNhanNuoiID
JOIN THU_CUNG tc
    ON d.ThuCungID = tc.ThuCungID
ORDER BY tl.NgayTra DESC;

Ý nghĩa: Theo dõi các trường hợp nhận nuôi không thành công, phân tích nguyên nhân để cải thiện quy trình tư vấn và xét duyệt.

8. Tìm những trường hợp có khoảng cách giữa hai lần hậu kiểm liên tiếp lớn hơn 45 ngày. Hiển thị thông tin thú cưng, người nhận nuôi, ngày hậu kiểm trước, ngày hậu kiểm tiếp theo và số ngày gián đoạn :
SELECT
    bg.BanGiaoID,
    n.HoTen AS NguoiNhanNuoi,
    tc.TenThuCung,
    hk.NgayTheoDoiTruoc,
    hk.NgayTheoDoi AS NgayTheoDoiTiepTheo,
    DATEDIFF(
        hk.NgayTheoDoi,
        hk.NgayTheoDoiTruoc
    ) AS SoNgayGianDoan
FROM (
    SELECT
        td.BanGiaoID,
        td.TheoDoiID,
        td.NgayTheoDoi,
        (
            SELECT MAX(td2.NgayTheoDoi)
            FROM THEO_DOI_SAU_NHAN_NUOI td2
            WHERE td2.BanGiaoID = td.BanGiaoID
              AND (td2.NgayTheoDoi < td.NgayTheoDoi
                    OR(td2.NgayTheoDoi=td.NgayTheoDoi
                      AND td2.TheoDoiID < td.TheoDoiID
                    )
              )
        ) AS NgayTheoDoiTruoc
    FROM THEO_DOI_SAU_NHAN_NUOI td
) hk
JOIN BAN_GIAO bg
    ON hk.BanGiaoID = bg.BanGiaoID
JOIN DON_NHAN_NUOI d
    ON bg.DonNhanNuoiID = d.DonNhanNuoiID
JOIN NGUOI_NHAN_NUOI n
    ON d.NguoiNhanNuoiID = n.NguoiNhanNuoiID
JOIN THU_CUNG tc
    ON d.ThuCungID = tc.ThuCungID
WHERE hk.NgayTheoDoiTruoc IS NOT NULL
  AND DATEDIFF(
        hk.NgayTheoDoi,
        hk.NgayTheoDoiTruoc
      ) > 45
ORDER BY SoNgayGianDoan DESC;

Ý nghĩa: Phát hiện những trường hợp hậu kiểm bị gián đoạn trong thời gian dài, giúp trung tâm đánh giá lại lịch liên hệ và tránh bỏ quên người nhận nuôi.

9. Tìm những trường hợp có kết quả đánh giá ở lần hậu kiểm gần nhất thấp hơn lần hậu kiểm đầu tiên. Hiển thị đánh giá ban đầu, đánh giá gần nhất và thông tin người nhận nuôi :
SELECT
    bg.BanGiaoID,
    n.HoTen AS NguoiNhanNuoi,
    tc.TenThuCung,
    ld.NgayTheoDoi AS NgayHauKiemDau,
    ld.DanhGia AS DanhGiaBanDau,
    lc.NgayTheoDoi AS NgayHauKiemCuoi,
    lc.DanhGia AS DanhGiaGanNhat,
    lc.GhiChu
FROM (
    SELECT td.*
    FROM THEO_DOI_SAU_NHAN_NUOI td
    WHERE NOT EXISTS (
        SELECT 1
        FROM THEO_DOI_SAU_NHAN_NUOI td2
        WHERE td2.BanGiaoID = td.BanGiaoID
          AND (
                td2.NgayTheoDoi < td.NgayTheoDoi
                OR (
                    td2.NgayTheoDoi = td.NgayTheoDoi
                    AND td2.TheoDoiID < td.TheoDoiID
                )
          )
    )
) ld
JOIN (
    SELECT td.*
    FROM THEO_DOI_SAU_NHAN_NUOI td
    WHERE NOT EXISTS (
        SELECT 1
        FROM THEO_DOI_SAU_NHAN_NUOI td2
        WHERE td2.BanGiaoID = td.BanGiaoID
          AND (
                td2.NgayTheoDoi > td.NgayTheoDoi
                OR (
                    td2.NgayTheoDoi = td.NgayTheoDoi
                    AND td2.TheoDoiID > td.TheoDoiID
                )
          )
    )
) lc
    ON ld.BanGiaoID = lc.BanGiaoID
JOIN BAN_GIAO bg
    ON ld.BanGiaoID = bg.BanGiaoID
JOIN DON_NHAN_NUOI d
    ON bg.DonNhanNuoiID = d.DonNhanNuoiID
JOIN NGUOI_NHAN_NUOI n
    ON d.NguoiNhanNuoiID = n.NguoiNhanNuoiID
JOIN THU_CUNG tc
    ON d.ThuCungID = tc.ThuCungID
WHERE
    CASE ld.DanhGia
        WHEN 'Tốt' THEN 1
        WHEN 'Khá tốt' THEN 2
        WHEN 'Cần hỗ trợ thêm' THEN 3
    END
    <
    CASE lc.DanhGia
        WHEN 'Tốt' THEN 1
        WHEN 'Khá tốt' THEN 2
        WHEN 'Cần hỗ trợ thêm' THEN 3
    END
ORDER BY lc.NgayTheoDoi DESC;

Ý nghĩa: Phát hiện những trường hợp có dấu hiệu chăm sóc thú cưng chưa tốt hoặc cần được hỗ trợ thêm. Trung tâm có thể chủ động liên hệ người nhận nuôi và đưa ra biện pháp hỗ trợ.

10. Thống kê số lượt hậu kiểm, số lượt được đánh giá tốt, khá tốt và cần hỗ trợ thêm theo từng hình thức liên hệ. Tính tỷ lệ các lượt hậu kiểm cần hỗ trợ trên tổng số lượt của mỗi hình thức :
SELECT
    HinhThucLienHe,
    COUNT(*) AS TongLuotHauKiem,

    SUM(CASE
        WHEN DanhGia = 'Tốt' THEN 1
        ELSE 0
    END) AS SoLuotTot,

    SUM(CASE
        WHEN DanhGia = 'Khá tốt' THEN 1
        ELSE 0
    END) AS SoLuotKhaTot,

    SUM(CASE
        WHEN DanhGia = 'Cần hỗ trợ thêm' THEN 1
        ELSE 0
    END) AS SoLuotCanHoTro,

    CAST(
        SUM(CASE
            WHEN DanhGia = 'Cần hỗ trợ thêm' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS TyLeCanHoTro

FROM THEO_DOI_SAU_NHAN_NUOI
WHERE HinhThucLienHe IS NOT NULL
GROUP BY HinhThucLienHe
ORDER BY TyLeCanHoTro DESC
LIMIT 10;

Ý nghĩa: Giúp trung tâm đánh giá hình thức liên hệ nào thường phát hiện được nhiều trường hợp cần hỗ trợ, từ đó điều chỉnh cách thức hậu kiểm cho phù hợp.