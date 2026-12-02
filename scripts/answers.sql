USE ssc_practice;

-- 1-1. 분류가 있는 활성 글
SELECT p.pst_id, p.pst_ttl, m.mbr_nm, c.ctgry_nm
FROM tb_bbs_pst AS p
INNER JOIN tb_mbr AS m ON m.mbr_id = p.rgtr_id
INNER JOIN tb_bbs_ctgry AS c ON c.ctgry_id = p.ctgry_id
WHERE p.del_yn = 'N'
ORDER BY p.reg_dt DESC, p.pst_id DESC;

-- 1-2. 미분류 글 포함
SELECT p.pst_id, p.pst_ttl, m.mbr_nm,
       COALESCE(c.ctgry_nm, '미분류') AS ctgry_nm
FROM tb_bbs_pst AS p
JOIN tb_mbr AS m ON m.mbr_id = p.rgtr_id
LEFT JOIN tb_bbs_ctgry AS c ON c.ctgry_id = p.ctgry_id
WHERE p.del_yn = 'N'
ORDER BY p.reg_dt DESC, p.pst_id DESC;

-- 1-3. COUNT(p.pst_id)는 NULL인 조인 결과를 세지 않습니다.
SELECT c.ctgry_nm, COUNT(p.pst_id) AS pst_cnt
FROM tb_bbs_ctgry AS c
LEFT JOIN tb_bbs_pst AS p
    ON p.ctgry_id = c.ctgry_id AND p.del_yn = 'N'
GROUP BY c.ctgry_id, c.ctgry_nm
ORDER BY c.ctgry_id;

-- 자유 분류는 삭제된 글과 매칭된 뒤 WHERE에서 걸러집니다.
-- 글이 없는 자료 분류는 p.del_yn이 NULL이라 = 'N' 조건도 통과하지 못해 같이 빠집니다.
SELECT c.ctgry_nm, COUNT(p.pst_id) AS pst_cnt
FROM tb_bbs_ctgry AS c
LEFT JOIN tb_bbs_pst AS p ON p.ctgry_id = c.ctgry_id
WHERE p.del_yn = 'N'
GROUP BY c.ctgry_id, c.ctgry_nm
ORDER BY c.ctgry_id;

-- 1-4. 게시글 CRUD
START TRANSACTION;

INSERT INTO tb_bbs_pst (ctgry_id, rgtr_id, pst_ttl)
VALUES (2, 2, '실습 질문');
SET @practice_pst_id = LAST_INSERT_ID();

SELECT pst_id, pst_ttl, del_yn FROM tb_bbs_pst WHERE pst_id = @practice_pst_id;

UPDATE tb_bbs_pst SET pst_ttl = '수정한 실습 질문' WHERE pst_id = @practice_pst_id;
SELECT pst_id, pst_ttl FROM tb_bbs_pst WHERE pst_id = @practice_pst_id;

UPDATE tb_bbs_pst SET del_yn = 'Y' WHERE pst_id = @practice_pst_id;
SELECT pst_id, pst_ttl FROM tb_bbs_pst WHERE pst_id = @practice_pst_id AND del_yn = 'N';
SELECT pst_id, pst_ttl, del_yn FROM tb_bbs_pst WHERE pst_id = @practice_pst_id;

DELETE FROM tb_bbs_pst WHERE pst_id = @practice_pst_id;
SELECT pst_id FROM tb_bbs_pst WHERE pst_id = @practice_pst_id;

ROLLBACK;

-- 2-1. 승인 신청자와 점수
SELECT m.mbr_id, m.mbr_nm, COALESCE(CAST(a.scr AS CHAR), '미채점') AS scr_label
FROM tb_edu_aply AS a
JOIN tb_mbr AS m ON m.mbr_id = a.mbr_id
WHERE a.rnd_id = 101 AND a.aply_stts_cd = 'APPROVED'
ORDER BY m.mbr_id;

-- 2-2. 취소 신청은 조인에서 제외하고 승인 건만 조건부로 셉니다.
SELECT r.rnd_id, c.crs_nm,
       COUNT(a.aply_id) AS aply_cnt,
       COUNT(CASE WHEN a.aply_stts_cd = 'APPROVED' THEN 1 END) AS aprv_cnt,
       CAST(r.pscp_cnt AS SIGNED) - COUNT(CASE WHEN a.aply_stts_cd = 'APPROVED' THEN 1 END) AS rmn_cnt
FROM tb_edu_crs_rnd AS r
JOIN tb_edu_crs AS c ON c.crs_id = r.crs_id
LEFT JOIN tb_edu_aply AS a
    ON a.rnd_id = r.rnd_id AND a.aply_stts_cd <> 'CANCELLED'
GROUP BY r.rnd_id, c.crs_nm, r.pscp_cnt
ORDER BY r.rnd_id;

-- 2-3. 승인 건수와 정원 비교
SELECT r.rnd_id, COUNT(a.aply_id) AS aprv_cnt, r.pscp_cnt
FROM tb_edu_crs_rnd AS r
LEFT JOIN tb_edu_aply AS a
    ON a.rnd_id = r.rnd_id AND a.aply_stts_cd = 'APPROVED'
GROUP BY r.rnd_id, r.pscp_cnt
HAVING COUNT(a.aply_id) < r.pscp_cnt
ORDER BY r.rnd_id;

