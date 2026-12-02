USE ssc_practice;

-- 회원
CREATE TABLE IF NOT EXISTS tb_mbr (
    mbr_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    mbr_nm VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 게시판 분류
CREATE TABLE IF NOT EXISTS tb_bbs_ctgry (
    ctgry_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ctgry_nm VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 게시글. del_yn = 'Y'이면 논리 삭제된 글
CREATE TABLE IF NOT EXISTS tb_bbs_pst (
    pst_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ctgry_id INT UNSIGNED NULL,
    rgtr_id INT UNSIGNED NOT NULL,
    pst_ttl VARCHAR(150) NOT NULL,
    reg_dt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    del_yn CHAR(1) NOT NULL DEFAULT 'N' CHECK (del_yn IN ('Y', 'N')),
    FOREIGN KEY (ctgry_id) REFERENCES tb_bbs_ctgry (ctgry_id),
    FOREIGN KEY (rgtr_id) REFERENCES tb_mbr (mbr_id)
) ENGINE=InnoDB;

-- 교육 과정
CREATE TABLE IF NOT EXISTS tb_edu_crs (
    crs_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    crs_nm VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 교육 과정 회차
CREATE TABLE IF NOT EXISTS tb_edu_crs_rnd (
    rnd_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    crs_id INT UNSIGNED NOT NULL,
    bgng_ymd DATE NOT NULL,
    pscp_cnt SMALLINT UNSIGNED NOT NULL,
    FOREIGN KEY (crs_id) REFERENCES tb_edu_crs (crs_id)
) ENGINE=InnoDB;

-- 교육 신청
CREATE TABLE IF NOT EXISTS tb_edu_aply (
    aply_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rnd_id INT UNSIGNED NOT NULL,
    mbr_id INT UNSIGNED NOT NULL,
    aply_stts_cd ENUM('PENDING', 'APPROVED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    scr TINYINT UNSIGNED NULL CHECK (scr <= 100),
    FOREIGN KEY (rnd_id) REFERENCES tb_edu_crs_rnd (rnd_id),
    FOREIGN KEY (mbr_id) REFERENCES tb_mbr (mbr_id)
) ENGINE=InnoDB;

-- 시설
CREATE TABLE IF NOT EXISTS tb_fclt (
    fclt_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    fclt_nm VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 시설 좌석
CREATE TABLE IF NOT EXISTS tb_fclt_seat (
    seat_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    fclt_id INT UNSIGNED NOT NULL,
    seat_nm VARCHAR(20) NOT NULL,
    FOREIGN KEY (fclt_id) REFERENCES tb_fclt (fclt_id)
) ENGINE=InnoDB;

-- 좌석 예약
CREATE TABLE IF NOT EXISTS tb_seat_rsvt (
    rsvt_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    seat_id INT UNSIGNED NOT NULL,
    mbr_id INT UNSIGNED NOT NULL,
    bgng_dt DATETIME NOT NULL,
    end_dt DATETIME NOT NULL,
    rsvt_stts_cd ENUM('CONFIRMED', 'CANCELLED') NOT NULL DEFAULT 'CONFIRMED',
    CHECK (end_dt > bgng_dt),
    FOREIGN KEY (seat_id) REFERENCES tb_fclt_seat (seat_id),
    FOREIGN KEY (mbr_id) REFERENCES tb_mbr (mbr_id)
) ENGINE=InnoDB;
