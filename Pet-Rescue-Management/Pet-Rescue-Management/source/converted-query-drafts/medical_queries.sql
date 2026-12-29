-- MySQL 8.0+ | Truy vấn nghiệp vụ

Câu 1. Tra cứu lịch sử khám bệnh của thú cưng
Liệt kê các lần khám bệnh trong 3 năm gần nhất của thú cưng, bao gồm tên thú cưng, tên bác sĩ, ngày khám, loại khám, chẩn đoán và phương pháp điều trị.
Điều kiện:
- Chỉ lấy các lần khám có chẩn đoán.
- Chỉ lấy nhân viên có chức vụ Bác sĩ thú y.
- Sắp xếp ngày khám mới nhất lên trước.

SELECT
    tc.ThuCungID,
    tc.TenThuCung,
    nv.HoTen AS TenBacSi,
    lk.NgayKham,
    lk.LoaiKham,
    lk.ChanDoan,
    lk.PhuongPhapDieuTri
FROM LAN_KHAM lk
JOIN THU_CUNG tc
    ON lk.ThuCungID = tc.ThuCungID
JOIN NHAN_VIEN nv
    ON lk.BacSiID = nv.NhanVienID
WHERE lk.NgayKham >= DATE_ADD(NOW(), INTERVAL -3 YEAR)
  AND lk.NgayKham <= NOW()
  AND lk.ChanDoan IS NOT NULL
  AND nv.ChucVu = 'Bác sĩ thú y'
ORDER BY lk.NgayKham DESC;

Ý nghĩa: Giúp trung tâm theo dõi tiền sử bệnh và quá trình điều trị của từng thú cưng.

Câu 2. Tra cứu danh mục vaccine
Đề bài: Liệt kê các vaccine có giá tham khảo từ 100.000 đồng trở lên, gồm tên vaccine, loài áp dụng, bệnh phòng ngừa và tuổi tối thiểu được tiêm. Chỉ lấy vaccine có thông tin bệnh phòng ngừa và tuổi tiêm tối thiểu lớn hơn 0.

SELECT vc.VaccineID, vc.TenVaccine,
       lt.TenLoai, vc.PhongBenh,
       vc.TuoiToiThieuTuan, vc.GiaThamKhao
FROM VACCINE vc
JOIN LOAI_THU_CUNG lt ON vc.LoaiID = lt.LoaiID
WHERE vc.GiaThamKhao >= 100000
  AND vc.PhongBenh IS NOT NULL
  AND vc.TuoiToiThieuTuan > 0
ORDER BY vc.GiaThamKhao DESC;

Ý nghĩa: Hỗ trợ nhân viên tra cứu và tư vấn vaccine phù hợp cho từng loài thú cưng

Câu 3. Thống kê lượt khám của bác sĩ
Đề bài: Thống kê số lượt khám và số thú cưng khác nhau mà mỗi bác sĩ đã khám trong 12 tháng gần nhất. Chỉ lấy bác sĩ còn làm việc và có ít nhất 20 lượt khám.


SELECT nv.NhanVienID, nv.HoTen,
       COUNT(lk.LanKhamID) AS SoLuotKham,
       COUNT(DISTINCT lk.ThuCungID) AS SoThuCung
FROM NHAN_VIEN nv
JOIN LAN_KHAM lk ON nv.NhanVienID = lk.BacSiID
WHERE nv.ChucVu = 'Bác sĩ thú y'
  AND nv.NgayNghiViec IS NULL
  AND lk.NgayKham >= DATE_ADD(NOW(), INTERVAL -12 MONTH)
  AND lk.NgayKham <= NOW()
GROUP BY nv.NhanVienID, nv.HoTen
HAVING COUNT(lk.LanKhamID) >= 20
ORDER BY SoLuotKham DESC;

Ý nghĩa: Giúp ban quản lý đánh giá khối lượng công việc và phân bổ nhân sự hợp lý.

