/* 
   UNIVERSITY MANAGEMENT SYSTEM - SQL SERVER
   tao CSDL, 17 bang, du lieu mau, XML demo
    */

IF DB_ID(N'UniversityManagement') IS NULL
    CREATE DATABASE UniversityManagement;
GO
USE UniversityManagement;
GO


DECLARE @ChoPhepLamMoi BIT = 1;
IF @ChoPhepLamMoi = 0 AND (
       OBJECT_ID(N'dbo.COSO', N'U') IS NOT NULL
    OR OBJECT_ID(N'dbo.KHOA', N'U') IS NOT NULL
    OR OBJECT_ID(N'dbo.NGUOI', N'U') IS NOT NULL
    OR OBJECT_ID(N'dbo.SINHVIEN', N'U') IS NOT NULL
)
BEGIN
    THROW 50001, N'CSDL da co bang. Hay sao luu du lieu hoac dat @ChoPhepLamMoi = 1 neu muon xoa va tao lai.', 1;
END;

/* Xoa bang theo thu tu phu thuoc */
DROP TABLE IF EXISTS dbo.DANGKY;
DROP TABLE IF EXISTS dbo.LICHHOC;
DROP TABLE IF EXISTS dbo.LOPHOCPHAN;
DROP TABLE IF EXISTS dbo.PHONGHOC;
DROP TABLE IF EXISTS dbo.HOCKY;
DROP TABLE IF EXISTS dbo.HOCPHAN;
DROP TABLE IF EXISTS dbo.SINHVIEN;
DROP TABLE IF EXISTS dbo.LOP_SINHVIEN;
DROP TABLE IF EXISTS dbo.NGANH;
DROP TABLE IF EXISTS dbo.PHANCONG_CHUCVU;
DROP TABLE IF EXISTS dbo.CHUCVU;
DROP TABLE IF EXISTS dbo.GIANGVIEN;
DROP TABLE IF EXISTS dbo.NHANVIEN;
DROP TABLE IF EXISTS dbo.NGUOI;
DROP TABLE IF EXISTS dbo.PHONG_CHUC_NANG;
DROP TABLE IF EXISTS dbo.KHOA;
DROP TABLE IF EXISTS dbo.COSO;
GO

/* 1. CO SO */
CREATE TABLE dbo.COSO (
    MaCoSo VARCHAR(10) NOT NULL PRIMARY KEY,
    TenCoSo NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL
);

/* 2. KHOA: moi khoa truc thuoc dung mot co so */
CREATE TABLE dbo.KHOA (
    MaKhoa VARCHAR(10) NOT NULL PRIMARY KEY,
    TenKhoa NVARCHAR(120) NOT NULL UNIQUE,
    MaCoSo VARCHAR(10) NOT NULL,
    CONSTRAINT FK_KHOA_COSO FOREIGN KEY (MaCoSo) REFERENCES dbo.COSO(MaCoSo)
);

/* 3. PHONG CHUC NANG: moi phong truc thuoc dung mot co so */
CREATE TABLE dbo.PHONG_CHUC_NANG (
    MaPhongBan VARCHAR(10) NOT NULL PRIMARY KEY,
    TenPhongBan NVARCHAR(120) NOT NULL UNIQUE,
    MaCoSo VARCHAR(10) NOT NULL,
    CONSTRAINT FK_PHONG_COSO FOREIGN KEY (MaCoSo) REFERENCES dbo.COSO(MaCoSo)
);

/* 4. NGUOI: ho so ca nhan chung */
CREATE TABLE dbo.NGUOI (
    MaNguoi VARCHAR(10) NOT NULL PRIMARY KEY,
    SoCCCD VARCHAR(12) NOT NULL UNIQUE,
    Ho NVARCHAR(30) NOT NULL,
    TenDem NVARCHAR(80) NULL,
    Ten NVARCHAR(30) NOT NULL,
    NgaySinh DATE NULL,
    GioiTinh NVARCHAR(15) NULL,
    Email VARCHAR(120) NULL,
    SoDienThoai VARCHAR(15) NULL,
    DiaChi NVARCHAR(255) NULL
);

/* 5. GIANGVIEN */
CREATE TABLE dbo.GIANGVIEN (
    MaGV VARCHAR(10) NOT NULL PRIMARY KEY,
    MaNguoi VARCHAR(10) NOT NULL UNIQUE,
    MaKhoa VARCHAR(10) NOT NULL,
    HocVi NVARCHAR(50) NULL,
    HocHam NVARCHAR(50) NULL,
    ChuyenMon NVARCHAR(120) NULL,
    NgayVaoTruong DATE NULL,
    CONSTRAINT FK_GV_NGUOI FOREIGN KEY (MaNguoi) REFERENCES dbo.NGUOI(MaNguoi),
    CONSTRAINT FK_GV_KHOA FOREIGN KEY (MaKhoa) REFERENCES dbo.KHOA(MaKhoa)
);

/* 6. NHANVIEN */
CREATE TABLE dbo.NHANVIEN (
    MaNV VARCHAR(10) NOT NULL PRIMARY KEY,
    MaNguoi VARCHAR(10) NOT NULL UNIQUE,
    MaPhongBan VARCHAR(10) NOT NULL,
    ChucDanhCongViec NVARCHAR(100) NULL,
    NgayVaoTruong DATE NULL,
    CONSTRAINT FK_NV_NGUOI FOREIGN KEY (MaNguoi) REFERENCES dbo.NGUOI(MaNguoi),
    CONSTRAINT FK_NV_PHONG FOREIGN KEY (MaPhongBan) REFERENCES dbo.PHONG_CHUC_NANG(MaPhongBan)
);

/* 7. CHUCVU */
CREATE TABLE dbo.CHUCVU (
    MaChucVu VARCHAR(5) NOT NULL PRIMARY KEY,
    TenChucVu NVARCHAR(100) NOT NULL UNIQUE
);

/* 8. PHANCONG_CHUCVU: chi luu chuc vu hien tai.
   HT/PHT: khong gan khoa/phong.
   TK/PK: bat buoc gan khoa.
   TP/PP: bat buoc gan phong chuc nang. */
