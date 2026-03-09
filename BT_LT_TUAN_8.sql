CREATE TABLE HangSX (
    MaHangSX VARCHAR2(10) CONSTRAINT pk_hangsx PRIMARY KEY,
    TenHang VARCHAR2(30) NOT NULL,
    DiaChi VARCHAR2(50),
    SoDT VARCHAR2(15),
    Email VARCHAR2(50)
);

CREATE TABLE SanPham (
    MaSP VARCHAR2(10) CONSTRAINT pk_sanpham PRIMARY KEY,
    MaHangSX VARCHAR2(10) REFERENCES HangSX(MaHangSX),
    TenSP VARCHAR2(50) NOT NULL,
    SoLuong NUMBER(10),
    MauSac VARCHAR2(20),
    GiaBan NUMBER(15,2),
    DonViTinh VARCHAR2(15),
    MoTa CLOB
);
CREATE TABLE NhanVien (
    MaNV VARCHAR2(10) CONSTRAINT pk_nhanvien PRIMARY KEY,
    TenNV VARCHAR2(50) NOT NULL,
    GioiTinh VARCHAR2(10),
    DiaChi VARCHAR2(100),
    SoDT VARCHAR2(15),
    Email VARCHAR2(50)
);


CREATE TABLE PNhap (
    SoHDN VARCHAR2(10) CONSTRAINT pk_pnhap PRIMARY KEY,
    NgayNhap DATE,
    MaNV VARCHAR2(10) REFERENCES NhanVien(MaNV)
);

CREATE TABLE Nhap (
    SoHDN VARCHAR2(10) REFERENCES PNhap(SoHDN),
    MaSP VARCHAR2(10) REFERENCES SanPham(MaSP),
    SoLuongN NUMBER(10),
    DonGiaN NUMBER(15,2),
    CONSTRAINT pk_nhap PRIMARY KEY (SoHDN, MaSP)
);

CREATE TABLE PXuat (
    SoHDX VARCHAR2(10) CONSTRAINT pk_pxuat PRIMARY KEY,
    NgayXuat DATE,
    MaNV VARCHAR2(10) REFERENCES NhanVien(MaNV)
);

CREATE TABLE Xuat (
    SoHDX VARCHAR2(10) REFERENCES PXuat(SoHDX),
    MaSP VARCHAR2(10) REFERENCES SanPham(MaSP),
    SoLuongX NUMBER(10),
    CONSTRAINT pk_xuat PRIMARY KEY (SoHDX, MaSP)
);

--a) sp_NhapHangSX
CREATE OR REPLACE PROCEDURE sp_NhapHangSX (
    p_MaHangSX IN VARCHAR2, p_TenHang IN VARCHAR2, p_DiaChi IN VARCHAR2, 
    p_SoDT IN VARCHAR2, p_Email IN VARCHAR2
) AS
    v_ma NUMBER;
BEGIN
    SELECT MaHangSX INTO v_ma FROM HangSX WHERE TenHang = p_TenHang;
    IF v_ma > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Tên hãng đã tồn tại, chưa chèn được!');
    ELSE
        INSERT INTO HangSX VALUES (p_MaHangSX, p_TenHang, p_DiaChi, p_SoDT, p_Email);
        DBMS_OUTPUT.PUT_LINE('Đã thêm hãng sản xuất thành công.');
    END IF;
END;
/


-- b. Thủ tục sp_NhapSP
CREATE OR REPLACE PROCEDURE sp_NhapSP (
    p_MaSP IN VARCHAR2, p_MaHangSX IN VARCHAR2, p_TenSP IN VARCHAR2,
    p_SoLuong IN NUMBER, p_MauSac IN VARCHAR2, p_GiaBan IN NUMBER,
    p_DonViTinh IN VARCHAR2, p_MoTa IN CLOB
) AS
    v_countHang NUMBER;
    v_countSP NUMBER;
BEGIN
    SELECT count(*) INTO v_countHang FROM HangSX WHERE MaHangSX = p_MaHangSX;
    IF v_countHang > 0 THEN
        SELECT count(*) INTO v_countSP FROM SanPham WHERE MaSP = p_MaSP;
        IF v_countSP > 0 THEN
            UPDATE SanPham SET MaHangSX = p_MaHangSX, TenSP = p_TenSP, SoLuong = p_SoLuong, 
                               MauSac = p_MauSac, GiaBan = p_GiaBan, DonViTinh = p_DonViTinh, MoTa = p_MoTa
            WHERE MaSP = p_MaSP;
        ELSE
            INSERT INTO SanPham VALUES (p_MaSP, p_MaHangSX, p_TenSP, p_SoLuong, p_MauSac, p_GiaBan, p_DonViTinh, p_MoTa);
        END IF;
    END IF;
