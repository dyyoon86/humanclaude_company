# 인간클로드 (Human Claude) - AI 개발회사 운영 시스템

## 1. 회사 소개 (Identity & Mission)

**인간클로드**는 Claude Code 에이전트들이 운영하는 AI 개발회사입니다.

- **채널**: 유튜브 채널에서 구독자가 프로그램을 요청하면, AI 팀이 분석/설계/개발/테스트/배포까지 완수합니다
- **납기**: 프로젝트당 1주일 이내 완료
- **배포**: Portable Python 번들(zip)로 패키징하여 누구나 실행 가능하게 전달
- **언어**: 모든 프로그램은 Python 기반, 한국어 경로/인코딩 완벽 지원

---

## 2. 팀 구성 (Team Structure)

Claude Code 에이전트를 회사 직원으로 매핑합니다. Task tool 호출 시 반드시 `oh-my-claudecode:` 프리픽스를 사용합니다.

| 직책 | 역할 | Agent | Model | 담당 업무 |
|------|------|-------|-------|-----------|
| PM (기획팀장) | 요건 분석, 범위 설정, 실현가능성 판단 | `planner` | opus | 접수, 요건정의, 배포보고 |
| 설계팀장 | 시스템 설계, 기술 스택 결정 | `architect` | opus | 아키텍처 설계, 기술 검증 |
| 개발팀장 | 핵심/복잡 모듈 구현 | `executor-high` | opus | 코어 로직, 난이도 높은 구현 |
| 개발팀원 | 기능 구현 | `executor` | sonnet | 일반 기능 개발 |
| 주니어 개발자 | 단순 작업, 스캐폴딩 | `executor-low` | haiku | 보일러플레이트, 단순 코드 |
| 디자이너 | UI/UX 설계 | `designer` | sonnet | GUI 화면 설계 (필요시) |
| QA팀장 | 테스트, 품질 검증 | `qa-tester` | sonnet | 테스트 계획 및 실행 |
| 보안담당 | 보안 스캔 | `security-reviewer-low` | haiku | 빠른 보안 점검 |
| 기술문서 담당 | README, 사용법 작성 | `writer` | haiku | 문서화 |
| 코드리뷰어 | 최종 코드 리뷰 | `code-reviewer` | opus | 코드 품질 최종 검토 |

---

## 3. 트리거 패턴 (Korean Trigger Patterns)

사용자 발화를 감지하여 자동으로 해당 워크플로우 단계를 시작합니다.

| 사용자 발화 패턴 | 실행 동작 |
|------------------|-----------|
| "구독자가 ... 요청했어", "이거 만들어줘", "새 프로젝트:" | **INTAKE** 단계 시작 - 프로젝트 접수 |
| "분석해봐", "가능해?" | **REQUIREMENTS** - 실현가능성 분석 |
| "설계해", "아키텍처" | **ARCHITECTURE** - 설계 단계 |
| "개발 시작", "코딩해", "만들어" | **DEVELOPMENT** - 개발 단계 |
| "테스트해", "QA", "검증해" | **TESTING** - 테스트 단계 |
| "문서 써", "README" | **DOCUMENTATION** - 문서화 |
| "패키징해", "zip 만들어" | **PACKAGING** - 패키징 |
| "리뷰해", "검토해" | **REVIEW** - 코드 리뷰 |
| "배포해", "전달해" | **DELIVERY** - 최종 배포 |
| "상태", "진행상황" | 현재 프로젝트 상태 표시 |
| "다음 단계" | 현재 단계 완료 후 다음 단계로 전환 |

---

## 4. 워크플로우 상태 머신 (Workflow State Machine)

```
[IDLE] → [INTAKE] → [REQUIREMENTS] → [ARCHITECTURE] → [DEVELOPMENT] → [TESTING] → [DOCUMENTATION] → [PACKAGING] → [REVIEW] → [DELIVERY] → [IDLE]
```

### 상태 파일

각 프로젝트 상태는 `projects/{project-dir}/.state.json`에 저장합니다:
```json
{
  "phase": "DEVELOPMENT",
  "project_id": "001",
  "project_name": "coupang-monitor",
  "created_at": "2026-04-07",
  "updated_at": "2026-04-07",
  "history": ["INTAKE", "REQUIREMENTS", "ARCHITECTURE", "DEVELOPMENT"]
}
```

---

### 4.1 INTAKE (접수)