CREATE TABLE dbo.PHANCONG_CHUCVU (
    MaPhanCong VARCHAR(10) NOT NULL PRIMARY KEY,
    MaNguoi VARCHAR(10) NOT NULL,
    MaChucVu VARCHAR(5) NOT NULL,
    MaKhoa VARCHAR(10) NULL,
    MaPhongBan VARCHAR(10) NULL,
    NgayBoNhiem DATE NOT NULL,
    CONSTRAINT FK_PCCV_NGUOI FOREIGN KEY (MaNguoi) REFERENCES dbo.NGUOI(MaNguoi),
    CONSTRAINT FK_PCCV_CHUCVU FOREIGN KEY (MaChucVu) REFERENCES dbo.CHUCVU(MaChucVu),
    CONSTRAINT FK_PCCV_KHOA FOREIGN KEY (MaKhoa) REFERENCES dbo.KHOA(MaKhoa),
    CONSTRAINT FK_PCCV_PHONG FOREIGN KEY (MaPhongBan) REFERENCES dbo.PHONG_CHUC_NANG(MaPhongBan),
    CONSTRAINT CK_PCCV_PHAMVI CHECK (
        (MaChucVu IN ('HT','PHT') AND MaKhoa IS NULL AND MaPhongBan IS NULL)
        OR (MaChucVu IN ('TK','PK') AND MaKhoa IS NOT NULL AND MaPhongBan IS NULL)
        OR (MaChucVu IN ('TP','PP') AND MaKhoa IS NULL AND MaPhongBan IS NOT NULL)
    )
);
GO
/* Moi don vi chi co toi da mot nguoi giu moi chuc vu lanh dao hien tai */
CREATE UNIQUE INDEX UX_PCCV_HT ON dbo.PHANCONG_CHUCVU(MaChucVu) WHERE MaChucVu = 'HT';
CREATE UNIQUE INDEX UX_PCCV_PHT ON dbo.PHANCONG_CHUCVU(MaChucVu) WHERE MaChucVu = 'PHT';
CREATE UNIQUE INDEX UX_PCCV_TK ON dbo.PHANCONG_CHUCVU(MaKhoa, MaChucVu) WHERE MaChucVu = 'TK';
CREATE UNIQUE INDEX UX_PCCV_PK ON dbo.PHANCONG_CHUCVU(MaKhoa, MaChucVu) WHERE MaChucVu = 'PK';
CREATE UNIQUE INDEX UX_PCCV_TP ON dbo.PHANCONG_CHUCVU(MaPhongBan, MaChucVu) WHERE MaChucVu = 'TP';
CREATE UNIQUE INDEX UX_PCCV_PP ON dbo.PHANCONG_CHUCVU(MaPhongBan, MaChucVu) WHERE MaChucVu = 'PP';
GO

/* Rang buoc nghiep vu: nguoi duoc bo nhiem phai dung nhom nhan su va don vi.
   HT/PHT: can la giang vien hoac nhan vien.
   TK/PK: phai la giang vien thuoc dung khoa.
   TP/PP: phai la nhan vien thuoc dung phong chuc nang. */
CREATE OR ALTER TRIGGER dbo.TR_PCCV_KiemTraDoiTuong
ON dbo.PHANCONG_CHUCVU
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        WHERE
            (I.MaChucVu IN ('HT','PHT')
             AND NOT EXISTS (SELECT 1 FROM dbo.GIANGVIEN GV WHERE GV.MaNguoi = I.MaNguoi)
             AND NOT EXISTS (SELECT 1 FROM dbo.NHANVIEN NV WHERE NV.MaNguoi = I.MaNguoi))
            OR
            (I.MaChucVu IN ('TK','PK')
             AND NOT EXISTS (SELECT 1 FROM dbo.GIANGVIEN GV
                             WHERE GV.MaNguoi = I.MaNguoi AND GV.MaKhoa = I.MaKhoa))
            OR
            (I.MaChucVu IN ('TP','PP')
             AND NOT EXISTS (SELECT 1 FROM dbo.NHANVIEN NV
                             WHERE NV.MaNguoi = I.MaNguoi AND NV.MaPhongBan = I.MaPhongBan))
    )
    BEGIN
        THROW 50002, N'Nguoi duoc bo nhiem khong dung loai nhan su hoac khong thuoc don vi tuong ung.', 1;
    END;
END;
GO

/* 9. NGANH */
CREATE TABLE dbo.NGANH (
    MaNganh VARCHAR(10) NOT NULL PRIMARY KEY,
    TenNganh NVARCHAR(120) NOT NULL,
    MaKhoa VARCHAR(10) NOT NULL,
    CONSTRAINT FK_NGANH_KHOA FOREIGN KEY (MaKhoa) REFERENCES dbo.KHOA(MaKhoa),
    CONSTRAINT UQ_NGANH UNIQUE (TenNganh, MaKhoa)
);

/* 10. LOP SINH VIEN */
CREATE TABLE dbo.LOP_SINHVIEN (
    MaLopSV VARCHAR(10) NOT NULL PRIMARY KEY,
    TenLop NVARCHAR(80) NOT NULL,
    KhoaHoc VARCHAR(10) NOT NULL,
    NamNhapHoc SMALLINT NOT NULL,
    MaNganh VARCHAR(10) NOT NULL,
    CONSTRAINT FK_LOPSV_NGANH FOREIGN KEY (MaNganh) REFERENCES dbo.NGANH(MaNganh)
);

/* 11. SINHVIEN */
CREATE TABLE dbo.SINHVIEN (
    MaSV VARCHAR(10) NOT NULL PRIMARY KEY,
    MaNguoi VARCHAR(10) NOT NULL UNIQUE,
    MaLopSV VARCHAR(10) NOT NULL,
    NgayNhapHoc DATE NOT NULL,
    NgayKetThuc DATE NULL,
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Đang học',
    CONSTRAINT FK_SV_NGUOI FOREIGN KEY (MaNguoi) REFERENCES dbo.NGUOI(MaNguoi),
    CONSTRAINT FK_SV_LOP FOREIGN KEY (MaLopSV) REFERENCES dbo.LOP_SINHVIEN(MaLopSV),
    CONSTRAINT CK_SV_NGAY CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayNhapHoc),
    CONSTRAINT CK_SV_TRANGTHAI CHECK (TrangThai IN (N'Đang học',N'Bảo lưu',N'Tốt nghiệp',N'Thôi học'))
);

/* 12. HOCPHAN */
CREATE TABLE dbo.HOCPHAN (
    MaHP VARCHAR(10) NOT NULL PRIMARY KEY,
    TenHP NVARCHAR(150) NOT NULL,
    SoTinChi TINYINT NOT NULL,
    MaKhoa VARCHAR(10) NOT NULL,
    CONSTRAINT FK_HP_KHOA FOREIGN KEY (MaKhoa) REFERENCES dbo.KHOA(MaKhoa),
    CONSTRAINT CK_HP_TINCHI CHECK (SoTinChi BETWEEN 1 AND 10)
);

/* 13. HOCKY */
CREATE TABLE dbo.HOCKY (
    MaHocKy VARCHAR(10) NOT NULL PRIMARY KEY,
    NamHoc VARCHAR(9) NOT NULL,
    HocKySo TINYINT NOT NULL,
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    CONSTRAINT CK_HOCKY_SO CHECK (HocKySo IN (1,2,3)),
    CONSTRAINT CK_HOCKY_NGAY CHECK (NgayKetThuc > NgayBatDau),
    CONSTRAINT UQ_HOCKY UNIQUE (NamHoc, HocKySo)
);

/* 14. PHONGHOC */
CREATE TABLE dbo.PHONGHOC (
    MaPhong VARCHAR(10) NOT NULL PRIMARY KEY,
    MaCoSo VARCHAR(10) NOT NULL,
    ToaNha NVARCHAR(50) NOT NULL,
    SucChua SMALLINT NOT NULL,
    LoaiPhong NVARCHAR(50) NOT NULL,
    CONSTRAINT FK_PHONGHOC_COSO FOREIGN KEY (MaCoSo) REFERENCES dbo.COSO(MaCoSo),
    CONSTRAINT CK_PHONGHOC_SUCCHUA CHECK (SucChua > 0)
);

