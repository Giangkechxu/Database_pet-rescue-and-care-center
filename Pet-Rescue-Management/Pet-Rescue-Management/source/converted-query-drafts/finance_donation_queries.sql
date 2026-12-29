-- MySQL 8.0+ | Truy vấn nghiệp vụ

1. Thống kê tổng số phiếu chi và tổng số tiền đã chi theo từng nhóm chi phí và loại chi phí. Sắp xếp theo tổng tiền chi giảm dần :
SELECT
    lcp.NhomChiPhi,
    lcp.TenLoaiChiPhi,
    COUNT(cp.ChiPhiID) AS SoPhieuChi,
    SUM(cp.SoTien) AS TongTienChi
FROM LOAI_CHI_PHI lcp
LEFT JOIN CHI_PHI cp
    ON lcp.LoaiChiPhiID = cp.LoaiChiPhiID
GROUP BY
    lcp.NhomChiPhi,
    lcp.TenLoaiChiPhi
ORDER BY TongTienChi DESC;

Ý nghĩa: Giúp trung tâm nắm bắt cơ cấu chi tiêu, xác định nhóm và hạng mục nào đang chiếm ngân sách lớn nhất để có kế hoạch cân đối và tối ưu hóa chi phí.

2. Thống kê 5 nhà tài trợ có tổng số tiền đóng góp lớn nhất. Hiển thị mã nhà tài trợ, tên, loại nhà tài trợ, số lần đóng góp và tổng số tiền đã đóng góp :
SELECTntt.NhaTaiTroID,
    ntt.TenNhaTaiTro,
    ntt.LoaiNhaTaiTro,
    COUNT(dg.DongGopID) AS SoLanDongGop,
    SUM(dg.SoTien) AS TongTienDongGop
FROM NHA_TAI_TRO ntt
JOIN DONG_GOP dg
    ON ntt.NhaTaiTroID = dg.NhaTaiTroID
GROUP BY
    ntt.NhaTaiTroID,
    ntt.TenNhaTaiTro,
    ntt.LoaiNhaTaiTro
ORDER BY TongTienDongGop DESC;

Ý nghĩa: Hỗ trợ trung tâm nhận diện các nhà tài trợ trọng điểm để kịp thời tri ân, duy trì mối quan hệ gắn kết và huy động nguồn lực lâu dài.

3. Thống kê số lượt và tổng số tiền đóng góp theo từng mục đích và hình thức đóng góp. Sắp xếp theo mục đích và tổng số tiền giảm dần :
SELECT
    MucDich,
    HinhThuc,
    COUNT(*) AS SoLuotDongGop,
    SUM(SoTien) AS TongSoTien
FROM DONG_GOP
GROUP BY
    MucDich,
    HinhThuc
ORDER BY
    MucDich ASC,
    TongSoTien DESC;

Ý nghĩa: Giúp trung tâm đánh giá nguồn tiền ủng hộ đang tập trung vào mục đích nào và nhà tài trợ ưa chuộng hình thức đóng góp nào nhất, từ đó tối ưu hóa các kênh tiếp nhận tài trợ.

4. So sánh chi phí chung của trung tâm và chi phí phát sinh trực tiếp cho thú cưng theo từng năm. Hiển thị năm, phân loại chi, số khoản chi và tổng tiền :
SELECT
    YEAR(NgayPhatSinh) AS Nam,
    'Chi phí chung trung tâm' AS PhanLoaiChi,
    COUNT(*) AS SoKhoanChi,
    SUM(SoTien) AS TongTien
FROM CHI_PHI
WHERE ThuCungID IS NULL
GROUP BY YEAR(NgayPhatSinh)

UNION ALL

SELECT
    YEAR(NgayPhatSinh) AS Nam,
    'Chi phí trực tiếp cho thú cưng' AS PhanLoaiChi,
    COUNT(*) AS SoKhoanChi,
    SUM(SoTien) AS TongTien
