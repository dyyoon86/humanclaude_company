# 테스트 계획서 (Test Plan)

<!-- 이 템플릿은 QA Agent가 테스트를 계획하고 결과를 기록할 때 사용합니다 -->
<!-- 개발 완료 후 배포 전에 모든 항목을 완료해야 합니다 -->

## 프로젝트 정보
- **프로젝트**: {PROJECT_NAME}
- **프로젝트 번호**: {PROJECT_NUMBER}
- **테스트 버전**: v1.0
- **작성일**: {DATE}
- **테스트 담당**: QA Agent

---

## 테스트 환경
- **OS**: Windows 10/11 (64bit)
- **Python**: 3.12 (Portable 번들 기준으로 테스트)
- **테스트 프레임워크**: pytest 7.x
- **테스트 실행 명령**: `python -m pytest tests/ -v --tb=short`
- **테스트 데이터 위치**: `tests/fixtures/`

---

## 단위 테스트 (Unit Tests)
<!-- 각 모듈의 핵심 함수를 개별적으로 검증합니다 -->

### {MODULE_1}.py 테스트
| ID | 테스트 항목 | 입력 | 기대 결과 | 상태 |
|----|-----------|------|----------|------|
| UT-001 | {TEST_NAME_1} | {INPUT_1} | {EXPECTED_1} | PASS / FAIL / SKIP |
| UT-002 | {TEST_NAME_2} | {INPUT_2} | {EXPECTED_2} | PASS / FAIL / SKIP |
| UT-003 | 빈 입력 처리 | `""` / `None` | ValueError 발생 | PASS / FAIL / SKIP |
| UT-004 | 한글 입력 처리 | `"한글 테스트"` | 정상 처리 | PASS / FAIL / SKIP |

<!-- 예시:
| UT-001 | URL 유효성 검증 - 정상 URL | "https://example.com/img.jpg" | True 반환 | PASS |
| UT-002 | URL 유효성 검증 - 잘못된 URL | "not-a-url" | False 반환 | PASS |
-->

### {MODULE_2}.py 테스트
| ID | 테스트 항목 | 입력 | 기대 결과 | 상태 |
|----|-----------|------|----------|------|
| UT-010 | {TEST_NAME_10} | {INPUT_10} | {EXPECTED_10} | PASS / FAIL / SKIP |
| UT-011 | {TEST_NAME_11} | {INPUT_11} | {EXPECTED_11} | PASS / FAIL / SKIP |
| UT-012 | 에러 발생 시 처리 | {ERROR_INPUT} | 에러 메시지 반환, 예외 없음 | PASS / FAIL / SKIP |

### utils/logger.py 테스트
| ID | 테스트 항목 | 입력 | 기대 결과 | 상태 |
|----|-----------|------|----------|------|
| UT-020 | 로그 파일 생성 | `setup_logger("test")` | logs/ 폴더에 파일 생성 | PASS / FAIL / SKIP |
| UT-021 | 한글 로그 기록 | `"한글 에러 메시지"` | UTF-8로 파일에 기록됨 | PASS / FAIL / SKIP |

---

## 통합 테스트 (Integration Tests)
<!-- 전체 흐름을 End-to-End로 검증합니다 -->

| ID | 시나리오 | 입력/조건 | 기대 결과 | 상태 |
|----|---------|----------|----------|------|
| IT-001 | 정상 실행 흐름 | {NORMAL_INPUT} | {NORMAL_OUTPUT} | PASS / FAIL / SKIP |
| IT-002 | {EDGE_CASE_1} | {EDGE_INPUT_1} | {EDGE_EXPECTED_1} | PASS / FAIL / SKIP |
| IT-003 | {EDGE_CASE_2} | {EDGE_INPUT_2} | {EDGE_EXPECTED_2} | PASS / FAIL / SKIP |
| IT-004 | 에러 복구 테스트 | {ERROR_CONDITION} | 에러 로그 생성 + 한글 메시지 출력 | PASS / FAIL / SKIP |
| IT-005 | 대용량 입력 처리 | {LARGE_INPUT} | 정상 처리, 메모리 누수 없음 | PASS / FAIL / SKIP |

---