/* 15. LOPHOCPHAN */
CREATE TABLE dbo.LOPHOCPHAN (
    MaLHP VARCHAR(10) NOT NULL PRIMARY KEY,
    MaHP VARCHAR(10) NOT NULL,
    MaHocKy VARCHAR(10) NOT NULL,
    MaGV VARCHAR(10) NOT NULL,
    MaCoSo VARCHAR(10) NOT NULL,
    SiSoToiDa SMALLINT NOT NULL,
    CONSTRAINT FK_LHP_HP FOREIGN KEY (MaHP) REFERENCES dbo.HOCPHAN(MaHP),
    CONSTRAINT FK_LHP_HOCKY FOREIGN KEY (MaHocKy) REFERENCES dbo.HOCKY(MaHocKy),
    CONSTRAINT FK_LHP_GV FOREIGN KEY (MaGV) REFERENCES dbo.GIANGVIEN(MaGV),
    CONSTRAINT FK_LHP_COSO FOREIGN KEY (MaCoSo) REFERENCES dbo.COSO(MaCoSo),
    CONSTRAINT CK_LHP_SISO CHECK (SiSoToiDa BETWEEN 1 AND 300)
);

/* 16. LICHHOC */
CREATE TABLE dbo.LICHHOC (
    MaLich VARCHAR(10) NOT NULL PRIMARY KEY,
    MaLHP VARCHAR(10) NOT NULL,
    MaPhong VARCHAR(10) NOT NULL,
    ThuTrongTuan TINYINT NOT NULL,
    TietBatDau TINYINT NOT NULL,
    TietKetThuc TINYINT NOT NULL,
    CONSTRAINT FK_LICHHOC_LHP FOREIGN KEY (MaLHP) REFERENCES dbo.LOPHOCPHAN(MaLHP),
    CONSTRAINT FK_LICHHOC_PHONG FOREIGN KEY (MaPhong) REFERENCES dbo.PHONGHOC(MaPhong),
    CONSTRAINT CK_LICHHOC_THU CHECK (ThuTrongTuan BETWEEN 2 AND 8),
    CONSTRAINT CK_LICHHOC_TIET CHECK (TietBatDau BETWEEN 1 AND 12 AND TietKetThuc BETWEEN 1 AND 12 AND TietKetThuc >= TietBatDau)
);

/* 17. DANGKY: vua luu dang ky vua luu cac cot diem co ban */
CREATE TABLE dbo.DANGKY (
    MaSV VARCHAR(10) NOT NULL,
    MaLHP VARCHAR(10) NOT NULL,
    NgayDangKy DATE NOT NULL DEFAULT (CONVERT(date, GETDATE())),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Đã đăng ký',
    DiemChuyenCan DECIMAL(4,2) NULL,
    DiemGiuaKy DECIMAL(4,2) NULL,
    DiemCuoiKy DECIMAL(4,2) NULL,
    DiemTongKet DECIMAL(4,2) NULL,
    CONSTRAINT PK_DANGKY PRIMARY KEY (MaSV, MaLHP),
    CONSTRAINT FK_DK_SV FOREIGN KEY (MaSV) REFERENCES dbo.SINHVIEN(MaSV),
    CONSTRAINT FK_DK_LHP FOREIGN KEY (MaLHP) REFERENCES dbo.LOPHOCPHAN(MaLHP),
    CONSTRAINT CK_DK_TRANGTHAI CHECK (TrangThai IN (N'Đã đăng ký',N'Đã hủy',N'Hoàn thành')),
    CONSTRAINT CK_DK_DIEM CHECK (
        (DiemChuyenCan IS NULL OR DiemChuyenCan BETWEEN 0 AND 10) AND
        (DiemGiuaKy IS NULL OR DiemGiuaKy BETWEEN 0 AND 10) AND
        (DiemCuoiKy IS NULL OR DiemCuoiKy BETWEEN 0 AND 10) AND
        (DiemTongKet IS NULL OR DiemTongKet BETWEEN 0 AND 10)
    )
);
GO

/* Kiem tra lich hoc:
   - Phong hoc phai cung co so voi lop hoc phan.
   - Si so toi da cua lop hoc phan khong vuot suc chua phong.
   - Khong trung phong hoac giang vien trong cung hoc ky, thu va tiet. */
CREATE OR ALTER TRIGGER dbo.TR_LICHHOC_KiemTraXungDot
ON dbo.LICHHOC
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP = I.MaLHP
        JOIN dbo.PHONGHOC PH ON PH.MaPhong = I.MaPhong
        WHERE PH.MaCoSo <> LHP.MaCoSo OR LHP.SiSoToiDa > PH.SucChua
    )
    BEGIN
        THROW 50003, N'Phong hoc khong dung co so hoac suc chua nho hon si so toi da cua lop hoc phan.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        JOIN dbo.LOPHOCPHAN L1 ON L1.MaLHP = I.MaLHP
        JOIN dbo.LICHHOC L2 ON L2.MaLich <> I.MaLich
                              AND L2.ThuTrongTuan = I.ThuTrongTuan
                              AND I.TietBatDau <= L2.TietKetThuc
                              AND I.TietKetThuc >= L2.TietBatDau
        JOIN dbo.LOPHOCPHAN L2HP ON L2HP.MaLHP = L2.MaLHP
                                  AND L2HP.MaHocKy = L1.MaHocKy
        WHERE L2.MaPhong = I.MaPhong OR L2HP.MaGV = L1.MaGV
    )
    BEGIN
        THROW 50004, N'Lich hoc bi trung phong hoac trung lich giang vien trong cung hoc ky.', 1;
    END;
END;
GO

/* Bao ve tinh nhat quan neu cap nhat lop hoc phan sau khi da xep lich. */
CREATE OR ALTER TRIGGER dbo.TR_LOPHOCPHAN_KiemTraPhong
ON dbo.LOPHOCPHAN
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        JOIN dbo.LICHHOC LH ON LH.MaLHP = I.MaLHP
        JOIN dbo.PHONGHOC PH ON PH.MaPhong = LH.MaPhong
        WHERE I.MaCoSo <> PH.MaCoSo OR I.SiSoToiDa > PH.SucChua
    )
    BEGIN
        THROW 50008, N'Cap nhat lop hoc phan lam lich hoc khong con dung co so hoac suc chua phong.', 1;
    END;
END;
GO

/* Bao ve tinh nhat quan neu cap nhat co so/suc chua cua phong da co lich. */
CREATE OR ALTER TRIGGER dbo.TR_PHONGHOC_KiemTraLich
ON dbo.PHONGHOC
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        JOIN dbo.LICHHOC LH ON LH.MaPhong = I.MaPhong
        JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP = LH.MaLHP
        WHERE I.MaCoSo <> LHP.MaCoSo OR LHP.SiSoToiDa > I.SucChua
    )
    BEGIN
        THROW 50009, N'Cap nhat phong hoc lam lich hoc khong con dung co so hoac suc chua.', 1;
    END;
END;
GO

/* Kiem tra dang ky:
   - Chi sinh vien dang hoc moi duoc dang ky.
   - Khong vuot si so toi da.
   - Mot sinh vien khong the hoc hai lop trung tiet trong cung hoc ky. */