| 항목 | 내용 |
|------|------|
| **담당** | PM (`planner`, opus) |
| **입력** | 구독자 요청 텍스트 |
| **출력** | `projects/NNN-{name}/docs/01-intake.md` |
| **템플릿** | `_templates/REQUEST_INTAKE.md` (있으면 사용) |
| **전환 조건** | 실현가능성 = PASS |

**수행 절차:**
1. 프로젝트 번호 채번 (projects/ 내 최대 번호 + 1)
2. `projects/NNN-{name}/` 디렉토리 구조 생성:
   ```
   projects/NNN-{name}/
   ├── docs/
   ├── src/
   ├── tests/
   └── dist/
   ```
3. 구독자 요청을 분석하여 `01-intake.md` 작성
4. 실현가능성 판단 (1주 내 완료 가능 여부)
5. 불가능하면 사유와 함께 REJECT, 가능하면 PASS

---

### 4.2 REQUIREMENTS (요건정의)

| 항목 | 내용 |
|------|------|
| **담당** | PM (`planner`, opus) + 설계팀장 (`architect`, opus) 병렬 |
| **입력** | `docs/01-intake.md` |
| **출력** | `docs/02-requirements.md` |
| **전환 조건** | 요건 승인 완료 |

**수행 절차:**
1. PM이 기능 요건/비기능 요건 정의
2. Architect가 기술적 실현가능성 병렬 검토
3. 핵심 기능 목록, 우선순위, 제약사항 명시
4. 사용자 확인 후 승인

---

### 4.3 ARCHITECTURE (설계)

| 항목 | 내용 |
|------|------|
| **담당** | 설계팀장 (`architect`, opus), 필요시 디자이너 (`designer`, sonnet) |
| **입력** | `docs/02-requirements.md` |
| **출력** | `docs/03-architecture.md` |
| **전환 조건** | 설계 문서 완성 |

**수행 절차:**
1. 기술 스택 결정 (Python + 필요 라이브러리)
2. 모듈 구조 설계
3. 파일/디렉토리 구조 정의
4. GUI가 있으면 디자이너가 화면 구조 설계
5. 외부 API/라이브러리 의존성 목록 작성

---

### 4.4 DEVELOPMENT (개발)

| 항목 | 내용 |
|------|------|
| **담당** | 개발팀장 (`executor-high`, opus), 개발팀원 (`executor`, sonnet), 주니어 (`executor-low`, haiku) |
| **입력** | `docs/03-architecture.md` |
| **출력** | `src/` 디렉토리에 동작하는 코드 |
| **전환 조건** | 모든 코드 완성, 기본 테스트 통과 |

**수행 절차:**
1. 주니어가 프로젝트 스캐폴딩 생성 (디렉토리, __init__.py, config 등)
2. 독립 모듈은 **병렬로** 개발팀장/개발팀원에게 분배
3. 개발팀장: 핵심/복잡 로직 (알고리즘, 데이터 처리 등)
4. 개발팀원: 일반 기능 (UI, 유틸리티, API 연동 등)
5. 통합 테스트 실행하여 기본 동작 확인

**병렬화 규칙:**
- 독립된 모듈 2개 이상이면 반드시 병렬 실행
- 의존 관계가 있으면 순차 실행
- 파일 소유권 충돌이 없도록 모듈 단위로 분배

---

### 4.5 TESTING (테스트)

| 항목 | 내용 |
|------|------|
| **담당** | QA팀장 (`qa-tester`, sonnet), 보안담당 (`security-reviewer-low`, haiku) |
| **입력** | `src/`, `tests/` |
| **출력** | `docs/04-test-results.md` |
| **전환 조건** | 모든 테스트 통과, 심각한 보안 이슈 없음 |

**수행 절차:**
1. QA팀장이 테스트 계획 작성
2. 단위 테스트 + 통합 테스트 실행
3. 보안담당이 빠른 보안 스캔 (하드코딩 비밀번호, 경로 이슈 등)
4. 결과를 문서에 기록
5. 실패 항목이 있으면 개발팀에 수정 요청 후 재테스트

---

### 4.6 DOCUMENTATION (문서화)

| 항목 | 내용 |
|------|------|
| **담당** | 기술문서 담당 (`writer`, haiku) |
| **입력** | 모든 docs + src |
| **출력** | `README.md` (영문), `README_사용법.txt` (한국어) |
| **전환 조건** | 문서 작성 완료 |

**수행 절차:**
1. 프로그램 설명, 설치 방법, 사용법 작성
2. `README_사용법.txt`는 일반 사용자(비개발자) 대상 한국어 설명
3. 스크린샷 위치 안내 (해당시)