Câu 4. Tìm vaccine sắp đến hạn nhắc lại
Đề bài: Liệt kê những thú cưng có lịch tiêm vaccine nhắc lại trong vòng 30 ngày tới. Hiển thị tên thú cưng, loài, vaccine, ngày tiêm, ngày nhắc lại và bác sĩ thực hiện. Chỉ lấy lịch tiêm có ngày nhắc lại hợp lệ và vaccine phù hợp với loài thú cưng.


SELECT tc.TenThuCung, lt.TenLoai,
       vc.TenVaccine, ti.NgayTiem,
       ti.NgayNhacLai, nv.HoTen AS TenBacSi
FROM TIEM_CHUNG ti
JOIN THU_CUNG tc ON ti.ThuCungID = tc.ThuCungID
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN LOAI_THU_CUNG lt ON g.LoaiID = lt.LoaiID
JOIN VACCINE vc ON ti.VaccineID = vc.VaccineID
JOIN NHAN_VIEN nv ON ti.BacSiID = nv.NhanVienID
WHERE ti.NgayNhacLai >= CURDATE()
  AND ti.NgayNhacLai <= DATE_ADD(CURDATE(), INTERVAL 30 DAY)
  AND vc.LoaiID = g.LoaiID
  AND nv.NgayNghiViec IS NULL
ORDER BY ti.NgayNhacLai;

Ý nghĩa: Giúp trung tâm chủ động thông báo lịch tiêm nhắc lại cho khách hàng.

Câu 5. Tìm thú cưng chưa từng khám bệnh
Đề bài: Tìm những thú cưng đã được tiếp nhận ít nhất 30 ngày nhưng chưa từng có lịch sử khám bệnh. Hiển thị tên thú cưng, ngày tiếp nhận, tình trạng ban đầu và nhân viên tiếp nhận.


SELECT tc.ThuCungID, tc.TenThuCung,
       tn.NgayTiepNhan, tn.TinhTrangBanDau,
       nv.HoTen AS NhanVienTiepNhan
FROM THU_CUNG tc
JOIN TIEP_NHAN tn ON tc.ThuCungID = tn.ThuCungID
JOIN NHAN_VIEN nv ON tn.NhanVienID = nv.NhanVienID
WHERE tn.NgayTiepNhan <= DATE_ADD(NOW(), INTERVAL -30 DAY)
  AND NOT EXISTS (
      SELECT 1
      FROM LAN_KHAM lk
      WHERE lk.ThuCungID = tc.ThuCungID
  );

Ý nghĩa: Giúp trung tâm phát hiện thú cưng chưa được kiểm tra sức khỏe sau khi tiếp nhận.

Câu 6. Thống kê lượt tiêm và chi phí vaccine
Đề bài: Thống kê số lượt tiêm, số thú cưng được tiêm và tổng chi phí của từng loại vaccine trong 2 năm gần nhất. Chỉ hiển thị vaccine có ít nhất 10 lượt tiêm và tổng chi phí trên 1.000.000 đồng.

SELECT vc.VaccineID, vc.TenVaccine,
       COUNT(DISTINCT ti.TiemChungID) AS SoLuotTiem,
       COUNT(DISTINCT ti.ThuCungID) AS SoThuCung,
       SUM(cp.SoTien) AS TongChiPhi
FROM VACCINE vc
JOIN TIEM_CHUNG ti ON vc.VaccineID = ti.VaccineID
JOIN CHI_PHI cp ON ti.TiemChungID = cp.TiemChungID
WHERE ti.NgayTiem >= DATE_ADD(NOW(), INTERVAL -2 YEAR)
  AND ti.NgayTiem <= NOW()
GROUP BY vc.VaccineID, vc.TenVaccine
HAVING COUNT(DISTINCT ti.TiemChungID) >= 10
   AND SUM(cp.SoTien) > 1000000
ORDER BY TongChiPhi DESC;