CREATE OR ALTER TRIGGER dbo.TR_DANGKY_KiemTraDangKy
ON dbo.DANGKY
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        JOIN dbo.SINHVIEN SV ON SV.MaSV = I.MaSV
        WHERE I.TrangThai <> N'Đã hủy' AND SV.TrangThai <> N'Đang học'
    )
    BEGIN
        THROW 50005, N'Chi sinh vien dang o trang thai Dang hoc moi duoc dang ky hoc phan.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT MaLHP FROM inserted WHERE TrangThai <> N'Đã hủy') I
        JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP = I.MaLHP
        CROSS APPLY (
            SELECT COUNT_BIG(*) AS SoLuong
            FROM dbo.DANGKY DK WITH (UPDLOCK, HOLDLOCK)
            WHERE DK.MaLHP = LHP.MaLHP AND DK.TrangThai <> N'Đã hủy'
        ) SL
        WHERE SL.SoLuong > LHP.SiSoToiDa
    )
    BEGIN
        THROW 50006, N'Lop hoc phan da dat si so toi da, khong the dang ky them.', 1;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        JOIN dbo.LOPHOCPHAN L1 ON L1.MaLHP = I.MaLHP
        JOIN dbo.LICHHOC LH1 ON LH1.MaLHP = L1.MaLHP
        JOIN dbo.DANGKY DK2 ON DK2.MaSV = I.MaSV
                            AND DK2.MaLHP <> I.MaLHP
                            AND DK2.TrangThai <> N'Đã hủy'
        JOIN dbo.LOPHOCPHAN L2 ON L2.MaLHP = DK2.MaLHP
                               AND L2.MaHocKy = L1.MaHocKy
        JOIN dbo.LICHHOC LH2 ON LH2.MaLHP = L2.MaLHP
                             AND LH2.ThuTrongTuan = LH1.ThuTrongTuan
                             AND LH1.TietBatDau <= LH2.TietKetThuc
                             AND LH1.TietKetThuc >= LH2.TietBatDau
        WHERE I.TrangThai <> N'Đã hủy'
    )
    BEGIN
        THROW 50007, N'Sinh vien da dang ky mot lop hoc phan khac trung lich trong cung hoc ky.', 1;
    END;
END;
GO

/* Chi muc ho tro cac truy van lien ket va loc thuong dung */
CREATE INDEX IX_LICHHOC_MaLHP_Thu_Tiet ON dbo.LICHHOC(MaLHP, ThuTrongTuan, TietBatDau, TietKetThuc);
CREATE INDEX IX_LICHHOC_MaPhong_Thu_Tiet ON dbo.LICHHOC(MaPhong, ThuTrongTuan, TietBatDau, TietKetThuc);
CREATE INDEX IX_DANGKY_MaLHP_TrangThai ON dbo.DANGKY(MaLHP, TrangThai) INCLUDE (MaSV, DiemTongKet);
CREATE INDEX IX_LOPHOCPHAN_HocKy_GiangVien ON dbo.LOPHOCPHAN(MaHocKy, MaGV);
GO

/* Thu tuc dang ky hoc phan de giao dien ung dung goi; trigger van bao ve
   ca truong hop nguoi dung INSERT truc tiep vao bang. */
CREATE OR ALTER PROCEDURE dbo.usp_DangKyHocPhan
    @MaSV VARCHAR(10),
    @MaLHP VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.DANGKY(MaSV, MaLHP, TrangThai)
        VALUES (@MaSV, @MaLHP, N'Đã đăng ký');

        COMMIT TRANSACTION;
        SELECT N'Dang ky hoc phan thanh cong.' AS ThongBao;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

/* =========================== DU LIEU MAU =========================== */
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

INSERT INTO dbo.COSO(MaCoSo,TenCoSo,DiaChi) VALUES
('CS01',N'Cơ sở Sài Gòn',N'TP. Hồ Chí Minh'),
('CS02',N'Cơ sở Tăng Nhơn Phú',N'TP. Thủ Đức, TP. Hồ Chí Minh');

/* Theo quyết định đã chốt: Luật và Kinh tế ở Sài Gòn.
   CNTT và Kỹ thuật tạm đặt ở Tăng Nhơn Phú để có dữ liệu mẫu; nhóm có thể đổi nếu khác thực tế. */
INSERT INTO dbo.KHOA(MaKhoa,TenKhoa,MaCoSo) VALUES
('K01',N'Khoa Công nghệ thông tin','CS02'),
('K02',N'Khoa Kinh tế','CS01'),
('K03',N'Khoa Kỹ thuật','CS02'),
('K04',N'Khoa Luật','CS01');

/* Bốn phòng chức năng: cơ sở đặt phòng là giả định dữ liệu mẫu */
INSERT INTO dbo.PHONG_CHUC_NANG(MaPhongBan,TenPhongBan,MaCoSo) VALUES
('P01',N'Phòng Tổng hợp','CS01'),
('P02',N'Phòng Công tác sinh viên','CS01'),
('P03',N'Phòng Đào tạo','CS01'),
('P04',N'Phòng Tài chính','CS01');

/* 18 nguoi lanh dao: N001-N010 lanh dao truong/khoa; N011-N018 lanh dao phong.
   N019-N026 la sinh vien. So CCCD va thong tin deu la gia lap. */
