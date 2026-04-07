# 설계 문서 (Architecture Design)

<!-- 이 템플릿은 Architect Agent가 시스템 구조를 설계할 때 작성합니다 -->
<!-- REQUIREMENTS.md 완성 이후, Executor Agent 개발 착수 전 작성 -->

## 프로젝트 정보
- **프로젝트**: {PROJECT_NAME}  <!-- 예: 이미지 일괄 다운로더 -->
- **프로젝트 번호**: {PROJECT_NUMBER}
- **버전**: v1.0
- **설계자**: Architect Agent
- **작성일**: {DATE}

---

## 기술 스택
- **언어**: Python 3.12
- **실행 환경**: Portable Python Bundle (Windows 10/11)
- **주요 라이브러리**:
  - {LIB_1} {VER_1} - {PURPOSE_1}  <!-- 예: requests 2.31.0 - HTTP 통신 -->
  - {LIB_2} {VER_2} - {PURPOSE_2}  <!-- 예: tqdm 4.66.0 - 진행률 표시 -->
  - {LIB_3} {VER_3} - {PURPOSE_3}
- **테스트 프레임워크**: pytest 7.x
- **배포 방식**: Portable Python 번들 + zip 패키징

---

## 시스템 구조

### 파일 구조
```
{PROJECT_DIR}/
├── src/
│   ├── main.py              # 진입점 - 인자 파싱 및 실행 흐름 제어
│   ├── {MODULE_1}.py        # {MODULE_1_DESC}
│   ├── {MODULE_2}.py        # {MODULE_2_DESC}
│   ├── {MODULE_3}.py        # {MODULE_3_DESC}
│   └── utils/
│       ├── logger.py        # 로깅 유틸리티 (한글 지원)
│       └── {UTIL_FILE}.py   # {UTIL_DESC}
├── tests/
│   ├── test_{MODULE_1}.py   # {MODULE_1} 단위 테스트
│   ├── test_{MODULE_2}.py   # {MODULE_2} 단위 테스트
│   └── test_integration.py  # 통합 테스트
├── logs/                    # 런타임 로그 저장 (자동 생성)
├── {OUTPUT_DIR}/            # {OUTPUT_DESC} (자동 생성)
├── 실행.bat                 # Windows 실행 스크립트
├── package.bat              # 패키징 스크립트
└── README_사용법.txt        # 한글 사용자 가이드
```

### 모듈 설계

#### main.py
- **역할**: 프로그램 진입점, CLI 인자 파싱, 전체 실행 흐름 조율
- **의존성**: {MAIN_DEPS}  <!-- 예: argparse, logger, downloader -->
- **주요 함수**:
  - `main()` - 프로그램 시작점
  - `parse_args()` - 명령줄 인자 파싱
  - `validate_input(args)` - 입력값 유효성 검증

#### {MODULE_1}.py
- **역할**: {MODULE_1_ROLE}  <!-- 모듈이 담당하는 책임 -->
- **의존성**: {MODULE_1_DEPS}
- **주요 클래스/함수**:
  - `{CLASS_1}` - {CLASS_1_DESC}
  - `{FUNC_1}(param)` - {FUNC_1_DESC}
  - `{FUNC_2}(param)` - {FUNC_2_DESC}
- **에러 처리**: {MODULE_1_ERROR_HANDLING}

#### {MODULE_2}.py
- **역할**: {MODULE_2_ROLE}
- **의존성**: {MODULE_2_DEPS}
- **주요 클래스/함수**:
  - `{CLASS_2}` - {CLASS_2_DESC}
  - `{FUNC_3}(param)` - {FUNC_3_DESC}
- **에러 처리**: {MODULE_2_ERROR_HANDLING}

#### utils/logger.py
- **역할**: 파일 및 콘솔 로깅 (UTF-8, 한글 지원)
- **의존성**: logging (표준 라이브러리)
- **주요 함수**:
  - `setup_logger(name)` - 로거 초기화
  - `log_error(msg, exc)` - 에러 로깅
- **로그 파일 위치**: `logs/app_YYYYMMDD.log`

---

## 데이터 흐름 (Data Flow)