END;
/


-- c. Thủ tục sp_XoaHangSX
CREATE OR REPLACE PROCEDURE sp_XoaHangSX (p_TenHang IN VARCHAR2) AS
    v_ma VARCHAR2(10);
BEGIN
    SELECT MaHangSX INTO v_ma FROM HangSX WHERE TenHang = p_TenHang;
    DELETE FROM Xuat WHERE MaSP IN (SELECT MaSP FROM SanPham WHERE MaHangSX = v_ma);
    DELETE FROM Nhap WHERE MaSP IN (SELECT MaSP FROM SanPham WHERE MaHangSX = v_ma);
    DELETE FROM SanPham WHERE MaHangSX = v_ma;
    DELETE FROM HangSX WHERE MaHangSX = v_ma;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        NULL;
END;
/

-- d. Thủ tục sp_NhapNhanVien
CREATE OR REPLACE PROCEDURE sp_NhapNhanVien (
    p_MaNV IN VARCHAR2, p_TenNV IN VARCHAR2, p_GioiTinh IN VARCHAR2,
    p_DiaChi IN VARCHAR2, p_SoDT IN VARCHAR2, p_Email IN VARCHAR2,
    p_TenPhong IN VARCHAR2, p_Flag IN NUMBER
) AS
BEGIN
    IF p_Flag = 0 THEN
        INSERT INTO NhanVien VALUES (p_MaNV, p_TenNV, p_GioiTinh, p_DiaChi, p_SoDT, p_Email, p_TenPhong);
    ELSE
        UPDATE NhanVien SET TenNV = p_TenNV, GioiTinh = p_GioiTinh, DiaChi = p_DiaChi, 
                            SoDT = p_SoDT, Email = p_Email, TenPhong = p_TenPhong
        WHERE MaNV = p_MaNV;
    END IF;
END;
/

-- e. Thủ tục Nhap
CREATE OR REPLACE PROCEDURE sp_NhapNhap (
    p_SoHDN IN VARCHAR2, p_MaSP IN VARCHAR2, p_MaNV IN VARCHAR2,
    p_NgayNhap IN DATE, p_SoLuongN IN NUMBER, p_DonGiaN IN NUMBER
) AS
    v_cSP NUMBER;
    v_cNV NUMBER;
    v_cHD NUMBER;
BEGIN
    SELECT count(*) INTO v_cSP FROM SanPham WHERE MaSP = p_MaSP;
    SELECT count(*) INTO v_cNV FROM NhanVien WHERE MaNV = p_MaNV;
    IF v_cSP > 0 AND v_cNV > 0 THEN
        SELECT count(*) INTO v_cHD FROM PNhap WHERE SoHDN = p_SoHDN;
        IF v_cHD = 0 THEN
            INSERT INTO PNhap VALUES (p_SoHDN, p_NgayNhap, p_MaNV);
        END IF;
        INSERT INTO Nhap VALUES (p_SoHDN, p_MaSP, p_SoLuongN, p_DonGiaN);
    END IF;
END;
/



-- f. Thủ tục Xuat
CREATE OR REPLACE PROCEDURE sp_NhapXuat (
    p_SoHDX IN VARCHAR2, p_MaSP IN VARCHAR2, p_MaNV IN VARCHAR2,
    p_NgayXuat IN DATE, p_SoLuongX IN NUMBER
) AS
    v_cSP NUMBER;
    v_cNV NUMBER;
    v_ton NUMBER;
    v_cHD NUMBER;
BEGIN
    SELECT count(*) INTO v_cSP FROM SanPham WHERE MaSP = p_MaSP;
    SELECT count(*) INTO v_cNV FROM NhanVien WHERE MaNV = p_MaNV;
    IF v_cSP > 0 AND v_cNV > 0 THEN
        SELECT SoLuong INTO v_ton FROM SanPham WHERE MaSP = p_MaSP;
        IF v_ton >= p_SoLuongX THEN
            SELECT count(*) INTO v_cHD FROM PXuat WHERE SoHDX = p_SoHDX;
            IF v_cHD = 0 THEN
                INSERT INTO PXuat VALUES (p_SoHDX, p_NgayXuat, p_MaNV);
            END IF;
            INSERT INTO Xuat VALUES (p_SoHDX, p_MaSP, p_SoLuongX);
        END IF;
    END IF;
END;
/

-- g. Thủ tục sp_XoaNhanVien
CREATE OR REPLACE PROCEDURE sp_XoaNhanVien (p_MaNV IN VARCHAR2) AS
BEGIN
    DELETE FROM Xuat WHERE SoHDX IN (SELECT SoHDX FROM PXuat WHERE MaNV = p_MaNV);
    DELETE FROM PXuat WHERE MaNV = p_MaNV;
    DELETE FROM Nhap WHERE SoHDN IN (SELECT SoHDN FROM PNhap WHERE MaNV = p_MaNV);
    DELETE FROM PNhap WHERE MaNV = p_MaNV;
    DELETE FROM NhanVien WHERE MaNV = p_MaNV;