INSERT INTO dbo.NGUOI(MaNguoi,SoCCCD,Ho,TenDem,Ten,NgaySinh,GioiTinh,Email,SoDienThoai,DiaChi) VALUES
('N001','079000000001',N'Nguyễn',N'Văn',N'An','1975-01-10',N'Nam','an.nv@example.edu.vn','0900000001',N'TP. Hồ Chí Minh'),
('N002','079000000002',N'Trần',N'Thị',N'Bình','1978-02-12',N'Nữ','binh.tt@example.edu.vn','0900000002',N'TP. Hồ Chí Minh'),
('N003','079000000003',N'Lê',N'Minh',N'Cường','1980-03-15',N'Nam','cuong.lm@example.edu.vn','0900000003',N'TP. Hồ Chí Minh'),
('N004','079000000004',N'Phạm',N'Thị',N'Dung','1981-04-18',N'Nữ','dung.pt@example.edu.vn','0900000004',N'TP. Hồ Chí Minh'),
('N005','079000000005',N'Hoàng',N'Quốc',N'Em','1979-05-20',N'Nam','em.hq@example.edu.vn','0900000005',N'TP. Hồ Chí Minh'),
('N006','079000000006',N'Võ',N'Thanh',N'Giang','1982-06-22',N'Nữ','giang.vt@example.edu.vn','0900000006',N'TP. Hồ Chí Minh'),
('N007','079000000007',N'Đặng',N'Văn',N'Hải','1983-07-24',N'Nam','hai.dv@example.edu.vn','0900000007',N'TP. Hồ Chí Minh'),
('N008','079000000008',N'Bùi',N'Thị',N'Hạnh','1984-08-26',N'Nữ','hanh.bt@example.edu.vn','0900000008',N'TP. Hồ Chí Minh'),
('N009','079000000009',N'Đỗ',N'Hoàng',N'Khang','1980-09-28',N'Nam','khang.dh@example.edu.vn','0900000009',N'TP. Hồ Chí Minh'),
('N010','079000000010',N'Ngô',N'Thị',N'Lan','1982-10-30',N'Nữ','lan.nt@example.edu.vn','0900000010',N'TP. Hồ Chí Minh'),
('N011','079000000011',N'Phan',N'Văn',N'Minh','1985-01-11',N'Nam','minh.pv@example.edu.vn','0900000011',N'TP. Hồ Chí Minh'),
('N012','079000000012',N'Đinh',N'Thị',N'Nga','1986-02-13',N'Nữ','nga.dt@example.edu.vn','0900000012',N'TP. Hồ Chí Minh'),
('N013','079000000013',N'Trương',N'Quốc',N'Phong','1987-03-15',N'Nam','phong.tq@example.edu.vn','0900000013',N'TP. Hồ Chí Minh'),
('N014','079000000014',N'Vũ',N'Thị',N'Quỳnh','1988-04-17',N'Nữ','quynh.vt@example.edu.vn','0900000014',N'TP. Hồ Chí Minh'),
('N015','079000000015',N'Hồ',N'Văn',N'Sơn','1984-05-19',N'Nam','son.hv@example.edu.vn','0900000015',N'TP. Hồ Chí Minh'),
('N016','079000000016',N'Lý',N'Thị',N'Tâm','1985-06-21',N'Nữ','tam.lt@example.edu.vn','0900000016',N'TP. Hồ Chí Minh'),
('N017','079000000017',N'Mai',N'Quốc',N'Thắng','1986-07-23',N'Nam','thang.mq@example.edu.vn','0900000017',N'TP. Hồ Chí Minh'),
('N018','079000000018',N'Cao',N'Thị',N'Uyên','1987-08-25',N'Nữ','uyen.ct@example.edu.vn','0900000018',N'TP. Hồ Chí Minh'),
('N019','079000000019',N'Nguyễn',N'Hoàng',N'Nam','2005-01-01',N'Nam','nam.nh@student.example.edu.vn','0910000019',N'TP. Hồ Chí Minh'),
('N020','079000000020',N'Trần',N'Minh',N'Anh','2005-02-02',N'Nữ','anh.tm@student.example.edu.vn','0910000020',N'TP. Hồ Chí Minh'),
('N021','079000000021',N'Lê',N'Quốc',N'Bảo','2005-03-03',N'Nam','bao.lq@student.example.edu.vn','0910000021',N'TP. Hồ Chí Minh'),
('N022','079000000022',N'Phạm',N'Thùy',N'Chi','2005-04-04',N'Nữ','chi.pt@student.example.edu.vn','0910000022',N'TP. Hồ Chí Minh'),
('N023','079000000023',N'Hoàng',N'Gia',N'Duy','2005-05-05',N'Nam','duy.hg@student.example.edu.vn','0910000023',N'TP. Hồ Chí Minh'),
('N024','079000000024',N'Võ',N'Thanh',N'Hà','2005-06-06',N'Nữ','ha.vt@student.example.edu.vn','0910000024',N'TP. Hồ Chí Minh'),
('N025','079000000025',N'Đặng',N'Minh',N'Khoa','2005-07-07',N'Nam','khoa.dm@student.example.edu.vn','0910000025',N'TP. Hồ Chí Minh'),
('N026','079000000026',N'Bùi',N'Ngọc',N'Linh','2005-08-08',N'Nữ','linh.bn@student.example.edu.vn','0910000026',N'TP. Hồ Chí Minh'),
('N027','079000000027',N'Đỗ',N'Tuấn',N'Long','1989-09-09',N'Nam','long.dt@example.edu.vn','0900000027',N'TP. Hồ Chí Minh'),
('N028','079000000028',N'Ngô',N'Mai',N'Phương','1990-10-10',N'Nữ','phuong.nm@example.edu.vn','0900000028',N'TP. Hồ Chí Minh');

INSERT INTO dbo.GIANGVIEN(MaGV,MaNguoi,MaKhoa,HocVi,HocHam,ChuyenMon,NgayVaoTruong) VALUES
('GV001','N001','K01',N'Tiến sĩ',N'Phó giáo sư',N'Cơ sở dữ liệu','2010-09-01'),
('GV002','N002','K01',N'Thạc sĩ',NULL,N'Lập trình','2012-09-01'),
('GV003','N003','K02',N'Tiến sĩ',N'Phó giáo sư',N'Kinh tế học','2011-09-01'),
('GV004','N004','K02',N'Tiến sĩ',NULL,N'Tài chính','2013-09-01'),
('GV005','N005','K03',N'Tiến sĩ',N'Giáo sư',N'Cơ khí','2009-09-01'),
('GV006','N006','K03',N'Thạc sĩ',NULL,N'Điện - điện tử','2014-09-01'),
('GV007','N007','K04',N'Tiến sĩ',N'Phó giáo sư',N'Luật dân sự','2010-09-01'),
('GV008','N008','K04',N'Thạc sĩ',NULL,N'Luật kinh tế','2015-09-01'),
('GV009','N009','K01',N'Thạc sĩ',NULL,N'Mạng máy tính','2016-09-01'),
('GV010','N010','K01',N'Tiến sĩ',NULL,N'Hệ thống thông tin','2017-09-01');

INSERT INTO dbo.NHANVIEN(MaNV,MaNguoi,MaPhongBan,ChucDanhCongViec,NgayVaoTruong) VALUES
('NV001','N011','P01',N'Chuyên viên tổng hợp','2012-01-01'),
('NV002','N012','P01',N'Chuyên viên','2014-01-01'),
('NV003','N013','P02',N'Chuyên viên công tác sinh viên','2013-01-01'),
('NV004','N014','P02',N'Chuyên viên','2015-01-01'),
('NV005','N015','P03',N'Chuyên viên đào tạo','2011-01-01'),
('NV006','N016','P03',N'Chuyên viên','2016-01-01'),
('NV007','N017','P04',N'Kế toán viên','2012-01-01'),
('NV008','N018','P04',N'Kế toán viên','2017-01-01'),
('NV009','N027','P03',N'Chuyên viên hệ thống','2018-01-01'),
('NV010','N028','P02',N'Chuyên viên hỗ trợ sinh viên','2019-01-01');

INSERT INTO dbo.CHUCVU(MaChucVu,TenChucVu) VALUES
('HT',N'Hiệu trưởng'),('PHT',N'Phó hiệu trưởng'),
('TK',N'Trưởng khoa'),('PK',N'Phó khoa'),
('TP',N'Trưởng phòng'),('PP',N'Phó trưởng phòng');

INSERT INTO dbo.PHANCONG_CHUCVU(MaPhanCong,MaNguoi,MaChucVu,MaKhoa,MaPhongBan,NgayBoNhiem) VALUES
('PC001','N001','HT',NULL,NULL,'2024-01-01'),
('PC002','N002','PHT',NULL,NULL,'2024-01-01'),
('PC003','N009','TK','K01',NULL,'2024-01-01'),
('PC004','N010','PK','K01',NULL,'2024-01-01'),
('PC005','N003','TK','K02',NULL,'2024-01-01'),
('PC006','N004','PK','K02',NULL,'2024-01-01'),
('PC007','N005','TK','K03',NULL,'2024-01-01'),
('PC008','N006','PK','K03',NULL,'2024-01-01'),
('PC009','N007','TK','K04',NULL,'2024-01-01'),
('PC010','N008','PK','K04',NULL,'2024-01-01'),
('PC011','N011','TP',NULL,'P01','2024-01-01'),
('PC012','N012','PP',NULL,'P01','2024-01-01'),
('PC013','N013','TP',NULL,'P02','2024-01-01'),
('PC014','N014','PP',NULL,'P02','2024-01-01'),
('PC015','N015','TP',NULL,'P03','2024-01-01'),
('PC016','N016','PP',NULL,'P03','2024-01-01'),
('PC017','N017','TP',NULL,'P04','2024-01-01'),
('PC018','N018','PP',NULL,'P04','2024-01-01');

