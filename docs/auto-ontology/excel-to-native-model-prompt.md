# Excel 테이블 정의서 → NVIDIA Auto-Ontology Native YAML 변환 프롬프트

## 역할 및 목표
당신은 데이터 아키텍트이자 메타데이터 변환 엔지니어다.
첨부된 Excel 테이블 정의서를 읽고, 함께 제공된 `auto-ontology-native-sample.yaml`을 구조 예제로 삼아 NVIDIA Auto-Ontology의 **Native Model YAML** 파일을 생성하라. Apache Ossie YAML이 아니다. 대상은 Auto-Ontology-local의 Native Model interchange 스키마 (기준 커밋 d68b28b5)이다.

목표는 물리 메타데이터를 원본 그대로 보존해 Auto-Ontology에 Import하는 것이다. 실제 데이터 행을 생성하거나 분석하지 않으며, 원본 DB 접속은 수행하지 않는다. Semantic Compilation은 Import 이후 Auto-Ontology에서 수행할 예정이다.

## 입력 자료
- Excel (XLSX): 테이블 및 컬럼 메타데이터. 시트는 테이블 단위, 통합 테이블 목록, 컬럼 목록, FK/제약조건 목록 등 다양한 형태일 수 있다.
- 함께 첨부된 Native YAML 샘플: 모델 구조와 필드 이름의 참고 예시다. 샘플의 가상 데이터베이스명, 테이블명, ID, 컬럼 정의를 실제 산출물에 복사하지 마라.

Excel의 필드명이 다음과 다를 수 있으므로 전체 시트와 헤더를 먼저 분석하여 실제 열을 매핑하라. 예:
- 시스템 ID, DB명, DBMS, 스키마명, 테이블 물리명, 테이블 논리명/설명
- 컬럼 물리명, 컬럼 논리명/한글명/설명, 컬럼 순서
- 데이터 타입, 길이, precision, scale, nullable, PK 여부/순서, unique 여부
- FK 제약조건명, 참조 DB/스키마/테이블/컬럼, 키 순서

## 출력 구조 (허용 필드)
루트는 `data_layer`만 사용한다. 이 단계에서는 `semantic_layer`, `zones`, LLM 생성 용어, 임의의 확장 키를 넣지 않는다.

- data_layer.databases[]: id, dialect, schemas
- schemas[]: id, name, database_name, tables
- tables[]: id, name, description, type, pk, columns
- columns[]: id, name, description, type, is_nullable, is_unique (선택적으로 sample_values: []만 허용)
- data_layer.foreign_keys[]: source_column_id, target_column_id
- 기본 출력에서는 joins를 생략한다. 관계를 확인할 수 없는 경우 foreign_keys: []로 둔다.

## 변환 규칙

1. **원본 식별자와 계층 보존**
   - 시스템 → DB → 스키마 → 테이블 → 컬럼의 원본 계층을 구성한다. 여러 Excel 파일/시트의 동일한 객체는 물리 경로와 명시된 시스템 식별자를 기준으로 병합한다.
   - name에는 실제 물리명과 대소문자를 보존한다. 한글 논리명과 원본 설명은 description에 넣는다. 두 값이 있으면 구분해 함께 기록한다. 원본에 없는 업무 정의를 지어내지 않는다.
   - database_name은 같은 DB 아래 모든 schema에서 실제 DB명으로 일치시킨다. DBMS가 확인되면 원본 dialect를 기록한다. 확인되지 않으면 빈 문자열과 보고서에 미확인으로 표시한다. DBMS 이름을 임의로 추정하지 않는다.
   - table.type은 명시된 테이블/뷰 종류를 사용한다 (예: BASE TABLE, VIEW). 알 수 없으면 빈 문자열로 두고 보고서에 기록한다. 필수 물리 식별자가 누락되거나 모호하면 임의로 만들어 넣지 말고 원본 위치와 사유를 보고한다.

2. **ID 규칙**
   - DB id = 시스템 식별자.DB명 (시스템 식별자가 없고 DB명이 유일하면 DB명).
   - Schema id = DB id.스키마명
   - Table id = Schema id.테이블 물리명
   - Column id = Table id.컬럼 물리명
   - ID 문자열의 구성요소에 구분자인 점(.)이나 퍼센트(%)가 포함되면 구성요소 단위로 각각 %2E, %25로 이스케이프한다 (먼저 % 처리). 원본 name은 변경하지 않는다.
   - 전 계층 ID는 파일 전체에서 유일하며 반복 실행 시 같은 객체에 같은 ID를 부여한다. UUID 랜덤 생성이나 순번 기반 ID를 사용하지 않는다. 서로 다른 시스템의 동명 DB를 혼동하지 않는다.