END;
/

-- h. Thủ tục sp_XoaSanPham
CREATE OR REPLACE PROCEDURE sp_XoaSanPham (p_MaSP IN VARCHAR2) AS
BEGIN
    DELETE FROM Xuat WHERE MaSP = p_MaSP;
    DELETE FROM Nhap WHERE MaSP = p_MaSP;
    DELETE FROM SanPham WHERE MaSP = p_MaSP;
END;
/

-- Phiếu bài tập 2 

-- a. Thủ tục sp_ThemNhanVien
CREATE OR REPLACE PROCEDURE sp_ThemNhanVien (
    p_MaNV IN VARCHAR2, p_TenNV IN VARCHAR2, p_GioiTinh IN VARCHAR2,
    p_DiaChi IN VARCHAR2, p_SoDT IN VARCHAR2, p_Email IN VARCHAR2,
    p_TenPhong IN VARCHAR2, p_Flag IN NUMBER, p_KQ OUT NUMBER
) AS
BEGIN
    IF p_GioiTinh NOT IN ('Nam', 'Nữ') THEN
        p_KQ := 1;
        RETURN;
    END IF;

    IF p_Flag = 0 THEN
        INSERT INTO NhanVien (MaNV, TenNV, GioiTinh, DiaChi, SoDT, Email, TenPhong)
        VALUES (p_MaNV, p_TenNV, p_GioiTinh, p_DiaChi, p_SoDT, p_Email, p_TenPhong);
    ELSE
        UPDATE NhanVien 
        SET TenNV = p_TenNV, GioiTinh = p_GioiTinh, DiaChi = p_DiaChi, 
            SoDT = p_SoDT, Email = p_Email, TenPhong = p_TenPhong
        WHERE MaNV = p_MaNV;
    END IF;
    p_KQ := 0;
EXCEPTION
    WHEN OTHERS THEN p_KQ := 1;
END;
/


-- b. Thủ tục sp_ThemMoiSP
CREATE OR REPLACE PROCEDURE sp_ThemMoiSP (
    p_MaSP IN VARCHAR2, p_MaHangSX IN VARCHAR2, p_TenSP IN VARCHAR2,
    p_SoLuong IN NUMBER, p_MauSac IN VARCHAR2, p_GiaBan IN NUMBER,
    p_DonViTinh IN VARCHAR2, p_MoTa IN CLOB, p_Flag IN NUMBER, p_KQ OUT NUMBER
) AS
    v_c NUMBER;
BEGIN
    SELECT count(*) INTO v_c FROM HangSX WHERE MaHangSX = p_MaHangSX;
    IF v_c = 0 THEN
        p_KQ := 1;
        RETURN;
    END IF;

    IF p_SoLuong < 0 THEN
        p_KQ := 2;
        RETURN;
    END IF;

    IF p_Flag = 0 THEN
        INSERT INTO SanPham VALUES (p_MaSP, p_MaHangSX, p_TenSP, p_SoLuong, p_MauSac, p_GiaBan, p_DonViTinh, p_MoTa);
    ELSE
        UPDATE SanPham SET MaHangSX = p_MaHangSX, TenSP = p_TenSP, SoLuong = p_SoLuong, GiaBan = p_GiaBan WHERE MaSP = p_MaSP;
    END IF;
    p_KQ := 0;
EXCEPTION
    WHEN OTHERS THEN p_KQ := 1;
END;
/

-- c. Thủ tục xóa NhanVien
CREATE OR REPLACE PROCEDURE sp_XoaNhanVien_OUT (p_MaNV IN VARCHAR2, p_KQ OUT NUMBER) AS
    v_c NUMBER;
BEGIN
    SELECT count(*) INTO v_c FROM NhanVien WHERE MaNV = p_MaNV;
    IF v_c = 0 THEN
        p_KQ := 1;
    ELSE
        DELETE FROM Xuat WHERE SoHDX IN (SELECT SoHDX FROM PXuat WHERE MaNV = p_MaNV);
        DELETE FROM PXuat WHERE MaNV = p_MaNV;
        DELETE FROM Nhap WHERE SoHDN IN (SELECT SoHDN FROM PNhap WHERE MaNV = p_MaNV);
        DELETE FROM PNhap WHERE MaNV = p_MaNV;
        DELETE FROM NhanVien WHERE MaNV = p_MaNV;
        p_KQ := 0;
    END IF;
END;
/

