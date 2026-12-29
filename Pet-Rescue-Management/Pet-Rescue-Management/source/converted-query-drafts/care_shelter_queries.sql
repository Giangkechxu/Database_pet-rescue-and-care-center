-- MySQL 8.0+ | Truy vấn nghiệp vụ

Câu 1. Hiển thị danh sách nhân viên đang làm việc tại trung tâm
select 
    NhanVienID,
    HoTen,
    ChucVu,
    ChuyenMon,
    SoDienThoai,
    NgayVaoLam
from NHAN_VIEN
where NgayNghiViec IS NULL;

Câu 2. Hiển thị danh sách các khu nuôi có sức chứa từ 20 thú cưng trở lên, sắp xếp theo sức chứa giảm dần
SELECT
    KhuID,
    TenKhu,
    LoaiKhu,
    SucChua
FROM KHU_NUOI
WHERE SucChua >= 20
ORDER BY SucChua DESC;

Câu 3. Hiển thị danh sách thú cưng hiện đang lưu trú tại trung tâm, bao gồm tên thú cưng, tên khu và ngày vào khu
Select
    TC.ThuCungID,
    TC.TenThuCung,
    K.TenKhu,
    LT.NgayVao
from LUU_TRU LT
join THU_CUNG TC on LT.ThuCungID = TC.ThuCungID
join KHU_NUOI K on LT.KhuID = K.KhuID
where LT.NgayRa IS NULL;

Câu 4. Hiển thị danh sách nhân viên và những thú cưng mà họ đang được phân công chăm sóc
Select
    NV.NhanVienID,
    NV.HoTen,
    TC.ThuCungID,
    TC.TenThuCung,
    PC.NgayBatDau,
    PC.NhiemVu
from NHAN_VIEN NV
join PHAN_CONG_CHAM_SOC PC on NV.NhanVienID = PC.NhanVienID
join THU_CUNG TC on PC.ThuCungID = TC.ThuCungID
where PC.NgayKetThuc IS NULL;

Câu 5. Thống kê số lượng thú cưng hiện đang lưu trú tại mỗi khu nuôi
Select
    K.KhuID,
    K.TenKhu,
    count(LT.ThuCungID) 
from KHU_NUOI K
Left join LUU_TRU LT on K.KhuID = LT.KhuID
    and LT.NgayRa IS NULL
Group by
    K.KhuID,
    K.TenKhu;

Câu 6. Tính số ngày lưu trú trung bình của thú cưng theo từng khu nuôi.
Select
    K.KhuID,
    K.TenKhu,
    avg(DATEDIFF(IFNULL(LT.NgayRa, NOW()), LT.NgayVao)
    ) * 1.0) SoNgayLuuTruTrungBinh
from KHU_NUOI K
join LUU_TRU LT on K.KhuID = LT.KhuID
group by
    K.KhuID,
    K.TenKhu;

Câu 7. Thống kê số lượng thú cưng đang được chăm sóc bởi từng nhân viên, chỉ hiển thị nhân viên đang chăm sóc từ 3 thú cưng trở lên
Select
    NV.NhanVienID,
    NV.HoTen,
    count(DISTINCT PC.ThuCungID) AS SoLuongThuCung
from NHAN_VIEN NV
join PHAN_CONG_CHAM_SOC PC on NV.NhanVienID = PC.NhanVienID
where PC.NgayKetThuc IS NULL
group by
    NV.NhanVienID,
    NV.HoTen
Having count(DISTINCT PC.ThuCungID) >= 3
Order by SoLuongThuCung DESC;

Câu 8. Tìm các khu nuôi đã đạt hoặc vượt sức chứa quy định
Select
    K.KhuID,
    K.TenKhu,
    K.SucChua,
    count(LT.LuuTruID) AS SoLuongHienTai
from KHU_NUOI K
left join LUU_TRU LT on K.KhuID = LT.KhuID
    and LT.NgayRa IS NULL
group by
    K.KhuID,
    K.TenKhu,
    K.SucChua
Having count (LT.LuuTruID)  >=  K.SucChua;

Câu 9. Tìm thú cưng đang lưu trú nhưng chưa được phân công nhân viên chăm sóc
Select
    TC.ThuCungID,
    TC.TenThuCung,
    K.TenKhu,
    LT.NgayVao
from THU_CUNG TC
join LUU_TRU LT on TC.ThuCungID = LT.ThuCungID
join KHU_NUOI K on LT.KhuID = K.KhuID
where LT.NgayRa IS NULL
and not exists (
    select 1
    from PHAN_CONG_CHAM_SOC PC
   where PC.ThuCungID = TC.ThuCungID
    and PC.NgayKetThuc IS NULL
);

Câu 10. Xếp hạng nhân viên theo số lượng thú cưng đang được phân công chăm sóc
Select
    NhanVienID,
    HoTen,
    SoLuongThuCung,
    DENSE_RANK() OVER (
        Order by SoLuongThuCung DESC
    ) XepHang
from (
    select
        NV.NhanVienID,
        NV.HoTen,
        count(DISTINCT PC.ThuCungID) SoLuongThuCung
    from NHAN_VIEN NV
    left join PHAN_CONG_CHAM_SOC PC  on  NV.NhanVienID = PC.NhanVienID
        and PC.NgayKetThuc IS NULL
    where NV.NgayNghiViec IS NULL
    group by
        NV.NhanVienID,
        NV.HoTen
) ThongKe
ORDER BY XepHang;