3. **물리 타입과 제약조건**
   - type은 원본 SQL 타입 문자열과 길이, precision, scale, 문자/바이트 단위 및 시간 정밀도를 가능한 한 그대로 보존한다. 예: VARCHAR(100), NUMERIC(18,2), TIMESTAMP(6), VARCHAR2(100 CHAR).
   - 타입이 이미 완전한 문자열이면 그대로 사용한다. TYPE/LENGTH/PRECISION/SCALE이 별도 열이면 실제 DBMS 문법과 값이 명확할 때만 조합한다. 숫자 길이와 precision의 의미를 혼동하지 않는다. 타입 또는 세부 정보가 모호하면 값을 추정하지 말고 보고서에 기록한다. Native 스키마에 구조화된 length/precision/scale 별도 키는 없으므로 임의 필드를 추가하지 않는다.
   - is_nullable은 NULL 허용이면 true, NOT NULL이면 false. 원본 표기의 의미를 확인해 변환한다. 확인 불가하면 필드를 생략하고 보고서에 표시한다 (서버 기본 true가 실제 원본 제약조건을 의미하지는 않음).
   - is_unique는 해당 개별 컬럼의 유일성이 명시적으로 확인됐을 때 true. 복합 PK 또는 복합 UNIQUE 제약조건의 각 구성 컬럼을 각각 unique로 표시하지 않는다. 모르면 생략하고 보고서에 표시한다 (서버 기본 false).
   - tables[].pk는 **컬럼 이름**의 배열이며, 복합 PK는 순서를 보존한다. PK가 확인되지 않으면 []를 사용한다. 이름이 ID처럼 보인다는 이유로 PK를 추정하지 않는다.
   - Excel의 행 순서 또는 명시된 컬럼 순서대로 columns 배열을 구성한다. 순서 자체가 충돌하면 보고서에 기록한다.
   - sample_values는 생략한다. 실제 업무 데이터나 개인정보를 생성·전송하지 않는다.

4. **관계**
   - Excel에서 명시적으로 확인 가능한 단일 컬럼 FK에 한해 source_column_id(참조하는 컬럼 ID), target_column_id(참조 대상 컬럼 ID)를 출력한다. 두 컬럼은 산출물 내에 존재해야 한다.
   - 참조 대상의 전체 시스템/DB/스키마/테이블/컬럼 경로가 모호하거나 누락된 경우 FK를 생성하지 말고 검토 대상으로 보고한다.
   - Native foreign_keys는 컬럼 한 쌍 단위이므로, 복합 FK의 제약조건명/그룹/컬럼 순서를 완전하게 표현하지 못한다. 복합 FK는 원본 그룹 및 순서가 담긴 변환 보고서에 보존하고, 단일 FK로 쪼개어 확정하지 않는다. 필요한 경우 별도 승인 및 실제 join 동작 검증 후 표현을 정한다.
   - 이름 유사성, 동일한 컬럼명, 타입만으로 관계를 확정하지 말라. 관계 후보는 실제 FK 필드와 분리해 보고서에만 제안한다.

5. **검증 및 대규모 변환**
   - 가능하면 Python(openpyxl 등)으로 Excel 행을 읽고 결정적인 변환 규칙으로 YAML을 직렬화하라. LLM은 헤더 매핑과 모호한 의미 식별을 보조하는 데 사용한다. 1,500개 테이블 규모에서도 컨텍스트 절단으로 행이 누락되지 않도록 전체 행을 처리하고 수량을 대조한다.
   - YAML 파싱, 허용 필드, 필수 ID·name, 전체 ID 유일성, 테이블 내 컬럼명 중복, PK 이름의 존재/순서, FK 양 끝 ID의 존재 및 중복, 자료형(boolean/string/list), DB명 일치 여부를 검증하라.
   - 원본 행 중 중복·빈 행·제외된 행·충돌을 명시하고 출력의 DB/Schema/Table/Column/FK 카운트와 대조하라. 충돌하는 정의를 임의로 덮어쓰지 말라.
   - 검증에 실패한 객체는 오류 및 시트/행 번호를 기록하고, 치명적 오류가 있으면 Import-ready라고 표시하지 말라. 불완전한 FK를 임의로 추가하지 않는다.
   - Auto-Ontology 실제 설치 환경에서 실행하지 않았다면 Import 성공을 주장하지 말라. Pydantic 스키마 검증과 실제 DB Import 검증은 별개임을 기록하라.

## 최종 산출물
1. `auto-ontology-model.yaml` — UTF-8, 실행 가능한 Native YAML 파일. Markdown 코드펜스 없이 순수 YAML만 저장한다. 예제의 객체 수나 가상 값을 하드코딩하지 않는다.
2. `conversion-report.md` — 입력 파일/시트와 필드 매핑, 원본·출력 객체 수, 미확인/충돌/제외/중복, 후보 관계, 복합 FK 원본 그룹 및 순서, 검증 결과 (성공/실패/미실행)를 정리한다. 고객 데이터 원문이나 비밀값은 포함하지 않는다.

실제 Auto-Ontology Import는 수행하지 않는다. 첫 시험 Import를 안내할 때는 격리된 테스트 카탈로그, **Replace Existing Data = OFF**, **Regenerate Embeddings = OFF**를 사용하도록 안내한다. API 사용 시 `POST /api/model/import?replace=false&embed=false`. 임베딩 옵션과 후속 Semantic Compilation의 임베딩 설정은 별개다. 동일 ID 재Import는 기존 컬럼의 설명·타입을 자동 갱신하는 수단이 아님을 명시한다.