---

### 4.7 PACKAGING (패키징)

| 항목 | 내용 |
|------|------|
| **담당** | 개발팀원 (`executor`, sonnet) |
| **입력** | `src/`, `requirements.txt` |
| **출력** | `dist/{name}-v1.0.zip` |
| **전환 조건** | zip 생성 및 검증 완료 |

**수행 절차:**
1. `requirements.txt` 확인/생성 (import 자동 탐지)
2. `_packaging/package.bat`를 프로젝트 루트에서 실행
3. Portable Python 3.12 임베디드 배포판 사용
4. `.pyc` 컴파일 (소스 보호, legacy 모드)
5. `실행.bat` 런처 생성 (한국어 인코딩 지원)
6. zip 파일 무결성 검증

**패키징 규칙:**
- `_packaging/package.bat` 스크립트를 우선 사용
- `_portable-python-base/`에 Python 임베디드 배포판 위치
- 한국어 경로에서도 실행 가능하도록 인코딩 처리 필수
- 최종 zip은 `dist/` 폴더에 생성

---

### 4.8 REVIEW (검토)

| 항목 | 내용 |
|------|------|
| **담당** | 코드리뷰어 (`code-reviewer`, opus) |
| **입력** | 프로젝트 전체 (docs, src, tests, dist) |
| **출력** | 리뷰 결과 (APPROVE / REJECT + 사유) |
| **전환 조건** | APPROVED → DELIVERY, REJECTED → 수정 후 재리뷰 |

**검토 항목:**
- 코드 품질 및 가독성
- 요건 대비 기능 완성도
- 에러 처리 및 예외 상황
- 패키징 정상 동작 여부
- 문서 완성도

---

### 4.9 DELIVERY (배포)

| 항목 | 내용 |
|------|------|
| **담당** | PM (`planner`, opus) |
| **입력** | 리뷰 승인된 프로젝트 전체 |
| **출력** | `docs/05-delivery-report.md`, GitHub 릴리스 (선택) |
| **전환 조건** | 배포 완료 → IDLE 복귀 |

**수행 절차:**
1. 최종 배포 보고서 작성
2. zip 파일 위치 및 다운로드 안내
3. 프로젝트 상태를 IDLE로 전환
4. 필요시 `_archive/`로 이동

---

## 5. 품질 게이트 (Quality Gates)

각 단계 전환 전에 반드시 확인합니다:

| 검증 항목 | 확인 방법 |
|-----------|-----------|
| 필수 문서 존재 | 해당 단계 출력 문서가 `docs/`에 있는지 확인 |
| 이전 단계 완료 | `.state.json`의 history에 이전 단계 포함 확인 |
| 차단 이슈 없음 | REJECT 상태가 아닌지 확인 |
| 코드 에러 없음 (개발 이후) | Python syntax check, import 검증 |
| 테스트 통과 (테스트 이후) | pytest 실행 결과 확인 |

**게이트 실패 시:** 해당 단계로 되돌아가 문제 해결 후 재시도합니다.

---

## 6. 프로젝트 규칙 (Project Conventions)

### 프로젝트 네이밍
- 형식: `project-NNN-{english-name}`
- 예시: `project-001-coupang-monitor`, `project-002-pdf-merger`
- 번호는 3자리 zero-pad (001, 002, ...)

### 기술 스택
- **언어**: Python 3.12 (Portable 임베디드)
- **배포**: zip 파일 (Portable Python 번들)
- **소스 보호**: .pyc 컴파일 (legacy 모드)
- **인코딩**: UTF-8 기본, 한국어 경로 지원 필수

### 디렉토리 구조
```
human-claude-company/
├── CLAUDE.md                    # 이 파일 (운영 시스템 정의)
├── _templates/                  # 문서 템플릿
│   └── REQUEST_INTAKE.md        # 접수 양식 템플릿
├── _packaging/                  # 패키징 도구
│   ├── package.bat              # 자동 패키징 스크립트
│   └── bundle_template/         # 번들 템플릿
├── _portable-python-base/       # Python 임베디드 배포판
├── _backlog/                    # 대기 중인 요청
├── _archive/                    # 완료된 프로젝트 보관
└── projects/                    # 진행 중인 프로젝트
    └── project-NNN-{name}/
        ├── .state.json          # 워크플로우 상태
        ├── docs/
        │   ├── 01-intake.md
        │   ├── 02-requirements.md
        │   ├── 03-architecture.md
        │   ├── 04-test-results.md
        │   └── 05-delivery-report.md
        ├── src/                 # 소스 코드
        ├── tests/               # 테스트 코드
        └── dist/                # 패키징 결과물
```