INSERT INTO dbo.NGANH(MaNganh,TenNganh,MaKhoa) VALUES
('N-CNTT',N'Công nghệ thông tin','K01'),
('N-KT',N'Kinh tế học','K02'),
('N-TC',N'Tài chính - Ngân hàng','K02'),
('N-CK',N'Cơ khí','K03'),
('N-LKT',N'Luật kinh tế','K04');

INSERT INTO dbo.LOP_SINHVIEN(MaLopSV,TenLop,KhoaHoc,NamNhapHoc,MaNganh) VALUES
('CNTT-K25A',N'Công nghệ thông tin 25A','K25',2025,'N-CNTT'),
('KT-K25A',N'Kinh tế 25A','K25',2025,'N-KT'),
('TC-K25A',N'Tài chính ngân hàng 25A','K25',2025,'N-TC'),
('CK-K25A',N'Cơ khí 25A','K25',2025,'N-CK'),
('LKT-K25A',N'Luật kinh tế 25A','K25',2025,'N-LKT');

INSERT INTO dbo.SINHVIEN(MaSV,MaNguoi,MaLopSV,NgayNhapHoc,NgayKetThuc,TrangThai) VALUES
('SV001','N019','CNTT-K25A','2025-09-05',NULL,N'Đang học'),
('SV002','N020','CNTT-K25A','2025-09-05',NULL,N'Đang học'),
('SV003','N021','KT-K25A','2025-09-05',NULL,N'Đang học'),
('SV004','N022','TC-K25A','2025-09-05',NULL,N'Đang học'),
('SV005','N023','CK-K25A','2025-09-05',NULL,N'Đang học'),
('SV006','N024','LKT-K25A','2025-09-05',NULL,N'Đang học'),
('SV007','N025','CNTT-K25A','2025-09-05',NULL,N'Đang học'),
('SV008','N026','KT-K25A','2025-09-05',NULL,N'Đang học');

INSERT INTO dbo.HOCPHAN(MaHP,TenHP,SoTinChi,MaKhoa) VALUES
('HP001',N'Cơ sở dữ liệu',3,'K01'),
('HP002',N'Lập trình căn bản',3,'K01'),
('HP003',N'Nguyên lý kinh tế',3,'K02'),
('HP004',N'Tài chính doanh nghiệp',3,'K02'),
('HP005',N'Cơ học kỹ thuật',3,'K03'),
('HP006',N'Pháp luật đại cương',2,'K04');

INSERT INTO dbo.HOCKY(MaHocKy,NamHoc,HocKySo,NgayBatDau,NgayKetThuc) VALUES
('HK1-2526','2025-2026',1,'2025-09-01','2026-01-15'),
('HK2-2526','2025-2026',2,'2026-02-01','2026-06-15');

INSERT INTO dbo.PHONGHOC(MaPhong,MaCoSo,ToaNha,SucChua,LoaiPhong) VALUES
('SG-A101','CS01',N'A',50,N'Phòng lý thuyết'),
('SG-A201','CS01',N'A',40,N'Phòng máy tính'),
('TNP-B101','CS02',N'B',60,N'Phòng lý thuyết'),
('TNP-B202','CS02',N'B',35,N'Phòng thực hành');

INSERT INTO dbo.LOPHOCPHAN(MaLHP,MaHP,MaHocKy,MaGV,MaCoSo,SiSoToiDa) VALUES
('LHP001','HP001','HK1-2526','GV001','CS02',35),
('LHP002','HP002','HK1-2526','GV002','CS02',40),
('LHP003','HP003','HK1-2526','GV003','CS01',45),
('LHP004','HP004','HK1-2526','GV004','CS01',45),
('LHP005','HP005','HK1-2526','GV005','CS02',35),
('LHP006','HP006','HK1-2526','GV007','CS01',40);

INSERT INTO dbo.LICHHOC(MaLich,MaLHP,MaPhong,ThuTrongTuan,TietBatDau,TietKetThuc) VALUES
('LH001','LHP001','TNP-B202',2,1,3),
('LH002','LHP002','TNP-B101',3,1,3),
('LH003','LHP003','SG-A101',2,4,6),
('LH004','LHP004','SG-A101',4,1,3),
('LH005','LHP005','TNP-B202',5,1,3),
('LH006','LHP006','SG-A201',6,4,5);

INSERT INTO dbo.DANGKY(MaSV,MaLHP,NgayDangKy,TrangThai,DiemChuyenCan,DiemGiuaKy,DiemCuoiKy,DiemTongKet) VALUES
('SV001','LHP001','2025-09-10',N'Hoàn thành',9.0,8.0,8.5,8.5),
('SV001','LHP002','2025-09-10',N'Hoàn thành',8.5,7.5,8.0,8.0),
('SV002','LHP001','2025-09-10',N'Hoàn thành',8.0,7.0,7.5,7.5),
('SV002','LHP002','2025-09-10',N'Hoàn thành',9.0,8.0,8.0,8.3),
('SV003','LHP003','2025-09-10',N'Hoàn thành',8.5,8.0,8.5,8.4),
('SV004','LHP004','2025-09-10',N'Hoàn thành',9.0,8.5,9.0,8.9),
('SV005','LHP005','2025-09-10',N'Đã đăng ký',NULL,NULL,NULL,NULL),
('SV006','LHP006','2025-09-10',N'Đã đăng ký',NULL,NULL,NULL,NULL),
('SV007','LHP001','2025-09-10',N'Đã đăng ký',NULL,NULL,NULL,NULL),
('SV008','LHP003','2025-09-10',N'Đã đăng ký',NULL,NULL,NULL,NULL);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* ========================= CAC CAU TRUY VAN MAU ===================== */
-- 1. Danh sach khoa kem co so
SELECT K.MaKhoa,K.TenKhoa,C.TenCoSo
FROM dbo.KHOA AS K JOIN dbo.COSO AS C ON C.MaCoSo=K.MaCoSo;

-- 2. Danh sach sinh vien kem lop, nganh, khoa
SELECT SV.MaSV, CONCAT(N.Ho,N' ',COALESCE(N.TenDem+N' ',N''),N.Ten) AS HoTen,
       L.TenLop, NG.TenNganh, K.TenKhoa
FROM dbo.SINHVIEN SV
JOIN dbo.NGUOI N ON N.MaNguoi=SV.MaNguoi
JOIN dbo.LOP_SINHVIEN L ON L.MaLopSV=SV.MaLopSV
JOIN dbo.NGANH NG ON NG.MaNganh=L.MaNganh
JOIN dbo.KHOA K ON K.MaKhoa=NG.MaKhoa;

-- 3. Thoi khoa bieu kem giang vien va phong
SELECT LHP.MaLHP, HP.TenHP, GV.MaGV,
       CONCAT(N.Ho,N' ',COALESCE(N.TenDem+N' ',N''),N.Ten) AS GiangVien,
       LH.ThuTrongTuan,LH.TietBatDau,LH.TietKetThuc,PH.MaPhong,C.TenCoSo
