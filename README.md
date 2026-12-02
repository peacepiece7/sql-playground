# SQL Playground

DBeaver에서 MariaDB에 접속해 JOIN과 CRUD를 연습합니다. 실무 업무 패턴에서 착안한 가상 데이터로 간단한 게시판부터 교육 신청, 시설·좌석 예약까지 진행합니다. `NULL` 처리는 각 문제의 조회 결과를 비교하며 익힙니다.

## 목차

- [MariaDB 시작과 DBeaver 접속](#mariadb-시작과-dbeaver-접속)
- [테이블 생성과 데이터 주입](#테이블-생성과-데이터-주입)
- [실습 방법](#실습-방법)
- [테이블과 약어](#테이블과-약어)
- [1. 게시판](#1-게시판)
- [2. 교육 신청](#2-교육-신청)
- [3. 시설과 좌석 예약](#3-시설과-좌석-예약)
- [학습 개요와 문제별 출처](SOURCES.md)
- [SQLD 복습 자료](#sqld-복습-자료)

## MariaDB 시작과 DBeaver 접속

`sql-playground`에서 실행합니다.

```sh
docker compose up -d --wait
```

DBeaver에서 **MariaDB** 연결을 만들고 아래 값을 입력합니다.

| 항목 | 값 |
| --- | --- |
| 호스트 | `127.0.0.1` |
| 포트 | `43317` |
| 데이터베이스 | `ssc_practice` |
| 사용자 | `learner` |
| 비밀번호 | `sql-practice` |

## 테이블 생성과 데이터 주입

Docker는 빈 볼륨으로 처음 시작할 때 아래 두 파일을 순서대로 실행합니다. 직접 주입하려면 DBeaver에서 `ssc_practice` 연결에 두 파일을 차례대로 열고 **Execute SQL Script**로 실행합니다. [DBeaver SQL 실행 문서](https://dbeaver.com/docs/dbeaver/SQL-Execution/)

1. [테이블 생성 SQL](db/00_schema.sql)로 기본키와 외래키가 있는 테이블 9개를 만듭니다.
2. [가상 데이터 주입 SQL](db/01_seed.sql)로 회원, 글, 신청, 예약 등을 넣습니다. 다시 실행하면 기본 데이터의 ID에 해당하는 행이 복원되고, 실습 중 추가한 다른 ID의 행은 유지됩니다.

`docker compose down`으로 내린 뒤 다시 시작해도 데이터는 볼륨에 남습니다. 테이블 생성 SQL은 `CREATE TABLE IF NOT EXISTS`라서, 스키마가 바뀐 버전을 받았다면 아래처럼 볼륨을 지우고 다시 시작해야 반영됩니다. 실습에서 추가한 행까지 전부 지우고 처음부터 시작하려면 `docker compose down -v`로 이 실습 DB의 볼륨을 삭제한 뒤 `docker compose up -d --wait`를 실행합니다.

## 실습 방법

각 장의 실습 SQL을 DBeaver에서 열고, 해당 번호 아래에 직접 쿼리를 작성합니다. 조회는 문장 단위로 실행하고 아래 기대 결과와 비교합니다. CRUD는 같은 탭에서 `START TRANSACTION`부터 `ROLLBACK`까지 순서대로 실행합니다. 스크립트를 한 번에 실행할 때는 SQL Processing의 **Commit type**을 **No commit**, **Error handling**을 **Stop + rollback**으로 설정하고, 결과 표를 보려면 **Fetch query results**를 켭니다. [DBeaver 스크립트 실행 설정](https://dbeaver.com/docs/dbeaver/SQL-Execution/)

문제를 푼 뒤에는 [예시 답안 SQL](scripts/answers.sql)에서 같은 번호의 쿼리를 비교할 수 있습니다. 아래 기대 결과는 가상 데이터를 처음 넣은 상태를 기준으로 합니다.

## 테이블과 약어

실무 프로젝트처럼 `tb_` 접두어와 약어로 이름을 붙였습니다. 삭제는 `del_yn`(`Y`/`N`)으로 표시하는 논리 삭제(soft delete)입니다.

| 테이블 | 의미 | 주요 컬럼 |
| --- | --- | --- |
| `tb_mbr` | 회원 | `mbr_id`, `mbr_nm` |
| `tb_bbs_ctgry` | 게시판 분류 | `ctgry_id`, `ctgry_nm` |
| `tb_bbs_pst` | 게시글 | `pst_id`, `ctgry_id`, `rgtr_id`, `pst_ttl`, `reg_dt`, `del_yn` |
| `tb_edu_crs` | 교육 과정 | `crs_id`, `crs_nm` |
| `tb_edu_crs_rnd` | 교육 과정 회차 | `rnd_id`, `crs_id`, `bgng_ymd`, `pscp_cnt` |
| `tb_edu_aply` | 교육 신청 | `aply_id`, `rnd_id`, `mbr_id`, `aply_stts_cd`, `scr` |
| `tb_fclt` | 시설 | `fclt_id`, `fclt_nm` |
| `tb_fclt_seat` | 시설 좌석 | `seat_id`, `fclt_id`, `seat_nm` |
| `tb_seat_rsvt` | 좌석 예약 | `rsvt_id`, `seat_id`, `mbr_id`, `bgng_dt`, `end_dt`, `rsvt_stts_cd` |

| 약어 | 뜻 | 약어 | 뜻 | 약어 | 뜻 |
| --- | --- | --- | --- | --- | --- |
| `tb` | 테이블 | `mbr` | 회원 | `bbs` | 게시판 |
| `ctgry` | 분류 | `pst` | 게시글 | `rgtr` | 등록자 |
| `ttl` | 제목 | `reg` | 등록 | `del` | 삭제 |
| `edu` | 교육 | `crs` | 과정 | `rnd` | 회차 |
| `aply` | 신청 | `stts` | 상태 | `scr` | 점수 |
| `pscp` | 정원 | `fclt` | 시설 | `rsvt` | 예약 |
| `bgng` | 시작 | `end` | 종료 | `nm` | 이름 |
| `id` | 식별자 | `cd` | 코드 | `cnt` | 수 |
| `dt` | 일시 | `ymd` | 일자 | `yn` | 여부(`Y`/`N`) |

## 1. 게시판

`tb_bbs_pst`는 등록자 `tb_mbr`와 분류 `tb_bbs_ctgry`에 연결됩니다. `ctgry_id`가 `NULL`이면 미분류, `del_yn`이 `Y`이면 논리 삭제된 글입니다.

[게시판 실습 SQL](scripts/01_board.sql)

| 번호 | 문제 | 기대 결과 |
| --- | --- | --- |
| 1-1 | 삭제되지 않았고 분류가 있는 글의 제목, 작성자, 분류를 `INNER JOIN`으로 조회하세요. 최신 글을 먼저 표시하세요. | 글 ID `5, 2, 1` |
| 1-2 | `LEFT JOIN`으로 분류 없는 글까지 포함하세요. 분류가 `NULL`이면 `COALESCE`로 `미분류`를 표시하세요. | 글 ID `5, 3, 2, 1`. 글 `3`의 분류는 `미분류` |
| 1-3 | 분류별로 삭제되지 않은 글 수를 구하세요. 글이 0건인 분류도 포함하세요. 삭제 조건을 `ON`에서 `WHERE`로 옮겨 결과를 비교하세요. | `공지 1`, `질문 2`, `자유 0`, `자료 0`. `WHERE`에 넣으면 `자유`와 `자료`가 빠짐 |
| 1-4 | 회원 `2`의 질문 글을 `INSERT`하고 생성된 ID로 조회하세요. 제목을 수정하고 `del_yn`을 `Y`로 바꿔 삭제되지 않은 글 조회에서 사라지는지 확인하세요. 이어서 `DELETE`로 행을 지우고 조회하세요. | 논리 삭제 직후 ID와 `del_yn = 'N'`으로 조회하면 `0건`, ID만으로 조회하면 `1건`. `DELETE` 뒤 ID 조회도 `0건` |

## 2. 교육 신청

`tb_edu_crs` 한 개에 `tb_edu_crs_rnd` 여러 회차가 있고, `tb_edu_aply`는 회원과 회차를 연결합니다. 취소된 신청은 유효 신청 수에서 제외합니다. 승인된 신청의 `scr`도 채점 전에는 `NULL`일 수 있습니다.

[교육 신청 실습 SQL](scripts/02_education.sql)

| 번호 | 문제 | 기대 결과 |
| --- | --- | --- |
| 2-1 | 회차 `101`의 승인 신청자 이름과 점수를 조회하세요. 점수가 없으면 `미채점`으로 표시하세요. | 회원 `1`은 `90`, 회원 `2`는 `미채점` |
| 2-2 | 과정명과 회차별 유효 신청 수, 승인 수, 잔여 인원을 조회하세요. 잔여 인원은 정원에서 승인 수를 뺀 값입니다. 신청이 없는 회차도 포함하세요. | `회차 → (신청, 승인, 잔여)`는 `101 → (3, 2, 0)`, `102 → (1, 0, 3)`, `201 → (2, 2, 0)`, `301 → (0, 0, 2)` |
| 2-3 | `GROUP BY`와 `HAVING`을 활용해 승인 인원이 정원보다 적은 회차만 조회하세요. | 회차 `102, 301` |
| 2-4 | 회원 `2`를 회차 `102`에 신청시키고 기본 상태를 조회하세요. 생성된 ID로 상태를 승인, 취소 순서로 바꾸고 각 상태를 조회하세요. 마지막에 `ROLLBACK`하고 해당 ID를 다시 조회하세요. | `PENDING → APPROVED → CANCELLED`. 롤백 뒤 해당 ID는 `0건` |

## 3. 시설과 좌석 예약

`tb_fclt`에 `tb_fclt_seat`이 있고 `tb_seat_rsvt`는 좌석과 예약자를 연결합니다. 예약이 끝나는 시각에 다른 예약을 시작할 수 있습니다. 취소된 예약은 좌석을 점유하지 않습니다.

[시설·좌석 예약 실습 SQL](scripts/03_reservations.sql)

| 번호 | 문제 | 기대 결과 |
| --- | --- | --- |
| 3-1 | `2025-03-12`에 시작한 확정 예약을 시설명, 좌석명, 예약자와 함께 조회하세요. 시작 시각 순으로 정렬하세요. | 예약 ID `1, 5, 2, 4, 6` |
| 3-2 | `2025-03-12 10:00`부터 `11:00`까지 예약 가능한 좌석을 `NOT EXISTS`로 구하세요. 시작·종료 시각이 맞닿는 좌석과 취소된 예약이 있는 좌석을 확인하세요. | `A-01`, `A-03`, `B-01` |
| 3-3 | 같은 시간대의 예약 가능 좌석 수를 시설별로 집계하세요. 좌석이 없는 시설도 `0`으로 표시하세요. | `시뮬레이션실 2`, `자율학습실 1`, `세미나실 0` |
| 3-4 | 같은 시간대에 회원 `5`가 `A-01`과 `A-02`를 예약하려고 합니다. `INSERT … SELECT`로 가능한 좌석만 등록하세요. 생성된 예약을 취소한 뒤 해당 좌석의 예약 가능 여부를 다시 조회하세요. | `A-01`만 `1건` 등록. 등록 직후 `A-01`은 예약 불가, 취소 직후 다시 예약 가능 |

## SQLD 복습 자료

- [테이블 준비](basic/0_테이블_준비.sql)
- [기본 함수, NULL, JOIN](basic/1_기본_함수.sql)
- [서브쿼리와 SQL 활용](basic/2_sql_활용.sql)