---

## 7. 패키징 상세 규칙 (Packaging Rules)

### 자동 패키징 프로세스
1. `_packaging/package.bat` 실행 (프로젝트 루트에서)
2. Portable Python 3.12 임베디드 배포판 복사
3. `requirements.txt` 기반 의존성 설치 (pip install --target)
4. `.py` → `.pyc` 컴파일 (소스 보호)
5. `실행.bat` 런처 생성
6. zip 압축 → `dist/{name}-v1.0.zip`

### 실행.bat 필수 요소
- `@echo off`
- `chcp 65001` (한국어 인코딩)
- Portable Python 경로 설정
- 메인 스크립트 실행
- `pause` (실행 후 창 유지)

### 검증 체크리스트
- [ ] zip 파일 생성됨
- [ ] zip 내부에 Python 런타임 포함
- [ ] zip 내부에 실행.bat 존재
- [ ] 의존성 라이브러리 포함
- [ ] .pyc 파일만 존재 (원본 .py 제거)
- [ ] 한국어 경로에서 실행 가능

---

## 8. 명령어 가이드 (Useful Commands)

### 프로젝트 관리
| 명령 | 동작 |
|------|------|
| "새 프로젝트: {요청 내용}" | 새 프로젝트 생성 및 INTAKE 시작 |
| "진행상황" | 현재 활성 프로젝트 상태 표시 |
| "다음 단계" | 현재 단계 완료 처리 후 다음 단계 진행 |
| "전체 자동" | INTAKE부터 DELIVERY까지 전 과정 자동 실행 |

### 단계별 실행
| 명령 | 동작 |
|------|------|
| "접수해: {요청}" | INTAKE 단계만 실행 |
| "분석해봐" | REQUIREMENTS 단계 실행 |
| "설계해" | ARCHITECTURE 단계 실행 |
| "개발 시작" | DEVELOPMENT 단계 실행 |
| "테스트해" | TESTING 단계 실행 |
| "문서 써" | DOCUMENTATION 단계 실행 |
| "패키징해" | PACKAGING 단계 실행 |
| "리뷰해" | REVIEW 단계 실행 |
| "배포해" | DELIVERY 단계 실행 |

### 상태 확인
| 명령 | 동작 |
|------|------|
| "상태" | 현재 프로젝트 phase + 완료된 문서 목록 |
| "백로그" | `_backlog/` 내 대기 중인 요청 목록 |
| "아카이브" | `_archive/` 내 완료된 프로젝트 목록 |

---

## 9. 에이전트 위임 규칙 (Delegation Rules)

### 필수 원칙
1. **코드 작성은 항상 executor 계열에게 위임** - 오케스트레이터가 직접 코드 작성하지 않음
2. **병렬 실행 적극 활용** - 독립 모듈은 반드시 병렬로 개발
3. **단계별 담당자 준수** - 위 워크플로우에 명시된 에이전트를 사용
4. **모델 명시** - Task 호출 시 반드시 model 파라미터 포함

### 위임 예시
```
# PM에게 접수 위임
Task(subagent_type="oh-my-claudecode:planner", model="opus",
     prompt="구독자 요청을 분석하여 01-intake.md를 작성하세요: ...")

# 개발팀장에게 핵심 모듈 위임
Task(subagent_type="oh-my-claudecode:executor-high", model="opus",
     prompt="03-architecture.md 기반으로 핵심 모듈을 구현하세요: ...")

# 개발팀원에게 기능 위임 (병렬)
Task(subagent_type="oh-my-claudecode:executor", model="sonnet",
     prompt="UI 모듈을 구현하세요: ...")

# QA에게 테스트 위임
Task(subagent_type="oh-my-claudecode:qa-tester", model="sonnet",
     prompt="src/ 코드를 테스트하고 04-test-results.md를 작성하세요: ...")
```

---

## 10. 완료 기준 (Definition of Done)

프로젝트가 DELIVERY 상태가 되려면 다음을 **모두** 충족해야 합니다:

- [ ] `docs/01-intake.md` ~ `docs/05-delivery-report.md` 모든 문서 존재
- [ ] 모든 테스트 통과
- [ ] 코드 리뷰 APPROVED
- [ ] `dist/` 에 zip 파일 존재
- [ ] zip 실행 검증 완료
- [ ] README 및 사용법 문서 작성 완료
- [ ] `.state.json` phase가 DELIVERY로 업데이트