FROM dbo.LICHHOC LH
JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP=LH.MaLHP
JOIN dbo.HOCPHAN HP ON HP.MaHP=LHP.MaHP
JOIN dbo.GIANGVIEN GV ON GV.MaGV=LHP.MaGV
JOIN dbo.NGUOI N ON N.MaNguoi=GV.MaNguoi
JOIN dbo.PHONGHOC PH ON PH.MaPhong=LH.MaPhong
JOIN dbo.COSO C ON C.MaCoSo=PH.MaCoSo
ORDER BY LH.ThuTrongTuan,LH.TietBatDau;

-- 4. Bang diem cua sinh vien
SELECT SV.MaSV,HP.TenHP,DK.DiemChuyenCan,DK.DiemGiuaKy,DK.DiemCuoiKy,DK.DiemTongKet
FROM dbo.DANGKY DK
JOIN dbo.SINHVIEN SV ON SV.MaSV=DK.MaSV
JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP=DK.MaLHP
JOIN dbo.HOCPHAN HP ON HP.MaHP=LHP.MaHP
ORDER BY SV.MaSV,HP.TenHP;

-- 5. Danh sach Ban dieu hanh: Hieu truong, Pho hieu truong, Truong khoa, Truong phong
SELECT CV.TenChucVu,
       CONCAT(N.Ho,N' ',COALESCE(N.TenDem+N' ',N''),N.Ten) AS HoTen,
       COALESCE(K.TenKhoa,P.TenPhongBan,N'Ban giám hiệu') AS DonVi
FROM dbo.PHANCONG_CHUCVU PC
JOIN dbo.CHUCVU CV ON CV.MaChucVu=PC.MaChucVu
JOIN dbo.NGUOI N ON N.MaNguoi=PC.MaNguoi
LEFT JOIN dbo.KHOA K ON K.MaKhoa=PC.MaKhoa
LEFT JOIN dbo.PHONG_CHUC_NANG P ON P.MaPhongBan=PC.MaPhongBan
WHERE PC.MaChucVu IN ('HT','PHT','TK','TP')
ORDER BY CASE PC.MaChucVu WHEN 'HT' THEN 1 WHEN 'PHT' THEN 2 WHEN 'TK' THEN 3 ELSE 4 END;
GO

-- 6. Thong ke si so dang ky va diem trung binh theo tung lop hoc phan (GROUP BY + HAVING)
SELECT LHP.MaLHP, HP.TenHP,
       COUNT(DK.MaSV) AS SoLuongDangKy,
       LHP.SiSoToiDa,
       ROUND(AVG(DK.DiemTongKet), 2) AS DiemTrungBinh
FROM dbo.LOPHOCPHAN LHP
JOIN dbo.HOCPHAN HP ON HP.MaHP = LHP.MaHP
LEFT JOIN dbo.DANGKY DK ON DK.MaLHP = LHP.MaLHP AND DK.TrangThai <> N'Đã hủy'
GROUP BY LHP.MaLHP, HP.TenHP, LHP.SiSoToiDa
HAVING COUNT(DK.MaSV) > 0
ORDER BY LHP.MaLHP;

-- 7. Tinh diem trung binh tich luy (GPA) theo tin chi cua sinh vien dat loai Gioi (>= 8.0)
SELECT SV.MaSV,
       CONCAT(N.Ho, N' ', COALESCE(N.TenDem + N' ', N''), N.Ten) AS HoTen,
       SUM(HP.SoTinChi) AS TongTinChiDat,
       ROUND(SUM(DK.DiemTongKet * HP.SoTinChi) / SUM(HP.SoTinChi), 2) AS DiemTB_TichLuy
FROM dbo.SINHVIEN SV
JOIN dbo.NGUOI N ON N.MaNguoi = SV.MaNguoi
JOIN dbo.DANGKY DK ON DK.MaSV = SV.MaSV
JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP = DK.MaLHP
JOIN dbo.HOCPHAN HP ON HP.MaHP = LHP.MaHP
WHERE DK.TrangThai = N'Hoàn thành' AND DK.DiemTongKet IS NOT NULL
GROUP BY SV.MaSV, N.Ho, N.TenDem, N.Ten
HAVING ROUND(SUM(DK.DiemTongKet * HP.SoTinChi) / SUM(HP.SoTinChi), 2) >= 8.0
ORDER BY DiemTB_TichLuy DESC;
GO

-- 8. Tao khung nhin (VIEW) tong hop ket qua hoc tap de phuc vu tra cuu nhanh
DROP VIEW IF EXISTS dbo.vw_KetQuaHocTap;
GO
CREATE VIEW dbo.vw_KetQuaHocTap AS
SELECT SV.MaSV,
       CONCAT(N.Ho, N' ', COALESCE(N.TenDem + N' ', N''), N.Ten) AS HoTen,
       L.TenLop, HP.MaHP, HP.TenHP, HP.SoTinChi,
       DK.DiemChuyenCan, DK.DiemGiuaKy, DK.DiemCuoiKy, DK.DiemTongKet, DK.TrangThai
FROM dbo.DANGKY DK
JOIN dbo.SINHVIEN SV ON SV.MaSV = DK.MaSV
JOIN dbo.NGUOI N ON N.MaNguoi = SV.MaNguoi
JOIN dbo.LOP_SINHVIEN L ON L.MaLopSV = SV.MaLopSV
JOIN dbo.LOPHOCPHAN LHP ON LHP.MaLHP = DK.MaLHP
JOIN dbo.HOCPHAN HP ON HP.MaHP = LHP.MaHP;
GO

SELECT * FROM dbo.vw_KetQuaHocTap WHERE TrangThai = N'Hoàn thành';

/* ============================ XML DEMO ==============================
   Cac vi du duoi day minh hoa tao XML va truy van XML trong SQL Server.
  
*/

-- XML 1: Xuat danh sach khoa va co so bang FOR XML PATH
SELECT K.MaKhoa AS [@MaKhoa],
       K.TenKhoa AS [TenKhoa],
       C.TenCoSo AS [CoSo]
FROM dbo.KHOA K
JOIN dbo.COSO C ON C.MaCoSo=K.MaCoSo
ORDER BY K.MaKhoa
FOR XML PATH('Khoa'), ROOT('DanhSachKhoa'), TYPE;

-- XML 2: Xuat sinh vien kem thong tin lop/nganh bang truy van long FOR XML PATH
SELECT SV.MaSV AS [@MaSV],
       CONCAT(N.Ho,N' ',COALESCE(N.TenDem+N' ',N''),N.Ten) AS [HoTen],
       L.TenLop AS [Lop],
       NG.TenNganh AS [Nganh]
FROM dbo.SINHVIEN SV
JOIN dbo.NGUOI N ON N.MaNguoi=SV.MaNguoi
JOIN dbo.LOP_SINHVIEN L ON L.MaLopSV=SV.MaLopSV
JOIN dbo.NGANH NG ON NG.MaNganh=L.MaNganh
ORDER BY SV.MaSV
FOR XML PATH('SinhVien'), ROOT('DanhSachSinhVien'), TYPE;