Ý nghĩa: Giúp trung tâm đánh giá mức độ sử dụng vaccine và quản lý chi phí tiêm chủng.

Câu 7. Thống kê khám bệnh theo tháng
Đề bài: Thống kê số lượt khám theo từng tháng và từng loại khám trong 2 năm gần nhất. Chỉ tính những lượt khám có chẩn đoán do bác sĩ còn làm việc thực hiện và nhóm có ít nhất 5 lượt khám. Tính thêm tỷ lệ phần trăm của từng loại khám trên tổng lượt khám trong tháng.

SELECT k.NamKham, k.ThangKham,
       k.LoaiKham, k.SoLuotKham,
       k.TongLuotKham,
       CAST(k.SoLuotKham * 100.0 /
       NULLIF(k.TongLuotKham, 0) AS DECIMAL(5,2))
       AS TyLePhanTram
FROM (
    SELECT YEAR(lk.NgayKham) AS NamKham,
           MONTH(lk.NgayKham) AS ThangKham,
           lk.LoaiKham,
           COUNT(*) AS SoLuotKham,
           SUM(COUNT(*)) OVER (
               PARTITION BY YEAR(lk.NgayKham),
                            MONTH(lk.NgayKham)
           ) AS TongLuotKham
    FROM LAN_KHAM lk
    JOIN NHAN_VIEN nv ON lk.BacSiID = nv.NhanVienID
    WHERE lk.NgayKham >= DATE_ADD(NOW(), INTERVAL -2 YEAR)
      AND lk.NgayKham <= NOW()
      AND lk.ChanDoan IS NOT NULL
      AND nv.NgayNghiViec IS NULL
    GROUP BY YEAR(lk.NgayKham),
             MONTH(lk.NgayKham), lk.LoaiKham
    HAVING COUNT(*) >= 5
) k
ORDER BY k.NamKham DESC, k.ThangKham DESC;

Ý nghĩa: Giúp trung tâm phân tích nhu cầu khám bệnh và lên kế hoạch bố trí nhân sự.

Câu 8. Tìm thú cưng có chẩn đoán lặp lại liên tiếp
Đề bài: Tìm những thú cưng có cùng một chẩn đoán trong ít nhất 3 lần khám liên tiếp trong 2 năm gần nhất. Các lần khám được sắp xếp theo ngày khám và mã lần khám, kể cả lần khám không có chẩn đoán vẫn được tính khi xác định tính liên tiếp.

SELECT tc.ThuCungID, tc.TenThuCung,
       x.ChanDoan, COUNT(*) AS SoLanKham,
       MIN(x.NgayKham) AS NgayDauTien,
       MAX(x.NgayKham) AS NgayCuoiCung
FROM (
    SELECT a.ThuCungID, a.ChanDoan,
           a.NgayKham, a.Nhom
    FROM (
        SELECT lk.ThuCungID, lk.ChanDoan,
               lk.NgayKham,
               ROW_NUMBER() OVER (
                   PARTITION BY lk.ThuCungID
                   ORDER BY lk.NgayKham, lk.LanKhamID
               )
               -
               ROW_NUMBER() OVER (
                   PARTITION BY lk.ThuCungID, lk.ChanDoan
                   ORDER BY lk.NgayKham, lk.LanKhamID
               ) AS Nhom
        FROM LAN_KHAM lk
        JOIN NHAN_VIEN nv ON lk.BacSiID = nv.NhanVienID
        WHERE lk.NgayKham >= DATE_ADD(NOW(), INTERVAL -2 YEAR)
          AND lk.NgayKham <= NOW()
          AND nv.NgayNghiViec IS NULL
    ) a
    WHERE a.ChanDoan IS NOT NULL
) x
JOIN THU_CUNG tc ON x.ThuCungID = tc.ThuCungID
GROUP BY tc.ThuCungID, tc.TenThuCung,
         x.ChanDoan, x.Nhom
