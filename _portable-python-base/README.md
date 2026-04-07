# Portable Python Base (인간클로드)

## 개요
이 폴더는 구독자에게 배포할 프로그램에 포함되는 Portable Python 기본 환경입니다.

## 최초 설정 (1회만)
1. `SETUP_BASE.bat`을 더블클릭하세요
2. Python 3.12.8 임베디드 배포판이 자동으로 다운로드/설정됩니다
3. 공통 라이브러리가 사전 설치됩니다

## 설정 후 구조
```
_portable-python-base/
├── SETUP_BASE.bat          # 설정 스크립트 (1회 실행)
├── README.md               # 이 파일
└── python-embed/           # (설정 후 생성됨)
    ├── python.exe          # Python 3.12.8 (Microsoft 서명됨)
    ├── python312.dll
    ├── python312._pth      # 수정됨: import site 활성화
    ├── Lib/
    │   └── site-packages/  # pip 패키지들
    └── Scripts/
        └── pip.exe
```

## 사전 설치 라이브러리
| 라이브러리 | 용도 |
|-----------|------|
| requests | HTTP 요청 (웹 스크래핑, API) |
| beautifulsoup4 | HTML 파싱 |
| openpyxl | Excel 파일 처리 |
| lxml | XML/HTML 파싱 |
| pdfplumber | PDF 파일 처리 |
| Pillow | 이미지 처리 |
| python-dotenv | 환경 변수 관리 |
| schedule | 작업 스케줄링 |

## 주의사항
- `python-embed/` 폴더는 직접 수정하지 마세요
- 프로젝트별 추가 라이브러리는 패키징 시 자동 설치됩니다
- Python 버전을 변경하려면 SETUP_BASE.bat의 URL을 수정하세요
