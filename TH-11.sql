CREATE DATABASE IF NOT EXISTS bong_da;
USE bong_da;

CREATE TABLE IF NOT EXISTS doi_bong (
    ma_doi_bong CHAR(15) PRIMARY KEY,
    ten_doi_bong VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS tt_thi_dau (
    ma_tran_dau INT NOT NULL,
    ngay_thi_dau DATE,
    ma_doi_bong CHAR(15) NOT NULL,
    so_ban_thang INT CHECK (so_ban_thang >= 0),
    so_ban_thua INT CHECK (so_ban_thua >= 0),
    diem INT CHECK (diem >= 0 AND diem <= 3),
    PRIMARY KEY (ma_tran_dau, ma_doi_bong),
    FOREIGN KEY (ma_doi_bong) REFERENCES doi_bong(ma_doi_bong)
);

INSERT INTO doi_bong (ma_doi_bong, ten_doi_bong) VALUES
('MU','Manchester United'),
('ARS','Arsenal'),
('LIV','Liverpool');

INSERT INTO tt_thi_dau (ma_tran_dau, ngay_thi_dau, ma_doi_bong, so_ban_thang, so_ban_thua) VALUES
(1,'2025-10-22','MU',3,1),
(1,'2025-10-22','ARS',1,3),
(2,'2025-10-30','MU',2,2),
(2,'2025-10-30','LIV',2,2),
(3,'2025-11-10','ARS',0,2),
(3,'2025-11-10','LIV',2,0);


DELIMITER $$
-- 5.1 Thêm đội bóng
CREATE PROCEDURE them_doi_bong(IN p_ma CHAR(15), IN p_ten VARCHAR(100))
BEGIN
    INSERT INTO doi_bong (ma_doi_bong, ten_doi_bong) VALUES (p_ma, p_ten);
END$$

-- 5.2 Cập nhật đội bóng
CREATE PROCEDURE cap_nhat_doi_bong(IN p_ma CHAR(15), IN p_ten VARCHAR(100))
BEGIN
    UPDATE doi_bong SET ten_doi_bong = p_ten WHERE ma_doi_bong = p_ma;
END$$

-- 5.3 Xóa đội bóng
CREATE PROCEDURE xoa_doi_bong(IN p_ma CHAR(15))
BEGIN
    DELETE FROM doi_bong WHERE ma_doi_bong = p_ma;
END$$

-- 5.4 Lấy đội bóng phân trang
CREATE PROCEDURE lay_doi_bong_phan_trang(IN p_page INT, IN p_limit INT)
BEGIN
    DECLARE v_offset INT;
    SET v_offset = (p_page - 1) * p_limit;
    SELECT * FROM doi_bong LIMIT v_offset, p_limit;
END$$

-- 5.5 Thêm thông tin thi đấu
CREATE PROCEDURE them_thi_dau(
    IN p_tran INT,
    IN p_ngay DATE,
    IN p_ma CHAR(15),
    IN p_thang INT,
    IN p_thua INT
)
BEGIN
    INSERT INTO tt_thi_dau(ma_tran_dau, ngay_thi_dau, ma_doi_bong, so_ban_thang, so_ban_thua, diem)
    VALUES (p_tran, p_ngay, p_ma, p_thang, p_thua, NULL);
END$$

-- 5.6 Cập nhật điểm
CREATE PROCEDURE cap_nhat_diem()
BEGIN
    UPDATE tt_thi_dau
    SET diem = CASE
        WHEN so_ban_thang > so_ban_thua THEN 3
        WHEN so_ban_thang = so_ban_thua THEN 1
        ELSE 0
    END;
END$$

-- 5.7 Lấy thông tin thi đấu theo mã trận
CREATE PROCEDURE lay_thi_dau_theo_tran(IN p_tran INT)
BEGIN
    SELECT * FROM tt_thi_dau WHERE ma_tran_dau = p_tran;
END$$

-- 5.8 Thống kê thành tích đội bóng
CREATE PROCEDURE thong_ke_doi_bong()
BEGIN
    SELECT ma_doi_bong,
        COUNT(*) AS so_tran,
        SUM(CASE WHEN so_ban_thang > so_ban_thua THEN 1 ELSE 0 END) AS so_tran_thang,
        SUM(CASE WHEN so_ban_thang < so_ban_thua THEN 1 ELSE 0 END) AS so_tran_thua,
        SUM(so_ban_thang) - SUM(so_ban_thua) AS hieu_so_ban,
        SUM(diem) AS tong_diem
    FROM tt_thi_dau
    GROUP BY ma_doi_bong;
END
$$ DELIMITER ;