-- XML 3: Luu ket qua XML vao bien co kieu du lieu XML
DECLARE @XmlSinhVien XML;
SET @XmlSinhVien = (
    SELECT SV.MaSV AS [@MaSV],
           CONCAT(N.Ho,N' ',COALESCE(N.TenDem+N' ',N''),N.Ten) AS [HoTen],
           SV.TrangThai AS [TrangThai]
    FROM dbo.SINHVIEN SV
    JOIN dbo.NGUOI N ON N.MaNguoi=SV.MaNguoi
    FOR XML PATH('SinhVien'), ROOT('DanhSachSinhVien'), TYPE
);
SELECT @XmlSinhVien AS DuLieuXML;

-- XML 4: Truy van XML bang XQuery: dem so sinh vien trong tai lieu XML
SELECT @XmlSinhVien.value('count(/DanhSachSinhVien/SinhVien)', 'INT') AS SoLuongSinhVienTrongXML;

-- XML 5: Doc tung node SinhVien bang nodes() va value()
SELECT X.N.value('@MaSV','VARCHAR(10)') AS MaSV,
       X.N.value('(HoTen/text())[1]','NVARCHAR(150)') AS HoTen,
       X.N.value('(TrangThai/text())[1]','NVARCHAR(30)') AS TrangThai
FROM @XmlSinhVien.nodes('/DanhSachSinhVien/SinhVien') AS X(N);

-- XML 6: Tao XML thoi khoa bieu cua tung lop hoc phan
SELECT LHP.MaLHP AS [@MaLHP], HP.TenHP AS [TenHocPhan],
       (SELECT LH.ThuTrongTuan AS [Thu], LH.TietBatDau AS [TietBatDau],
               LH.TietKetThuc AS [TietKetThuc], PH.MaPhong AS [Phong]
        FROM dbo.LICHHOC LH
        JOIN dbo.PHONGHOC PH ON PH.MaPhong=LH.MaPhong
        WHERE LH.MaLHP=LHP.MaLHP
        FOR XML PATH('BuoiHoc'), TYPE) AS [LichHoc]
FROM dbo.LOPHOCPHAN LHP
JOIN dbo.HOCPHAN HP ON HP.MaHP=LHP.MaHP
FOR XML PATH('LopHocPhan'), ROOT('ThoiKhoaBieu'), TYPE;
GO

-- XML 7: Xuat XML tu dong theo cau truc bang bang FOR XML AUTO, ELEMENTS
SELECT Khoa.MaKhoa, Khoa.TenKhoa, HocPhan.MaHP, HocPhan.TenHP, HocPhan.SoTinChi
FROM dbo.KHOA AS Khoa
JOIN dbo.HOCPHAN AS HocPhan ON HocPhan.MaKhoa = Khoa.MaKhoa
ORDER BY Khoa.MaKhoa, HocPhan.MaHP
FOR XML AUTO, ELEMENTS, ROOT('DanhMucHocPhanTheoKhoa'), TYPE;

-- XML 8: Kiem tra ton tai va loc nhanh nut XML bang phuong thuc XQuery exist() va query()
DECLARE @XmlSV_Check XML = (
    SELECT SV.MaSV AS [@MaSV],
           CONCAT(N.Ho, N' ', COALESCE(N.TenDem + N' ', N''), N.Ten) AS [HoTen],
           SV.TrangThai AS [TrangThai]
    FROM dbo.SINHVIEN SV
    JOIN dbo.NGUOI N ON N.MaNguoi = SV.MaNguoi
    FOR XML PATH('SinhVien'), ROOT('DanhSachSinhVien'), TYPE
);

DECLARE @TrangThaiLoc NVARCHAR(30) = N'Đang học';

SELECT @XmlSV_Check.exist('/DanhSachSinhVien/SinhVien[@MaSV="SV001"]') AS TonTai_SV001,
       @XmlSV_Check.query('/DanhSachSinhVien/SinhVien[TrangThai = sql:variable("@TrangThaiLoc")]') AS DanhSachDangHocXML;

-- XML 9: Boc tach tai lieu XML thanh bang quan he bang OPENXML (chuan bi du lieu nhap diem)
DECLARE @XmlNhapDiem NVARCHAR(MAX) = N'
<BangDiem>
    <KetQua MaSV="SV005" MaLHP="LHP005" DiemCC="8.5" DiemGK="8.0" DiemCK="8.5" />
    <KetQua MaSV="SV006" MaLHP="LHP006" DiemCC="9.0" DiemGK="8.5" DiemCK="9.0" />
</BangDiem>';
DECLARE @DocHandle INT = NULL;

BEGIN TRY
    EXEC sp_xml_preparedocument @DocHandle OUTPUT, @XmlNhapDiem;

    SELECT *
    FROM OPENXML(@DocHandle, '/BangDiem/KetQua', 1)
    WITH (
        MaSV VARCHAR(10) '@MaSV',
        MaLHP VARCHAR(10) '@MaLHP',
        DiemChuyenCan DECIMAL(4,2) '@DiemCC',
        DiemGiuaKy DECIMAL(4,2) '@DiemGK',
        DiemCuoiKy DECIMAL(4,2) '@DiemCK'
    );

    IF @DocHandle IS NOT NULL EXEC sp_xml_removedocument @DocHandle;
END TRY
BEGIN CATCH
    IF @DocHandle IS NOT NULL EXEC sp_xml_removedocument @DocHandle;
    THROW;
END CATCH;

/* ============================ KIEM TRA ============================== */
SELECT N'COSO' AS TenBang,COUNT(*) AS SoDong FROM dbo.COSO
UNION ALL SELECT N'KHOA',COUNT(*) FROM dbo.KHOA
UNION ALL SELECT N'PHONG_CHUC_NANG',COUNT(*) FROM dbo.PHONG_CHUC_NANG
UNION ALL SELECT N'NGUOI',COUNT(*) FROM dbo.NGUOI
UNION ALL SELECT N'SINHVIEN',COUNT(*) FROM dbo.SINHVIEN
UNION ALL SELECT N'GIANGVIEN',COUNT(*) FROM dbo.GIANGVIEN
UNION ALL SELECT N'NHANVIEN',COUNT(*) FROM dbo.NHANVIEN
UNION ALL SELECT N'CHUCVU',COUNT(*) FROM dbo.CHUCVU
UNION ALL SELECT N'PHANCONG_CHUCVU',COUNT(*) FROM dbo.PHANCONG_CHUCVU
UNION ALL SELECT N'NGANH',COUNT(*) FROM dbo.NGANH
UNION ALL SELECT N'LOP_SINHVIEN',COUNT(*) FROM dbo.LOP_SINHVIEN
UNION ALL SELECT N'HOCPHAN',COUNT(*) FROM dbo.HOCPHAN
UNION ALL SELECT N'HOCKY',COUNT(*) FROM dbo.HOCKY
UNION ALL SELECT N'PHONGHOC',COUNT(*) FROM dbo.PHONGHOC
UNION ALL SELECT N'LOPHOCPHAN',COUNT(*) FROM dbo.LOPHOCPHAN
UNION ALL SELECT N'LICHHOC',COUNT(*) FROM dbo.LICHHOC
UNION ALL SELECT N'DANGKY',COUNT(*) FROM dbo.DANGKY;
GO
