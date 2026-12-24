-- watsonx.data 2.4 Presto (Java)에서 Iceberg DDL 제약을 직접 확인하는 SQL
-- 공개판 Presto 0.300에서 실행해 본 문장입니다. 기대 결과는 공개판 기준이므로 실환경 결과와 다르면 실환경 결과가 맞습니다.
-- 실행 전에 바꿀 것: 카탈로그 raw_iceberg, 스키마 zz_ddl, 버킷 경로
-- 한 문장씩 실행하세요. "오류가 정상"인 문장이 섞여 있습니다.

-- [0] 시험용 스키마. 경로는 버킷 아래에 스키마와 같은 이름으로 둡니다.
CREATE SCHEMA IF NOT EXISTS raw_iceberg.zz_ddl WITH (location = 's3a://버킷이름/zz_ddl/');

-- [1] 버전과 쓸 수 있는 테이블 속성. 결과를 저장해 두면 다른 답을 찾을 때 기준이 됩니다.
SELECT node_id, node_version, coordinator FROM system.runtime.nodes;
SELECT property_name, default_value, type FROM system.metadata.table_properties WHERE catalog_name = 'raw_iceberg' ORDER BY 1;

-- [2] 기본 테이블. 뒤 문장이 모두 이 테이블을 씁니다.
CREATE TABLE raw_iceberg.zz_ddl.t1 (
  btch_id varchar COMMENT '배치 ID',
  base_dt date,
  ord_no  integer NOT NULL,
  amt     decimal(10,2),
  memo    varchar(50)
) WITH (partitioning = ARRAY['base_dt']);
INSERT INTO raw_iceberg.zz_ddl.t1 VALUES ('b1', DATE '2026-12-24', 1, DECIMAL '1.50', 'a');

-- [3] 만들어진 모습. 볼 것: memo의 길이(50)가 사라졌는지, ord_no의 NOT NULL이 남았는지, 속성 기본값
SHOW CREATE TABLE raw_iceberg.zz_ddl.t1;

-- [4] NOT NULL이 실제로 막는지. 기대: 오류 (NULL value not allowed)
INSERT INTO raw_iceberg.zz_ddl.t1 VALUES ('b1', DATE '2026-12-24', NULL, DECIMAL '1.50', 'a');

-- [5] 컬럼 추가. 첫 문장은 성공, 둘째는 버전에 따라 다름, 셋째와 넷째는 오류가 정상
ALTER TABLE raw_iceberg.zz_ddl.t1 ADD COLUMN c_new varchar COMMENT '추가 컬럼';
ALTER TABLE raw_iceberg.zz_ddl.t1 ADD COLUMN c_mid varchar AFTER btch_id;
ALTER TABLE raw_iceberg.zz_ddl.t1 ADD COLUMN c_nn varchar NOT NULL;
ALTER TABLE raw_iceberg.zz_ddl.t1 ADD COLUMN c_def varchar DEFAULT 'x';

-- [6] 타입 넓히기. 앞의 둘은 성공, 뒤의 둘은 오류가 정상
ALTER TABLE raw_iceberg.zz_ddl.t1 ALTER COLUMN ord_no SET DATA TYPE bigint;
ALTER TABLE raw_iceberg.zz_ddl.t1 ALTER COLUMN amt SET DATA TYPE decimal(20,2);
ALTER TABLE raw_iceberg.zz_ddl.t1 ALTER COLUMN amt SET DATA TYPE decimal(20,4);
ALTER TABLE raw_iceberg.zz_ddl.t1 ALTER COLUMN ord_no SET DATA TYPE varchar;

-- [7] 파티션 컬럼 삭제와 파티션 변경. 둘 다 오류가 정상
ALTER TABLE raw_iceberg.zz_ddl.t1 DROP COLUMN base_dt;
ALTER TABLE raw_iceberg.zz_ddl.t1 SET PROPERTIES (partitioning = ARRAY['ord_no']);

-- [8] LIKE로 복사했을 때 저장 폴더. 볼 것: t1_copy의 location이 t1과 같은지 (같으면 위험)
CREATE TABLE raw_iceberg.zz_ddl.t1_copy (LIKE raw_iceberg.zz_ddl.t1 INCLUDING PROPERTIES);
SHOW CREATE TABLE raw_iceberg.zz_ddl.t1_copy;

-- [9] RENAME 뒤의 저장 폴더. 볼 것: t2_old의 location이 여전히 .../t2 인지
CREATE TABLE raw_iceberg.zz_ddl.t2 (id integer);
ALTER TABLE raw_iceberg.zz_ddl.t2 RENAME TO raw_iceberg.zz_ddl.t2_old;
SHOW CREATE TABLE raw_iceberg.zz_ddl.t2_old;

-- [10] 정리. DROP 뒤에 버킷에서 zz_ddl/ 아래 파일이 남았는지 봅니다 (IBM 문서: 남음).
DROP TABLE raw_iceberg.zz_ddl.t1_copy;
DROP TABLE raw_iceberg.zz_ddl.t1;
DROP TABLE raw_iceberg.zz_ddl.t2_old;
DROP SCHEMA raw_iceberg.zz_ddl;