FROM CHI_PHI
WHERE ThuCungID IS NOT NULL
GROUP BY YEAR(NgayPhatSinh)
ORDER BY
    Nam DESC,
    PhanLoaiChi ASC;

Ý nghĩa: Phân tách rõ chi phí vận hành chung với chi phí chăm sóc trực tiếp từng cá thể thú cưng qua các năm, hỗ trợ ban quản lý kiểm soát hiệu quả sử dụng ngân sách.

5. Thống kê số lượt, tổng số tiền và tỷ lệ phần trăm giữa các khoản đóng góp ẩn danh và các khoản đóng góp có danh tính nhà tài trợ :
SELECT
    'Ẩn danh' AS NhomNguoiDongGop,
    COUNT(*) AS SoLuotDongGop,
    SUM(SoTien) AS TongTien,
    ROUND(
        SUM(SoTien) * 100.0 / (SELECT SUM(SoTien) FROM DONG_GOP),
        2
    ) AS TyLePhanTram
FROM DONG_GOP
WHERE NhaTaiTroID IS NULL

UNION ALL

SELECT
    'Có danh tính' AS NhomNguoiDongGop,
    COUNT(*) AS SoLuotDongGop,
    SUM(SoTien) AS TongTien,
    ROUND(
        SUM(SoTien) * 100.0 / (SELECT SUM(SoTien) FROM DONG_GOP),
        2
    ) AS TyLePhanTram
FROM DONG_GOP
WHERE NhaTaiTroID IS NOT NULL;

Ý nghĩa: Đánh giá mức độ đóng góp từ cộng đồng ẩn danh so với các nhà tài trợ có thông tin rõ ràng, giúp trung tâm xây dựng chiến lược truyền thông và gây quỹ phù hợp.

6. Tìm các thú cưng có tổng chi phí chăm sóc và điều trị cao hơn mức chi phí trung bình của một thú cưng tại trung tâm. Sắp xếp theo tổng chi phí giảm dần :
SELECT
    tc.ThuCungID,
    tc.TenThuCung,
    SUM(cp.SoTien) AS TongChiPhi
FROM THU_CUNG tc
JOIN CHI_PHI cp
    ON tc.ThuCungID = cp.ThuCungID
GROUP BY
    tc.ThuCungID,
    tc.TenThuCung
HAVING SUM(cp.SoTien) > (
    SELECT AVG(TongChi)
    FROM (
        SELECT SUM(SoTien) AS TongChi
        FROM CHI_PHI
        WHERE ThuCungID IS NOT NULL
        GROUP BY ThuCungID
    ) AS BangChiPhi
)
ORDER BY TongChiPhi DESC;

Ý nghĩa: Phát hiện những trường hợp thú cưng tốn nhiều chi phí điều trị hoặc chăm sóc đặc biệt để trung tâm xem xét kêu gọi tài trợ riêng hoặc rà soát lại quy trình chi tiêu.

7. Lập báo cáo thu - chi theo từng tháng và tính số dư lũy kế qua các tháng dựa trên dữ liệu tổng hợp thu chi :
SELECT
    Nam,
    Thang,
    TongDongGop,
    TongPhiNhanNuoi,
    TongChi,
    ChenhLech,
    SUM(ChenhLech) OVER (
        ORDER BY Nam, Thang
        ROWS UNBOUNDED PRECEDING
    ) AS SoDuLuyKe
FROM vw_THU_CHI_THANG
ORDER BY
    Nam ASC,
    Thang ASC;

Ý nghĩa: Theo dõi dòng tiền ra vào hàng tháng và biến động quỹ dự phòng theo thời gian, giúp ban quản lý sớm phát hiện nguy cơ thâm hụt ngân sách.

8. Liệt kê các thú cưng nhận được tài trợ với mục đích chữa bệnh nhưng tổng chi phí phát sinh thực tế vẫn vượt quá số tiền được tài trợ. Hiển thị số tiền tài trợ, tổng chi phí và phần thiếu hụt :
SELECT
    tc.ThuCungID,
    tc.TenThuCung,
    tt.TongTaiTro,
    IFNULL(c.TongChi, 0) AS TongChi,
    IFNULL(c.TongChi, 0) - tt.TongTaiTro AS PhanThieuHut