```
사용자 입력
    │
    ▼
[main.py] 입력 파싱 및 유효성 검증
    │
    ├── 유효하지 않음 → 에러 메시지 출력 및 종료
    │
    ▼
[{MODULE_1}.py] {DATA_FLOW_STEP_1}
    │
    ▼
[{MODULE_2}.py] {DATA_FLOW_STEP_2}
    │
    ├── 처리 성공 → {SUCCESS_OUTPUT}
    │
    └── 처리 실패 → 에러 로깅 + 한글 메시지 출력
    │
    ▼
[결과] {FINAL_OUTPUT}
```

---

## 외부 의존성
| 라이브러리 | 버전 | 용도 | Portable Python 호환 | 설치 방법 |
|-----------|------|------|-------------------|----------|
| {LIB_1} | {VER_1} | {PURPOSE_1} | 확인됨 / 미확인 | pip install {LIB_1} |
| {LIB_2} | {VER_2} | {PURPOSE_2} | 확인됨 / 미확인 | pip install {LIB_2} |
| {LIB_3} | {VER_3} | {PURPOSE_3} | 확인됨 / 미확인 | pip install {LIB_3} |

<!-- Portable Python 호환 판단:
- 확인됨: 테스트 완료, 정상 동작
- 미확인: 이론상 가능하나 실제 테스트 필요 -->

---

## 에러 처리 전략

### 에러 분류 및 처리 방침
| 에러 유형 | 예시 | 처리 방법 | 사용자 메시지 |
|----------|------|----------|-------------|
| 입력 오류 | 잘못된 파라미터 | 즉시 종료 | "[오류] 올바른 {INPUT} 형식이 아닙니다" |
| 네트워크 오류 | 연결 실패, 타임아웃 | {RETRY_COUNT}회 재시도 후 기록 | "[오류] 연결에 실패했습니다. 인터넷을 확인하세요" |
| 파일 시스템 오류 | 권한 없음, 디스크 꽉 참 | 즉시 종료 | "[오류] 파일을 저장할 수 없습니다. 권한과 디스크 공간을 확인하세요" |
| 예상치 못한 오류 | 기타 예외 | 로그 기록 후 안전 종료 | "[오류] 예상치 못한 문제가 발생했습니다. logs 폴더의 로그를 확인하세요" |

### 로깅 전략
- **로그 레벨**: DEBUG (개발) / INFO (운영)
- **로그 위치**: `logs/app_YYYYMMDD.log`
- **인코딩**: UTF-8
- **로테이션**: 날짜별 파일 분리, 30일 보관

---

## 보안 고려사항
- **입력 검증**: {INPUT_VALIDATION}  <!-- 예: URL 형식 검증, 경로 traversal 방지 -->
- **민감 정보**: {SENSITIVE_DATA}  <!-- 예: API 키 환경변수 처리, 하드코딩 금지 -->
- **파일 시스템**: {FILE_SECURITY}  <!-- 예: 다운로드 경로를 지정 폴더로 제한 -->
- **네트워크**: {NETWORK_SECURITY}  <!-- 예: HTTPS 강제, robots.txt 준수 -->
- **추가 사항**: {ADDITIONAL_SECURITY}

---

## 패키징 설계

### 실행.bat 구조
```batch
@echo off
chcp 65001 > nul
cd /d "%~dp0"
python\python.exe src\main.py %*
if errorlevel 1 (
    echo [오류] 프로그램 실행 중 문제가 발생했습니다.
    pause
)
```

### package.bat 처리 순서
```
1. src/ 폴더의 .py 파일을 .pyc로 컴파일
2. .py 소스 파일 제거 (소스 보호)
3. Portable Python 런타임 복사
4. 필요 라이브러리 설치
5. 불필요한 파일 제거 (테스트 파일, __pycache__ 등)
6. zip으로 압축
7. 최종 크기 출력
```

---

## 테스트 전략 개요
<!-- 상세 내용은 TEST_PLAN.md 참조 -->
- **단위 테스트**: 각 모듈 핵심 함수 개별 테스트
- **통합 테스트**: 전체 흐름 End-to-End 테스트
- **패키징 테스트**: 실제 배포 zip 기준으로 실행 검증
- **한글 경로 테스트**: `C:\테스트 폴더\` 등 특수 경로에서 실행 확인

---

## 변경 이력
| 버전 | 날짜 | 변경 내용 | 작성자 |
|------|------|----------|--------|
| v1.0 | {DATE} | 최초 작성 | Architect Agent |

---
*작성자: Architect Agent | 승인: {APPROVER}*