## 패키징 테스트 (Packaging Tests)
<!-- 실제 사용자 환경에서의 동작을 검증합니다. zip 배포 파일 기준으로 테스트 -->

### 기본 실행 테스트
- [ ] `실행.bat` 더블클릭으로 정상 실행됨
- [ ] Python 미설치 환경에서 Portable Python으로 실행됨
- [ ] 실행 창(콘솔)에 한글이 깨지지 않고 출력됨
- [ ] 정상 종료 시 콘솔 창이 유지되거나 자동 닫힘 (설계에 따라)

### 경로 테스트
- [ ] 영문 경로에서 정상 동작: `C:\Users\user\Downloads\{PROJECT_DIR}`
- [ ] 한글 경로에서 정상 동작: `C:\사용자\다운로드\{PROJECT_DIR}`
- [ ] 공백 포함 경로에서 정상 동작: `C:\My Files\{PROJECT_DIR}`
- [ ] 특수문자 경로에서 정상 동작: `C:\test(1)\{PROJECT_DIR}`

### 에러 처리 테스트
- [ ] {ERROR_SCENARIO_1} 발생 시 한글 에러 메시지 출력됨
- [ ] {ERROR_SCENARIO_2} 발생 시 logs/ 폴더에 로그 기록됨
- [ ] 로그 파일이 UTF-8로 저장되어 메모장에서 정상 표시됨

### 패키지 품질 테스트
- [ ] zip 파일 크기가 목표치({TARGET_SIZE}MB) 이내
- [ ] zip 내부에 .py 소스 파일이 없음 (.pyc만 존재)
- [ ] README_사용법.txt 파일 포함됨
- [ ] 불필요한 파일 없음 (테스트 파일, .git 폴더 등)

### 클린 환경 테스트
- [ ] Python이 설치되지 않은 Windows에서 실행.bat 정상 동작
- [ ] Visual C++ Redistributable 없이 정상 동작
- [ ] Windows Defender 경고 없이 실행 (또는 경고 시 안내 제공)

---

## 기능별 수용 테스트 (Acceptance Tests)
<!-- REQUIREMENTS.md의 수용 기준을 검증합니다 -->

| 요구사항 ID | 수용 기준 | 테스트 방법 | 결과 | 비고 |
|-----------|----------|-----------|------|------|
| FR-001 | {CRITERIA_FR001} | {TEST_METHOD_1} | PASS / FAIL | |
| FR-002 | {CRITERIA_FR002} | {TEST_METHOD_2} | PASS / FAIL | |
| FR-003 | {CRITERIA_FR003} | {TEST_METHOD_3} | PASS / FAIL | |

---

## 발견된 버그 목록
<!-- 테스트 중 발견된 버그를 기록하세요 -->
| ID | 발견일 | 심각도 | 설명 | 재현 방법 | 상태 |
|----|--------|--------|------|----------|------|
| BUG-001 | {DATE} | 높음 / 중간 / 낮음 | {BUG_DESC} | {REPRO_STEPS} | 수정됨 / 진행중 / 미해결 |

---

## 테스트 결과 요약
<!-- 모든 테스트 완료 후 작성 -->
| 카테고리 | 전체 | 통과 | 실패 | 건너뜀 |
|----------|------|------|------|--------|
| 단위 테스트 | {UT_TOTAL} | {UT_PASS} | {UT_FAIL} | {UT_SKIP} |
| 통합 테스트 | {IT_TOTAL} | {IT_PASS} | {IT_FAIL} | {IT_SKIP} |
| 패키징 테스트 | {PT_TOTAL} | {PT_PASS} | {PT_FAIL} | {PT_SKIP} |
| **합계** | **{TOTAL}** | **{PASS_COUNT}** | **{FAIL_COUNT}** | **{SKIP_COUNT}** |

### 최종 테스트 판정
- **판정**: PASS / FAIL / 조건부 PASS
- **미해결 이슈**: {OPEN_ISSUES}  <!-- 없음 / 있음 (상세 기재) -->
- **배포 권고**: {DEPLOY_RECOMMENDATION}  <!-- 배포 가능 / 수정 후 배포 / 배포 보류 -->
- **특이사항**: {SPECIAL_NOTES}

---
*작성자: QA Agent | 승인: Code Reviewer Agent*
