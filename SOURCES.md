# 학습 개요와 문제별 출처

## 개요

MariaDB에 가상 데이터를 넣고 DBeaver에서 SQL을 직접 작성한다. 게시판에서 `INNER JOIN`, `LEFT JOIN`, `NULL` 처리와 CRUD를 익힌 뒤, 교육 신청에서 회차별 집계와 상태 변경을 연습한다. 시설·좌석 예약에서는 여러 테이블을 연결하고 시간대 충돌을 검사한다. 실무 서비스에서 자주 쓰는 SQL 패턴을 참고해 문제를 구성했다.

문제와 기대 결과는 [README](README.md)에 있다. 실습 테이블과 값은 이 프로젝트에서 만들었으며, 기대 결과는 [테이블 생성 SQL](db/00_schema.sql)과 [가상 데이터 SQL](db/01_seed.sql)을 기준으로 계산한다. 각 문제의 번호는 [예시 답안 SQL](scripts/answers.sql)과 일치한다.

MariaDB 10.11.18에서 초기 데이터 재주입, 12문제의 기대 결과, CRUD 롤백을 확인했다.

## 기존 SQLD 연습 자료

`sql-playground`의 기존 자료는 커밋 `0f97cbc2420f407ece3dec26f9a782398196ed44`를 기준으로 확인했다.

- `person`, `job`, 조인 샘플의 데이터를 보며 값이 비어 있거나 상대 행이 없는 사례를 실습에 반영했다. [테이블 준비 SQL](basic/0_테이블_준비.sql)
- NULL 관련 함수, `GROUP BY`와 `HAVING`, `INNER JOIN`과 `LEFT JOIN` 예제에서 문제에 사용할 문법을 골랐다. [기본 함수 SQL](basic/1_기본_함수.sql)
- 서브쿼리 절의 `EXISTS` 예제를 시설·좌석 예약 문제의 `NOT EXISTS`와 연결했다. [SQL 활용 자료](basic/2_sql_활용.sql)

## 참고한 업무 패턴

실무 웹 서비스의 게시판, 교육 신청, 시설·좌석 예약 기능에서 자주 쓰는 SQL 패턴을 참고했다. 테이블 구조, 컬럼, 데이터는 모두 이 프로젝트에서 새로 만들었으며 원본 코드나 데이터는 포함하지 않는다.

- 게시판: 게시글 목록과 분류 조인, 삭제 여부 플래그를 이용한 논리 삭제
- 교육 신청: 신청 상세 조회, 회차별 신청 수와 승인 수 집계, 신청 등록
- 시설·좌석 예약: 좌석과 예약 목록 조회, 예약 시간 겹침 검사, 예약 등록

## 문제별 출처와 각색 내용

| 문제 | 참고한 패턴과 실습에서 정한 조건 |
| --- | --- |
| 1-1 | 게시글 목록 조회의 게시글과 분류 관계를 참고했다. `INNER JOIN`을 연습하도록 분류가 있는 글만 조회하는 조건을 정했다. |
| 1-2 | 게시글 목록 조회의 분류 `LEFT JOIN`에서 출발했다. `미분류` 표시는 기존 NULL 함수 예제를 적용한 실습 조건이다. |
| 1-3 | 기존 조인·집계 예제를 게시판에 적용했다. 삭제된 글만 있는 분류와 글이 전혀 없는 분류를 각각 만들어 `ON`과 `WHERE`의 차이를 확인한다. |
| 1-4 | 삭제 여부 플래그로 목록을 거르고 논리 삭제하는 방식을 참고했다. 실습의 `del_yn` 모델과 등록·수정·물리 삭제 순서는 별도로 설계했다. |
| 2-1 | 교육 신청 상세 조회를 참고했다. 승인자의 `미채점` 표시는 실습용 `COALESCE` 예제다. |
| 2-2 | 회차별 신청 수와 승인 수를 따로 계산하는 흐름을 참고했다. 유효 상태의 범위, 정원, 0건 회차를 위한 `LEFT JOIN`은 실습 조건이다. |
| 2-3 | 기존 `GROUP BY`와 `HAVING` 예제를 회차 정원에 적용했다. |
| 2-4 | 교육 신청 등록을 참고했다. 상태 이름과 등록·승인·취소·롤백 순서는 실습용으로 정했다. |
| 3-1 | 좌석과 예약 목록 조회를 참고했다. 시설·예약자를 포함하는 조인과 조회 날짜는 실습용으로 정했다. |
| 3-2 | 예약 시간 겹침 조건을 참고했다. 한 시간대의 빈 좌석을 `NOT EXISTS`로 고르고 취소 예약과 경계 시각을 확인한다. |
| 3-3 | 문제 3-2의 가용성 조건에 기존 `LEFT JOIN`과 `COUNT` 예제를 적용했다. 좌석이 없는 시설을 가상 데이터에 포함했다. |
| 3-4 | 예약 충돌 검사와 예약 등록을 참고했다. `INSERT … SELECT`로 후보를 거르는 방식과 취소 뒤 재조회는 실습용으로 설계했다. |

## 문법과 실행 환경 참고 문서

- 1-1~1-3, 2-1~2-3, 3-1, 3-3의 조인, NULL, 집계 기준. [MariaDB JOIN](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/joins/join-syntax) · [MariaDB NULL 처리](https://mariadb.com/docs/server/reference/data-types/null-values) · [MariaDB GROUP BY](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/group-by)
- 3-2~3-4의 상관 서브쿼리와 조건부 등록 기준. [MariaDB EXISTS](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/subqueries/subqueries-and-exists) · [MariaDB INSERT](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/inserting-loading-data/insert)
- 1-4, 2-4, 3-4의 트랜잭션 동작과 스크립트 실행 방식. [MariaDB START TRANSACTION](https://mariadb.com/docs/server/reference/sql-statements/transactions/start-transaction) · [DBeaver SQL 실행](https://dbeaver.com/docs/dbeaver/SQL-Execution/)
- MariaDB 컨테이너의 초기 설정과 준비 상태 확인. [MariaDB Docker 환경 변수](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables) · [MariaDB Docker healthcheck](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/using-healthcheck-sh)