FROM (
    SELECT
        ThuCungID,
        SUM(SoTien) AS TongTaiTro
    FROM DONG_GOP
    WHERE MucDich = 'Chữa bệnh cho thú cưng'
    GROUP BY ThuCungID
) AS tt
JOIN THU_CUNG tc
    ON tt.ThuCungID = tc.ThuCungID
LEFT JOIN (
    SELECT
        ThuCungID,
        SUM(SoTien) AS TongChi
    FROM CHI_PHI
    WHERE ThuCungID IS NOT NULL
    GROUP BY ThuCungID
) AS c
    ON tt.ThuCungID = c.ThuCungID
WHERE IFNULL(c.TongChi, 0) > tt.TongTaiTro
ORDER BY PhanThieuHut DESC;

Ý nghĩa: Xác định các ca chữa bệnh vẫn còn thiếu kinh phí so với số tiền quyên góp riêng, giúp trung tâm chủ động bù đắp từ quỹ chung hoặc tiếp tục kêu gọi hỗ trợ thêm.

9. Thống kê số phiếu chi đã lập, tổng tiền chi và số khoản đóng góp đã ghi nhận, tổng tiền thu của từng nhân viên có tham gia nghiệp vụ tài chính :
SELECT
    nv.NhanVienID,
    nv.HoTen,
    nv.ChucVu,
    IFNULL(c.SoPhieuChi, 0) AS SoPhieuChi,
    IFNULL(c.TongTienChi, 0) AS TongTienChi,
    IFNULL(t.SoPhieuThu, 0) AS SoPhieuThu,
    IFNULL(t.TongTienThu, 0) AS TongTienThu
FROM NHAN_VIEN nv
LEFT JOIN (
    SELECT
        NhanVienLapID AS NhanVienID,
        COUNT(*) AS SoPhieuChi,
        SUM(SoTien) AS TongTienChi
    FROM CHI_PHI
    GROUP BY NhanVienLapID
) AS c
    ON nv.NhanVienID = c.NhanVienID
LEFT JOIN (
    SELECT
        NhanVienGhiNhanID AS NhanVienID,
        COUNT(*) AS SoPhieuThu,
        SUM(SoTien) AS TongTienThu
    FROM DONG_GOP
    GROUP BY NhanVienGhiNhanID
) AS t
    ON nv.NhanVienID = t.NhanVienID
WHERE c.NhanVienID IS NOT NULL
   OR t.NhanVienID IS NOT NULL
ORDER BY
    TongTienThu DESC,
    TongTienChi DESC;

Ý nghĩa: Đánh giá khối lượng công việc thu - chi mà từng nhân viên phụ trách, hỗ trợ công tác đối soát, kiểm toán nội bộ và phân bổ nhân sự kế toán hợp lý.

10. Liệt kê các nhà tài trợ đã đăng ký nhưng chưa thực hiện khoản đóng góp nào trong năm 2026. Hiển thị thông tin liên hệ và ngày tham gia :
SELECT
    ntt.NhaTaiTroID,
    ntt.TenNhaTaiTro,
    ntt.LoaiNhaTaiTro,
    ntt.SoDienThoai,
    ntt.Email,
    ntt.NgayThamGia
FROM NHA_TAI_TRO ntt
WHERE NOT EXISTS (
    SELECT 1
    FROM DONG_GOP dg
    WHERE dg.NhaTaiTroID = ntt.NhaTaiTroID
      AND YEAR(dg.NgayDongGop) = 2026
)
ORDER BY ntt.NgayThamGia ASC
LIMIT 5;

Ý nghĩa: Giúp trung tâm nhận diện nhóm nhà tài trợ chưa quay lại đóng góp trong năm hiện tại để chủ động gửi báo cáo hoạt động, cập nhật tình hình trung tâm và khuyến khích họ tiếp tục đồng hành.