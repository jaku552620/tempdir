# 폐쇄망 반입 번들 (2026-12-14 수집)

모두 공식 배포처(GitHub IBM / prestodb, Maven Central, PyPI)에서 받았습니다. 전체 약 700MB입니다.
공개 재배포가 가능한 파일은 이 repo에 그대로 커밋돼 있습니다. GitHub의 "Code → Download ZIP"으로 한 번에 받을 수 있어요.
- 100MB가 넘는 파일(cpd-cli, cpdctl Windows zip)은 `*.partNNN`으로 나눠 두었습니다. 받은 뒤 `join-parts.ps1`(Windows)나 `join-parts.sh`(Linux)를 실행하면 합치고 체크섬까지 검증합니다.
- **Oracle(ojdbc), Db2(jcc) JDBC는 라이선스 때문에 repo에 없습니다.** USB로 반입하거나, 접근이 되는 곳에서 `get-extras.ps1`로 받으세요.
- 파일 무결성은 `SHA256SUMS.md`로 확인하세요.

| 구분 | 파일 | 버전 | 출처 |
|---|---|---|---|
| DataStage/CPD CLI | `cli/cpdctl/cpdctl_linux_amd64.tar.gz`, `cpdctl_windows_amd64.zip` | v1.10.69 (2026-12-11) | github.com/IBM/cpdctl |
| CPD 관리 CLI | `cli/cpd-cli/cpd-cli-linux-EE-14.3.1.tgz` | v14.3.1.16 | github.com/IBM/cpd-cli |
| Presto CLI | `presto/presto-cli-0.300-executable.jar` | 0.300 | github.com/prestodb/presto |
| Presto JDBC (DBeaver용) | `presto/presto-jdbc-0.300.jar` | 0.300 | Maven Central |
| Oracle JDBC | `jdbc/ojdbc11-23.26.4.0.0.jar` | 23.26.4 | Maven Central |
| Db2 JDBC | `jdbc/jcc-12.1.5.0.jar` | 12.1.5.0 | Maven Central |
| SQL Server JDBC | `jdbc/mssql-jdbc-13.6.3.jre11.jar` | 13.6.3 (정식) | Maven Central |
| PostgreSQL JDBC | `jdbc/postgresql-42.7.15.jar` | 42.7.15 | Maven Central |
| MySQL JDBC | `jdbc/mysql-connector-j-26.10.0.jar` | 26.10.0 | Maven Central |
| Python 패키지 | `python/wheels-linux-py311/`, `python/wheels-win-py312/` | 각 85개 | PyPI |

Python 주요 패키지: `ibm-watsonx-data-integration 2.2.0`, `presto-python-client 0.8.4`, `pyiceberg 0.12.0`(pyarrow, pandas 포함), `ibm-cloud-sdk-core`, `sqlalchemy`, `jinja2`, `pyyaml`, `pandas`, `openpyxl`.
`kfp-server-api`, `strip-hints`는 PyPI에 wheel이 없어서 직접 빌드했습니다(`python/built-wheels/`, 순수 Python).

## 현장 설치

```bash
# Python (Linux, Python 3.11)
python3.11 -m venv .venv && . .venv/bin/activate
pip install --no-index --find-links python/wheels-linux-py311 -r python/requirements.txt

# cpdctl
tar xzf cli/cpdctl/cpdctl_linux_amd64.tar.gz && export CPDCTL_ENABLE_DSJOB=true

# Presto CLI (Java 17+ 필요)
java -jar presto/presto-cli-0.300-executable.jar --server https://<presto-host>:<port> --catalog <catalog>
```

Windows(Python 3.12)는 `python\wheels-win-py312`를 사용합니다. 이 PC에서 오프라인 설치와 import 테스트를 통과했습니다.

## 확인 필요
- 현장 단말의 OS와 Python 버전. wheel은 Linux x86_64 + Python 3.11, Windows + Python 3.12 기준입니다. 다르면 다시 받아야 합니다.
- cpdctl, cpd-cli 버전이 Software Hub 5.4와 맞는지. cpd-cli 최신 공개판은 14.3.x입니다.
- Presto 클라이언트 0.300과 watsonx.data Presto 엔진 버전의 호환성.
- 받지 않은 것: SAP JCo/NW RFC SDK(SAP 계정 필요), ibm-lh-client(IBM entitlement key 필요), Java 런타임, Git 설치본.
- Iceberg는 Presto로 조회하면 별도 jar가 필요 없습니다. Python에서 Iceberg REST 카탈로그를 직접 다룰 때만 pyiceberg를 씁니다.
