USE ssc_practice;

-- 가상 데이터. 같은 스크립트를 다시 실행하면 지정한 기본 행을 복원합니다.
START TRANSACTION;

INSERT INTO tb_mbr (mbr_id, mbr_nm) VALUES
    (1, '윤지우'), (2, '김서현'), (3, '이도윤'), (4, '박유진'), (5, '한소라')
ON DUPLICATE KEY UPDATE mbr_nm = VALUES(mbr_nm);

INSERT INTO tb_bbs_ctgry (ctgry_id, ctgry_nm) VALUES
    (1, '공지'), (2, '질문'), (3, '자유'), (4, '자료')
ON DUPLICATE KEY UPDATE ctgry_nm = VALUES(ctgry_nm);

INSERT INTO tb_bbs_pst (pst_id, ctgry_id, rgtr_id, pst_ttl, reg_dt, del_yn) VALUES
    (1, 1,    1, '강의 일정 안내', '2025-03-01 09:00:00', 'N'),
    (2, 2,    2, 'JOIN 연습 질문', '2025-03-02 10:00:00', 'N'),
    (3, NULL, 3, '분류 대기 중인 글', '2025-03-03 11:00:00', 'N'),
    (4, 2,    1, '지난 실습 질문', '2025-03-04 12:00:00', 'Y'),
    (5, 2,    4, 'SQL 실습 후기', '2025-03-05 14:00:00', 'N'),
    (6, 3,    5, '예전 게시글', '2025-03-06 14:00:00', 'Y')
ON DUPLICATE KEY UPDATE
    ctgry_id = VALUES(ctgry_id), rgtr_id = VALUES(rgtr_id),
    pst_ttl = VALUES(pst_ttl), reg_dt = VALUES(reg_dt), del_yn = VALUES(del_yn);

INSERT INTO tb_edu_crs (crs_id, crs_nm) VALUES
    (1, 'SQL 기초'), (2, '데이터 분석'), (3, '실무 자동화')
ON DUPLICATE KEY UPDATE crs_nm = VALUES(crs_nm);

INSERT INTO tb_edu_crs_rnd (rnd_id, crs_id, bgng_ymd, pscp_cnt) VALUES
    (101, 1, '2025-03-10', 2),
    (102, 1, '2025-03-17', 3),
    (201, 2, '2025-03-11', 2),
    (301, 3, '2025-03-20', 2)
ON DUPLICATE KEY UPDATE
    crs_id = VALUES(crs_id), bgng_ymd = VALUES(bgng_ymd), pscp_cnt = VALUES(pscp_cnt);

INSERT INTO tb_edu_aply (aply_id, rnd_id, mbr_id, aply_stts_cd, scr) VALUES
    (1, 101, 1, 'APPROVED', 90),
    (2, 101, 2, 'APPROVED', NULL),
    (3, 101, 3, 'PENDING', NULL),
    (4, 102, 4, 'PENDING', NULL),
    (5, 102, 5, 'CANCELLED', NULL),
    (6, 201, 3, 'APPROVED', 80),
    (7, 201, 1, 'APPROVED', 95)
ON DUPLICATE KEY UPDATE
    rnd_id = VALUES(rnd_id), mbr_id = VALUES(mbr_id),
    aply_stts_cd = VALUES(aply_stts_cd), scr = VALUES(scr);

INSERT INTO tb_fclt (fclt_id, fclt_nm) VALUES
    (1, '시뮬레이션실'), (2, '자율학습실'), (3, '세미나실')
ON DUPLICATE KEY UPDATE fclt_nm = VALUES(fclt_nm);

INSERT INTO tb_fclt_seat (seat_id, fclt_id, seat_nm) VALUES
    (11, 1, 'A-01'), (12, 1, 'A-02'), (13, 1, 'A-03'),
    (21, 2, 'B-01'), (22, 2, 'B-02')
ON DUPLICATE KEY UPDATE fclt_id = VALUES(fclt_id), seat_nm = VALUES(seat_nm);

INSERT INTO tb_seat_rsvt (rsvt_id, seat_id, mbr_id, bgng_dt, end_dt, rsvt_stts_cd) VALUES
    (1, 11, 1, '2025-03-12 09:00:00', '2025-03-12 10:00:00', 'CONFIRMED'),
    (2, 12, 2, '2025-03-12 10:30:00', '2025-03-12 11:30:00', 'CONFIRMED'),
    (3, 13, 3, '2025-03-12 10:15:00', '2025-03-12 10:45:00', 'CANCELLED'),
    (4, 21, 4, '2025-03-12 11:00:00', '2025-03-12 12:00:00', 'CONFIRMED'),
    (5, 22, 5, '2025-03-12 09:45:00', '2025-03-12 10:15:00', 'CONFIRMED'),
    (6, 11, 4, '2025-03-12 12:00:00', '2025-03-12 13:00:00', 'CONFIRMED')
ON DUPLICATE KEY UPDATE
    seat_id = VALUES(seat_id), mbr_id = VALUES(mbr_id),
    bgng_dt = VALUES(bgng_dt), end_dt = VALUES(end_dt), rsvt_stts_cd = VALUES(rsvt_stts_cd);

COMMIT;