HAVING COUNT(*) >= 3
ORDER BY SoLanKham DESC;

Ý nghĩa: Giúp bác sĩ phát hiện tình trạng bệnh kéo dài hoặc tái diễn để đánh giá lại phương pháp điều trị.

Câu 9. Tìm thú cưng đã tiêm đủ vaccine theo loài
Đề bài: Tìm những thú cưng đã có ít nhất một lần khám và đã được tiêm ít nhất một lần tất cả các loại vaccine áp dụng cho loài của chúng. Hiển thị tên thú cưng, tên loài và tổng số vaccine áp dụng.

SELECT tc.ThuCungID, tc.TenThuCung,
       lt.TenLoai,
       (
           SELECT COUNT(*)
           FROM VACCINE vc
           WHERE vc.LoaiID = g.LoaiID
       ) AS TongSoVaccine
FROM THU_CUNG tc
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN LOAI_THU_CUNG lt ON g.LoaiID = lt.LoaiID
WHERE EXISTS (
    SELECT 1
    FROM LAN_KHAM lk
    WHERE lk.ThuCungID = tc.ThuCungID
)
AND NOT EXISTS (
    SELECT 1
    FROM VACCINE vc
    WHERE vc.LoaiID = g.LoaiID
      AND NOT EXISTS (
          SELECT 1
          FROM TIEM_CHUNG ti
          WHERE ti.ThuCungID = tc.ThuCungID
            AND ti.VaccineID = vc.VaccineID
      )
)
AND EXISTS (
    SELECT 1
    FROM VACCINE vc
    WHERE vc.LoaiID = g.LoaiID
);

Ý nghĩa: Giúp trung tâm kiểm tra mức độ bao phủ vaccine trong hồ sơ tiêm chủng của từng thú cưng.

Câu 10. Phát hiện thú cưng tiêm nhắc lại sớm
Đề bài: Tìm những trường hợp thú cưng được tiêm cùng một loại vaccine hai lần liên tiếp với khoảng cách ngắn hơn chu kỳ nhắc lại quy định trong 3 năm gần nhất. Hiển thị tên thú cưng, vaccine, ngày tiêm trước, ngày tiêm sau, số ngày cách nhau và chu kỳ nhắc lại.


SELECT tc.ThuCungID, tc.TenThuCung,
       vc.TenVaccine,
       x.NgayTiemTruoc,
       x.NgayTiem AS NgayTiemSau,
       DATEDIFF(x.NgayTiem, x.NgayTiemTruoc)
           AS SoNgayCachNhau,
       vc.ChuKyNhacLaiNgay
FROM (
    SELECT ti.ThuCungID, ti.VaccineID,
           ti.NgayTiem,
           LAG(ti.NgayTiem) OVER (
               PARTITION BY ti.ThuCungID, ti.VaccineID
               ORDER BY ti.NgayTiem, ti.TiemChungID
           ) AS NgayTiemTruoc
    FROM TIEM_CHUNG ti
    WHERE ti.NgayTiem >= DATE_ADD(NOW(), INTERVAL -3 YEAR)
      AND ti.NgayTiem <= NOW()
) x
JOIN THU_CUNG tc ON x.ThuCungID = tc.ThuCungID
JOIN GIONG_THU_CUNG g ON tc.GiongID = g.GiongID
JOIN VACCINE vc ON x.VaccineID = vc.VaccineID
WHERE x.NgayTiemTruoc IS NOT NULL
  AND vc.LoaiID = g.LoaiID
  AND vc.ChuKyNhacLaiNgay IS NOT NULL
  AND DATEDIFF(x.NgayTiem, x.NgayTiemTruoc)
      < vc.ChuKyNhacLaiNgay
ORDER BY SoNgayCachNhau;

Ý nghĩa: Giúp trung tâm phát hiện các trường hợp tiêm nhắc lại sớm hơn lịch quy định để kiểm tra và điều chỉnh lịch tiêm.