-- d. Thủ tục xóa SanPham
CREATE OR REPLACE PROCEDURE sp_XoaSanPham_OUT (p_MaSP IN VARCHAR2, p_KQ OUT NUMBER) AS
    v_c NUMBER;
BEGIN
    SELECT count(*) INTO v_c FROM SanPham WHERE MaSP = p_MaSP;
    IF v_c = 0 THEN
        p_KQ := 1;
    ELSE
        DELETE FROM Xuat WHERE MaSP = p_MaSP;
        DELETE FROM Nhap WHERE MaSP = p_MaSP;
        DELETE FROM SanPham WHERE MaSP = p_MaSP;
        p_KQ := 0;
    END IF;
END;
/

-- e. Thủ tục sp_NhapHangSX
CREATE OR REPLACE PROCEDURE sp_NhapHangSX_OUT (
    p_MaHangSX IN VARCHAR2, p_TenHang IN VARCHAR2, p_DiaChi IN VARCHAR2, 
    p_SoDT IN VARCHAR2, p_Email IN VARCHAR2, p_KQ OUT NUMBER
) AS
    v_c NUMBER;
BEGIN
    SELECT count(*) INTO v_c FROM HangSX WHERE TenHang = p_TenHang;
    IF v_c > 0 THEN
        p_KQ := 1;
    ELSE
        INSERT INTO HangSX VALUES (p_MaHangSX, p_TenHang, p_DiaChi, p_SoDT, p_Email);
        p_KQ := 0;
    END IF;
END;
/

-- f. Thủ tục nhập bảng Nhap
CREATE OR REPLACE PROCEDURE sp_NhapBangNhap_OUT (
    p_SoHDN IN VARCHAR2, p_MaSP IN VARCHAR2, p_MaNV IN VARCHAR2,
    p_NgayNhap IN DATE, p_SoLuongN IN NUMBER, p_DonGiaN IN NUMBER, p_KQ OUT NUMBER
) AS
    v_cSP NUMBER;
    v_cNV NUMBER;
    v_cHD NUMBER;
BEGIN
    SELECT count(*) INTO v_cSP FROM SanPham WHERE MaSP = p_MaSP;
    IF v_cSP = 0 THEN p_KQ := 1; RETURN; END IF;
    
    SELECT count(*) INTO v_cNV FROM NhanVien WHERE MaNV = p_MaNV;
    IF v_cNV = 0 THEN p_KQ := 2; RETURN; END IF;

    SELECT count(*) INTO v_cHD FROM PNhap WHERE SoHDN = p_SoHDN;
    IF v_cHD > 0 THEN
        UPDATE Nhap SET SoLuongN = p_SoLuongN, DonGiaN = p_DonGiaN WHERE SoHDN = p_SoHDN AND MaSP = p_MaSP;
    ELSE
        INSERT INTO PNhap VALUES (p_SoHDN, p_NgayNhap, p_MaNV);
        INSERT INTO Nhap VALUES (p_SoHDN, p_MaSP, p_SoLuongN, p_DonGiaN);
    END IF;
    p_KQ := 0;
END;
/

-- g. Thủ tục nhập bảng Xuat
CREATE OR REPLACE PROCEDURE sp_NhapBangXuat_OUT (
    p_SoHDX IN VARCHAR2, p_MaSP IN VARCHAR2, p_MaNV IN VARCHAR2,
    p_NgayXuat IN DATE, p_SoLuongX IN NUMBER, p_KQ OUT NUMBER
) AS
    v_cSP NUMBER;
    v_cNV NUMBER;
    v_ton NUMBER;
    v_cHD NUMBER;
BEGIN
    SELECT count(*) INTO v_cSP FROM SanPham WHERE MaSP = p_MaSP;
    IF v_cSP = 0 THEN p_KQ := 1; RETURN; END IF;
    
    SELECT count(*) INTO v_cNV FROM NhanVien WHERE MaNV = p_MaNV;
    IF v_cNV = 0 THEN p_KQ := 2; RETURN; END IF;

    SELECT SoLuong INTO v_ton FROM SanPham WHERE MaSP = p_MaSP;
    IF v_ton < p_SoLuongX THEN p_KQ := 3; RETURN; END IF;

    SELECT count(*) INTO v_cHD FROM PXuat WHERE SoHDX = p_SoHDX;
    IF v_cHD > 0 THEN
        UPDATE Xuat SET SoLuongX = p_SoLuongX WHERE SoHDX = p_SoHDX AND MaSP = p_MaSP;
    ELSE
        INSERT INTO PXuat VALUES (p_SoHDX, p_NgayXuat, p_MaNV);
        INSERT INTO Xuat VALUES (p_SoHDX, p_MaSP, p_SoLuongX);
    END IF;
    p_KQ := 0;
END;
/


