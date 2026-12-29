/* =====================================================================
   CSDL QUẢN LÝ TRUNG TÂM CỨU TRỢ, BẢO HỘ VÀ NHẬN NUÔI THÚ CƯNG - PHIÊN BẢN 3 (MySQL / MariaDB)
   Dùng cho phpMyAdmin (XAMPP). 23 bảng, ràng buộc khóa ngoại và CHECK, 2 view.
   Yêu cầu: MySQL 8.0.16 trở lên hoặc MariaDB 10.2.1 trở lên (để CHECK có hiệu lực).
   Chạy file này trước, sau đó chạy 02a, 02b, 02c, 02d, cuối cùng 03.
   Muốn chạy lại từ đầu: xóa database (phpMyAdmin > Operations > Drop the database) rồi chạy lại.
   ===================================================================== */
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS TrungTamCuuTroThuCung_V3 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE TrungTamCuuTroThuCung_V3;

CREATE TABLE LOAI_THU_CUNG(
 LoaiID VARCHAR(5) NOT NULL PRIMARY KEY,
 TenLoai VARCHAR(50) NOT NULL,
 MoTa VARCHAR(200) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE GIONG_THU_CUNG(
 GiongID VARCHAR(5) NOT NULL PRIMARY KEY,
 LoaiID VARCHAR(5) NOT NULL,
 TenGiong VARCHAR(100) NOT NULL,
 CanNangToiThieuKg DECIMAL(5,2) NOT NULL,  -- cân nặng trưởng thành thấp nhất của giống
 CanNangToiDaKg DECIMAL(5,2) NOT NULL,  -- cân nặng trưởng thành cao nhất của giống
 CONSTRAINT UQ_GIONG UNIQUE(LoaiID, TenGiong),
 CONSTRAINT CK_GIONG_CANNANG CHECK(CanNangToiThieuKg > 0 AND CanNangToiDaKg >= CanNangToiThieuKg),
 CONSTRAINT fk_giong_thu_cung_loaiid FOREIGN KEY (LoaiID) REFERENCES LOAI_THU_CUNG(LoaiID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE NHAN_VIEN(
 NhanVienID VARCHAR(8) NOT NULL PRIMARY KEY,
 HoTen VARCHAR(100) NOT NULL,
 ChucVu VARCHAR(80) NOT NULL,
 ChuyenMon VARCHAR(100) NULL,
 SoDienThoai VARCHAR(10) NOT NULL UNIQUE,
 NgayVaoLam DATE NOT NULL,
 NgayNghiViec DATE NULL,  -- NULL = còn đang làm việc
 CONSTRAINT CK_NV_CHUCVU CHECK(ChucVu IN ('Bác sĩ thú y', 'Kế toán', 'Nhân viên chăm sóc', 'Nhân viên hành chính', 'Nhân viên tiếp nhận', 'Quản lý trung tâm', 'Điều phối cứu hộ')),
 CONSTRAINT CK_NV_NGAY CHECK(NgayNghiViec IS NULL OR NgayNghiViec >= NgayVaoLam),
 CONSTRAINT CK_NV_SDT CHECK(SoDienThoai REGEXP '^0[0-9]{9}$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE NGUOI_NHAN_NUOI(
 NguoiNhanNuoiID VARCHAR(10) NOT NULL PRIMARY KEY,
 HoTen VARCHAR(100) NOT NULL,
 SoDienThoai VARCHAR(10) NOT NULL UNIQUE,
 Email VARCHAR(120) NOT NULL UNIQUE,
 DiaChi VARCHAR(200) NULL,
 NgheNghiep VARCHAR(80) NULL,
 DieuKienSong VARCHAR(50) NULL,
 KinhNghiemNuoi VARCHAR(50) NULL,
 NgayDangKy DATE NOT NULL,
 CONSTRAINT CK_NNN_SDT CHECK(SoDienThoai REGEXP '^0[0-9]{9}$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE TINH_CACH(
 TinhCachID VARCHAR(5) NOT NULL PRIMARY KEY,
 TenTinhCach VARCHAR(100) NOT NULL UNIQUE,
 MoTa VARCHAR(200) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE KHU_NUOI(
 KhuID VARCHAR(5) NOT NULL PRIMARY KEY,
 TenKhu VARCHAR(100) NOT NULL UNIQUE,
 LoaiKhu VARCHAR(50) NOT NULL,
 SucChua INT NOT NULL CHECK(SucChua > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE VACCINE(
 VaccineID VARCHAR(5) NOT NULL PRIMARY KEY,
 TenVaccine VARCHAR(100) NOT NULL,
 LoaiID VARCHAR(5) NOT NULL,  -- loài được phép tiêm
 PhongBenh VARCHAR(200) NULL,
 TuoiToiThieuTuan INT NOT NULL,
 ChuKyNhacLaiNgay INT NOT NULL,
 GiaThamKhao INT NOT NULL,
 CONSTRAINT UQ_VACCINE UNIQUE(LoaiID, TenVaccine),
 CONSTRAINT fk_vaccine_loaiid FOREIGN KEY (LoaiID) REFERENCES LOAI_THU_CUNG(LoaiID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE LOAI_CHI_PHI(
 LoaiChiPhiID VARCHAR(5) NOT NULL PRIMARY KEY,
 TenLoaiChiPhi VARCHAR(100) NOT NULL UNIQUE,
 NhomChiPhi VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE NHA_TAI_TRO(
 NhaTaiTroID VARCHAR(6) NOT NULL PRIMARY KEY,
 TenNhaTaiTro VARCHAR(150) NOT NULL UNIQUE,
 LoaiNhaTaiTro VARCHAR(30) NOT NULL CHECK(LoaiNhaTaiTro IN ('Cá nhân', 'Doanh nghiệp', 'Tổ chức')),
 SoDienThoai VARCHAR(10) NULL,
 Email VARCHAR(120) NULL,
 DiaChi VARCHAR(200) NULL,
 NgayThamGia DATE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE THU_CUNG(
 ThuCungID VARCHAR(10) NOT NULL PRIMARY KEY,
 TenThuCung VARCHAR(80) NOT NULL,
 GiongID VARCHAR(5) NOT NULL,  -- loài suy ra qua giống
 GioiTinh VARCHAR(30) NOT NULL CHECK(GioiTinh IN ('Đực', 'Cái', 'Chưa xác định')),
 NgaySinh DATE NULL,  -- NULL = không biết ngày sinh (thú cứu hộ, đi lạc...); nếu có thì có thể là ngày ước tính
 MauLong VARCHAR(50) NULL,
 CanNangKg DECIMAL(5,2) NOT NULL CHECK(CanNangKg > 0),  -- cân nặng khi tiếp nhận (thú trưởng thành nằm trong khoảng chuẩn của giống; thú non nhẹ hơn)
 MucNangLuong VARCHAR(30) NULL CHECK(MucNangLuong IN ('Thấp', 'Trung bình', 'Cao')),
 MucThanThien VARCHAR(50) NULL CHECK(MucThanThien IN ('Cần thời gian làm quen', 'Thân thiện', 'Rất thân thiện')),
 TrietSan VARCHAR(20) NOT NULL CHECK(TrietSan IN ('Đã triệt sản', 'Chưa triệt sản')),
 NgayTrietSan DATE NULL,  -- chỉ có khi triệt sản tại trung tâm
 CONSTRAINT CK_TC_NGAYTS CHECK(NgayTrietSan IS NULL OR TrietSan = 'Đã triệt sản'),
 CONSTRAINT CK_TC_GT_TS CHECK(GioiTinh <> 'Chưa xác định' OR TrietSan = 'Chưa triệt sản'),
 CONSTRAINT fk_thu_cung_giongid FOREIGN KEY (GiongID) REFERENCES GIONG_THU_CUNG(GiongID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE THU_CUNG_TINH_CACH(
 ThuCungID VARCHAR(10) NOT NULL,
 TinhCachID VARCHAR(5) NOT NULL,
 PRIMARY KEY(ThuCungID, TinhCachID),
 CONSTRAINT fk_thu_cung_tinh_cach_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_thu_cung_tinh_cach_tinhcachid FOREIGN KEY (TinhCachID) REFERENCES TINH_CACH(TinhCachID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE TIEP_NHAN(
 TiepNhanID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NOT NULL,
 NgayTiepNhan DATE NOT NULL,
 NguonTiepNhan VARCHAR(100) NOT NULL CHECK(NguonTiepNhan IN ('Chủ nuôi bàn giao', 'Cơ quan chức năng chuyển đến', 'Cứu hộ khẩn cấp', 'Người dân bàn giao', 'Đi lạc được tìm thấy')),
 TinhTrangBanDau VARCHAR(100) NOT NULL CHECK(TinhTrangBanDau IN ('Bình thường', 'Bị thương nhẹ', 'Cần theo dõi', 'Mất nước', 'Nhiễm ký sinh trùng', 'Suy dinh dưỡng', 'Đang mang thai')),
 DiaDiemTiepNhan VARCHAR(150) NULL,
 NhanVienID VARCHAR(8) NOT NULL,
 CONSTRAINT UQ_TIEP_NHAN_THUCUNG UNIQUE(ThuCungID),  -- mỗi thú có một hồ sơ tiếp nhận ban đầu
 CONSTRAINT FK_TIEP_NHAN_THUCUNG FOREIGN KEY(ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_tiep_nhan_nhanvienid FOREIGN KEY (NhanVienID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE LUU_TRU(
 LuuTruID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NOT NULL,
 KhuID VARCHAR(5) NOT NULL,
 NgayVao DATE NOT NULL,
 NgayRa DATE NULL,  -- NULL = hiện đang ở khu này
 LyDoChuyen VARCHAR(150) NULL,
 CONSTRAINT CK_LT_NGAY CHECK(NgayRa IS NULL OR NgayRa > NgayVao),
 CONSTRAINT fk_luu_tru_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_luu_tru_khuid FOREIGN KEY (KhuID) REFERENCES KHU_NUOI(KhuID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE PHAN_CONG_CHAM_SOC(
 PhanCongID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NOT NULL,
 NhanVienID VARCHAR(8) NOT NULL,
 NgayBatDau DATE NOT NULL,
 NgayKetThuc DATE NULL,
 NhiemVu VARCHAR(120) NULL,
 CONSTRAINT CK_PC_NGAY CHECK(NgayKetThuc IS NULL OR NgayKetThuc >= NgayBatDau),
 CONSTRAINT fk_phan_cong_cham_soc_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_phan_cong_cham_soc_nhanvienid FOREIGN KEY (NhanVienID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE LAN_KHAM(
 LanKhamID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NOT NULL,
 BacSiID VARCHAR(8) NOT NULL,
 NgayKham DATE NOT NULL,
 LoaiKham VARCHAR(50) NOT NULL CHECK(LoaiKham IN ('Khám đầu vào', 'Khám sau trả lại', 'Khám bệnh', 'Tái khám', 'Khám trước nhận nuôi', 'Phẫu thuật')),
 ChanDoan VARCHAR(100) NULL,
 PhuongPhapDieuTri VARCHAR(150) NULL,
 NgayTaiKham DATE NULL,
 CONSTRAINT CK_LK_TAIKHAM CHECK(NgayTaiKham IS NULL OR NgayTaiKham > NgayKham),
 CONSTRAINT fk_lan_kham_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_lan_kham_bacsiid FOREIGN KEY (BacSiID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE TIEM_CHUNG(
 TiemChungID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NOT NULL,
 VaccineID VARCHAR(5) NOT NULL,
 NgayTiem DATE NOT NULL,
 NgayNhacLai DATE NULL,
 BacSiID VARCHAR(8) NOT NULL,
 CONSTRAINT CK_TIEM_NHACLAI CHECK(NgayNhacLai IS NULL OR NgayNhacLai > NgayTiem),
 CONSTRAINT fk_tiem_chung_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_tiem_chung_vaccineid FOREIGN KEY (VaccineID) REFERENCES VACCINE(VaccineID),
 CONSTRAINT fk_tiem_chung_bacsiid FOREIGN KEY (BacSiID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE DON_NHAN_NUOI(
 DonNhanNuoiID VARCHAR(10) NOT NULL PRIMARY KEY,
 NguoiNhanNuoiID VARCHAR(10) NOT NULL,
 ThuCungID VARCHAR(10) NOT NULL,
 NgayNop DATE NOT NULL,
 NgayXuLy DATE NULL,  -- ngày duyệt / từ chối / hủy; NULL khi đang xét duyệt
 TrangThai VARCHAR(30) NOT NULL CHECK(TrangThai IN ('Đang xét duyệt', 'Đã duyệt', 'Từ chối', 'Đã hủy')),
 NhanVienDuyetID VARCHAR(8) NOT NULL,
 LyDoTuChoiHuy VARCHAR(150) NULL,
 CONSTRAINT UQ_DON UNIQUE(NguoiNhanNuoiID, ThuCungID, NgayNop),
 CONSTRAINT CK_DON_NGAY CHECK(NgayXuLy IS NULL OR NgayXuLy >= NgayNop),
 CONSTRAINT CK_DON_XULY CHECK((TrangThai = 'Đang xét duyệt' AND NgayXuLy IS NULL) OR (TrangThai <> 'Đang xét duyệt' AND NgayXuLy IS NOT NULL)),
 CONSTRAINT fk_don_nhan_nuoi_nguoinhannuoiid FOREIGN KEY (NguoiNhanNuoiID) REFERENCES NGUOI_NHAN_NUOI(NguoiNhanNuoiID),
 CONSTRAINT fk_don_nhan_nuoi_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_don_nhan_nuoi_nhanvienduyetid FOREIGN KEY (NhanVienDuyetID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE BAN_GIAO(
 BanGiaoID VARCHAR(10) NOT NULL PRIMARY KEY,
 DonNhanNuoiID VARCHAR(10) NOT NULL,
 NgayBanGiao DATE NOT NULL,
 NhanVienBanGiaoID VARCHAR(8) NOT NULL,
 PhiNhanNuoi INT NOT NULL CHECK(PhiNhanNuoi >= 0),
 CONSTRAINT UQ_BAN_GIAO_DON UNIQUE(DonNhanNuoiID),  -- mỗi đơn chỉ lập một biên bản bàn giao
 CONSTRAINT FK_BAN_GIAO_DON FOREIGN KEY(DonNhanNuoiID) REFERENCES DON_NHAN_NUOI(DonNhanNuoiID),
 CONSTRAINT fk_ban_giao_nhanvienbangiaoid FOREIGN KEY (NhanVienBanGiaoID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE TRA_LAI_NHAN_NUOI(
 TraLaiID VARCHAR(10) NOT NULL PRIMARY KEY,
 BanGiaoID VARCHAR(10) NOT NULL,
 NgayTra DATE NOT NULL,
 LyDoTra VARCHAR(150) NULL,
 TinhTrangKhiTra VARCHAR(100) NULL,
 NhanVienNhanID VARCHAR(8) NOT NULL,
 CONSTRAINT UQ_TRA_LAI_BANGIAO UNIQUE(BanGiaoID),  -- mỗi lần bàn giao chỉ bị trả lại tối đa một lần
 CONSTRAINT FK_TRA_LAI_BANGIAO FOREIGN KEY(BanGiaoID) REFERENCES BAN_GIAO(BanGiaoID),
 CONSTRAINT fk_tra_lai_nhan_nuoi_nhanviennhanid FOREIGN KEY (NhanVienNhanID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE THEO_DOI_SAU_NHAN_NUOI(
 TheoDoiID VARCHAR(10) NOT NULL PRIMARY KEY,
 BanGiaoID VARCHAR(10) NOT NULL,
 NgayTheoDoi DATE NOT NULL,
 HinhThucLienHe VARCHAR(50) NULL,
 TinhTrangThuCung VARCHAR(100) NULL,
 DanhGia VARCHAR(50) NOT NULL CHECK(DanhGia IN ('Tốt', 'Khá tốt', 'Cần hỗ trợ thêm')),
 GhiChu VARCHAR(200) NULL,
 NhanVienTheoDoiID VARCHAR(8) NOT NULL,
 CONSTRAINT fk_theo_doi_sau_nhan_nuoi_bangiaoid FOREIGN KEY (BanGiaoID) REFERENCES BAN_GIAO(BanGiaoID),
 CONSTRAINT fk_theo_doi_sau_nhan_nuoi_nhanvientheodoiid FOREIGN KEY (NhanVienTheoDoiID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE KET_THUC_LUU_TRU(
 KetThucID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NOT NULL,
 NgayKetThuc DATE NOT NULL,
 HinhThuc VARCHAR(30) NOT NULL CHECK(HinhThuc IN ('Nhận nuôi', 'Đoàn tụ chủ cũ', 'Chuyển giao', 'Tử vong')),
 BanGiaoID VARCHAR(10) NULL,  -- chỉ có khi HinhThuc = Nhận nuôi
 NoiChuyenDen VARCHAR(150) NULL,
 GhiChu VARCHAR(200) NULL,
 NhanVienID VARCHAR(8) NOT NULL,
 CONSTRAINT UQ_KT UNIQUE(ThuCungID, NgayKetThuc),
 CONSTRAINT CK_KT_BANGIAO CHECK((HinhThuc = 'Nhận nuôi' AND BanGiaoID IS NOT NULL) OR (HinhThuc <> 'Nhận nuôi' AND BanGiaoID IS NULL)),
 CONSTRAINT fk_ket_thuc_luu_tru_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_ket_thuc_luu_tru_bangiaoid FOREIGN KEY (BanGiaoID) REFERENCES BAN_GIAO(BanGiaoID),
 CONSTRAINT fk_ket_thuc_luu_tru_nhanvienid FOREIGN KEY (NhanVienID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE CHI_PHI(
 ChiPhiID VARCHAR(10) NOT NULL PRIMARY KEY,
 ThuCungID VARCHAR(10) NULL,  -- NULL = chi phí chung của trung tâm
 NgayPhatSinh DATE NOT NULL,
 LoaiChiPhiID VARCHAR(5) NOT NULL,
 SoTien INT NOT NULL CHECK(SoTien > 0),
 MoTa VARCHAR(200) NULL,
 NhanVienLapID VARCHAR(8) NOT NULL,
 LanKhamID VARCHAR(10) NULL,  -- khoản chi sinh ra từ lần khám nào
 TiemChungID VARCHAR(10) NULL,  -- khoản chi sinh ra từ mũi tiêm nào
 CONSTRAINT CK_CP_NGUON CHECK(LanKhamID IS NULL OR TiemChungID IS NULL),
 CONSTRAINT fk_chi_phi_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_chi_phi_loaichiphiid FOREIGN KEY (LoaiChiPhiID) REFERENCES LOAI_CHI_PHI(LoaiChiPhiID),
 CONSTRAINT fk_chi_phi_nhanvienlapid FOREIGN KEY (NhanVienLapID) REFERENCES NHAN_VIEN(NhanVienID),
 CONSTRAINT fk_chi_phi_lankhamid FOREIGN KEY (LanKhamID) REFERENCES LAN_KHAM(LanKhamID),
 CONSTRAINT fk_chi_phi_tiemchungid FOREIGN KEY (TiemChungID) REFERENCES TIEM_CHUNG(TiemChungID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE DONG_GOP(
 DongGopID VARCHAR(10) NOT NULL PRIMARY KEY,
 NhaTaiTroID VARCHAR(6) NULL,  -- NULL = ẩn danh
 NgayDongGop DATE NOT NULL,
 SoTien INT NOT NULL CHECK(SoTien > 0),
 HinhThuc VARCHAR(30) NOT NULL CHECK(HinhThuc IN ('Chuyển khoản', 'Tiền mặt', 'Hiện vật quy đổi')),
 MucDich VARCHAR(50) NOT NULL CHECK(MucDich IN ('Hoạt động chung', 'Thức ăn', 'Chữa bệnh cho thú cưng', 'Cơ sở vật chất')),
 ThuCungID VARCHAR(10) NULL,
 NhanVienGhiNhanID VARCHAR(8) NOT NULL,
 CONSTRAINT CK_DG_THUCUNG CHECK((MucDich = 'Chữa bệnh cho thú cưng' AND ThuCungID IS NOT NULL) OR (MucDich <> 'Chữa bệnh cho thú cưng' AND ThuCungID IS NULL)),
 CONSTRAINT fk_dong_gop_nhataitroid FOREIGN KEY (NhaTaiTroID) REFERENCES NHA_TAI_TRO(NhaTaiTroID),
 CONSTRAINT fk_dong_gop_thucungid FOREIGN KEY (ThuCungID) REFERENCES THU_CUNG(ThuCungID),
 CONSTRAINT fk_dong_gop_nhanvienghinhanid FOREIGN KEY (NhanVienGhiNhanID) REFERENCES NHAN_VIEN(NhanVienID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/* ---------- Chỉ mục ---------- */
CREATE UNIQUE INDEX UX_KT_BanGiao ON KET_THUC_LUU_TRU(BanGiaoID);
CREATE INDEX IX_THU_CUNG_Giong ON THU_CUNG(GiongID);
CREATE INDEX IX_TIEP_NHAN_Ngay ON TIEP_NHAN(NgayTiepNhan);
CREATE INDEX IX_LUU_TRU_ThuCung ON LUU_TRU(ThuCungID, NgayVao);
CREATE INDEX IX_LUU_TRU_Khu ON LUU_TRU(KhuID, NgayVao);
CREATE INDEX IX_PHAN_CONG_ThuCung ON PHAN_CONG_CHAM_SOC(ThuCungID, NgayBatDau);
CREATE INDEX IX_PHAN_CONG_NhanVien ON PHAN_CONG_CHAM_SOC(NhanVienID);
CREATE INDEX IX_LAN_KHAM_ThuCung ON LAN_KHAM(ThuCungID, NgayKham);
CREATE INDEX IX_LAN_KHAM_BacSi ON LAN_KHAM(BacSiID);
CREATE INDEX IX_TIEM_CHUNG_ThuCung ON TIEM_CHUNG(ThuCungID, NgayTiem);
CREATE INDEX IX_DON_ThuCung ON DON_NHAN_NUOI(ThuCungID);
CREATE INDEX IX_DON_TrangThai ON DON_NHAN_NUOI(TrangThai);
CREATE INDEX IX_DON_NguoiNhan ON DON_NHAN_NUOI(NguoiNhanNuoiID);
CREATE INDEX IX_THEO_DOI_BanGiao ON THEO_DOI_SAU_NHAN_NUOI(BanGiaoID);
CREATE INDEX IX_KET_THUC_ThuCung ON KET_THUC_LUU_TRU(ThuCungID);
CREATE INDEX IX_CHI_PHI_ThuCung ON CHI_PHI(ThuCungID);
CREATE INDEX IX_CHI_PHI_Ngay_Loai ON CHI_PHI(NgayPhatSinh, LoaiChiPhiID);
CREATE INDEX IX_CHI_PHI_LanKham ON CHI_PHI(LanKhamID);
CREATE INDEX IX_CHI_PHI_TiemChung ON CHI_PHI(TiemChungID);
CREATE INDEX IX_DONG_GOP_Ngay ON DONG_GOP(NgayDongGop);

/* ---------- View: trạng thái hiện tại của thú cưng (suy ra từ dữ liệu, không lưu trùng) ---------- */
CREATE OR REPLACE VIEW vw_TRANG_THAI_THU_CUNG AS
SELECT t.ThuCungID,
       CASE WHEN k.NgayKetThuc IS NULL OR (r.NgayTra IS NOT NULL AND r.NgayTra > k.NgayKetThuc) THEN 'Đang ở trung tâm'
            WHEN k.HinhThuc = 'Nhận nuôi' THEN 'Đã nhận nuôi'
            WHEN k.HinhThuc = 'Đoàn tụ chủ cũ' THEN 'Đã đoàn tụ chủ cũ'
            WHEN k.HinhThuc = 'Chuyển giao' THEN 'Đã chuyển giao'
            ELSE 'Đã tử vong' END AS TrangThaiHienTai
FROM THU_CUNG t
LEFT JOIN (SELECT ThuCungID, MAX(NgayKetThuc) AS NgayKetThuc FROM KET_THUC_LUU_TRU GROUP BY ThuCungID) km ON km.ThuCungID = t.ThuCungID
LEFT JOIN KET_THUC_LUU_TRU k ON k.ThuCungID = t.ThuCungID AND k.NgayKetThuc = km.NgayKetThuc
LEFT JOIN (SELECT d.ThuCungID, MAX(tl.NgayTra) AS NgayTra
           FROM TRA_LAI_NHAN_NUOI tl
           JOIN BAN_GIAO b ON b.BanGiaoID = tl.BanGiaoID
           JOIN DON_NHAN_NUOI d ON d.DonNhanNuoiID = b.DonNhanNuoiID
           GROUP BY d.ThuCungID) r ON r.ThuCungID = t.ThuCungID;

/* ---------- View: thu - chi theo tháng ---------- */
CREATE OR REPLACE VIEW vw_THU_CHI_THANG AS
SELECT m.Nam, m.Thang,
       IFNULL(c.TongChi, 0) AS TongChi,
       IFNULL(g.TongDongGop, 0) AS TongDongGop,
       IFNULL(p.TongPhiNhanNuoi, 0) AS TongPhiNhanNuoi,
       IFNULL(g.TongDongGop, 0) + IFNULL(p.TongPhiNhanNuoi, 0) - IFNULL(c.TongChi, 0) AS ChenhLech
FROM (SELECT YEAR(NgayPhatSinh) AS Nam, MONTH(NgayPhatSinh) AS Thang FROM CHI_PHI
      UNION SELECT YEAR(NgayDongGop), MONTH(NgayDongGop) FROM DONG_GOP
      UNION SELECT YEAR(NgayBanGiao), MONTH(NgayBanGiao) FROM BAN_GIAO) m
LEFT JOIN (SELECT YEAR(NgayPhatSinh) AS Nam, MONTH(NgayPhatSinh) AS Thang, SUM(SoTien) AS TongChi FROM CHI_PHI GROUP BY YEAR(NgayPhatSinh), MONTH(NgayPhatSinh)) c ON c.Nam = m.Nam AND c.Thang = m.Thang
LEFT JOIN (SELECT YEAR(NgayDongGop) AS Nam, MONTH(NgayDongGop) AS Thang, SUM(SoTien) AS TongDongGop FROM DONG_GOP GROUP BY YEAR(NgayDongGop), MONTH(NgayDongGop)) g ON g.Nam = m.Nam AND g.Thang = m.Thang
LEFT JOIN (SELECT YEAR(NgayBanGiao) AS Nam, MONTH(NgayBanGiao) AS Thang, SUM(PhiNhanNuoi) AS TongPhiNhanNuoi FROM BAN_GIAO GROUP BY YEAR(NgayBanGiao), MONTH(NgayBanGiao)) p ON p.Nam = m.Nam AND p.Thang = m.Thang;