-- 2-4. 신청 등록부터 취소까지
START TRANSACTION;

INSERT INTO tb_edu_aply (rnd_id, mbr_id) VALUES (102, 2);
SET @practice_aply_id = LAST_INSERT_ID();
SELECT aply_id, aply_stts_cd FROM tb_edu_aply WHERE aply_id = @practice_aply_id;

UPDATE tb_edu_aply SET aply_stts_cd = 'APPROVED' WHERE aply_id = @practice_aply_id;
SELECT aply_id, aply_stts_cd FROM tb_edu_aply WHERE aply_id = @practice_aply_id;

UPDATE tb_edu_aply SET aply_stts_cd = 'CANCELLED' WHERE aply_id = @practice_aply_id;
SELECT aply_id, aply_stts_cd FROM tb_edu_aply WHERE aply_id = @practice_aply_id;

ROLLBACK;
SELECT aply_id FROM tb_edu_aply WHERE aply_id = @practice_aply_id;

-- 3-1. 해당 날짜에 시작한 확정 예약
SELECT v.rsvt_id, f.fclt_nm, s.seat_nm, m.mbr_nm, v.bgng_dt, v.end_dt
FROM tb_seat_rsvt AS v
JOIN tb_fclt_seat AS s ON s.seat_id = v.seat_id
JOIN tb_fclt AS f ON f.fclt_id = s.fclt_id
JOIN tb_mbr AS m ON m.mbr_id = v.mbr_id
WHERE v.rsvt_stts_cd = 'CONFIRMED'
  AND v.bgng_dt >= '2025-03-12' AND v.bgng_dt < '2025-03-13'
ORDER BY v.bgng_dt, v.rsvt_id;

-- 3-2. 기존 시작 < 요청 종료이고 기존 종료 > 요청 시작일 때 겹칩니다.
SET @req_bgng_dt = '2025-03-12 10:00:00';
SET @req_end_dt = '2025-03-12 11:00:00';

SELECT s.seat_id, s.seat_nm
FROM tb_fclt_seat AS s
WHERE NOT EXISTS (
    SELECT 1 FROM tb_seat_rsvt AS v
    WHERE v.seat_id = s.seat_id AND v.rsvt_stts_cd = 'CONFIRMED'
      AND v.bgng_dt < @req_end_dt AND v.end_dt > @req_bgng_dt
)
ORDER BY s.seat_id;

-- 3-3. 예약 가능한 좌석만 조인하고, 시설은 모두 남깁니다.
SET @req_bgng_dt = '2025-03-12 10:00:00';
SET @req_end_dt = '2025-03-12 11:00:00';

SELECT f.fclt_nm, COUNT(s.seat_id) AS avl_seat_cnt
FROM tb_fclt AS f
LEFT JOIN tb_fclt_seat AS s
    ON s.fclt_id = f.fclt_id
   AND NOT EXISTS (
       SELECT 1 FROM tb_seat_rsvt AS v
       WHERE v.seat_id = s.seat_id AND v.rsvt_stts_cd = 'CONFIRMED'
         AND v.bgng_dt < @req_end_dt AND v.end_dt > @req_bgng_dt
   )
GROUP BY f.fclt_id, f.fclt_nm
ORDER BY f.fclt_id;

-- 3-4. 가용 좌석 등록, 조회, 취소
SET @req_bgng_dt = '2025-03-12 10:00:00';
SET @req_end_dt = '2025-03-12 11:00:00';

START TRANSACTION;

INSERT INTO tb_seat_rsvt (seat_id, mbr_id, bgng_dt, end_dt)
SELECT s.seat_id, 5, @req_bgng_dt, @req_end_dt
FROM tb_fclt_seat AS s
WHERE s.seat_id IN (11, 12)
  AND NOT EXISTS (
      SELECT 1 FROM tb_seat_rsvt AS v
      WHERE v.seat_id = s.seat_id AND v.rsvt_stts_cd = 'CONFIRMED'
        AND v.bgng_dt < @req_end_dt AND v.end_dt > @req_bgng_dt
  );

-- 이 예제는 두 후보 중 한 건만 넣는 초기 데이터를 사용합니다.
SET @practice_rsvt_id = IF(ROW_COUNT() = 1, LAST_INSERT_ID(), NULL);
SELECT rsvt_id, seat_id, rsvt_stts_cd
FROM tb_seat_rsvt WHERE rsvt_id = @practice_rsvt_id;

SELECT NOT EXISTS (
    SELECT 1 FROM tb_seat_rsvt
    WHERE seat_id = 11 AND rsvt_stts_cd = 'CONFIRMED'
      AND bgng_dt < @req_end_dt AND end_dt > @req_bgng_dt
) AS seat_avl_after_insert;

UPDATE tb_seat_rsvt SET rsvt_stts_cd = 'CANCELLED' WHERE rsvt_id = @practice_rsvt_id;

SELECT NOT EXISTS (
    SELECT 1 FROM tb_seat_rsvt
    WHERE seat_id = 11 AND rsvt_stts_cd = 'CONFIRMED'
      AND bgng_dt < @req_end_dt AND end_dt > @req_bgng_dt
) AS seat_avl_after_cancel;

ROLLBACK;
