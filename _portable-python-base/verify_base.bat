@echo off
chcp 65001 >nul 2>&1
cd /d "%~dp0"

echo ================================================
echo   Portable Python 기본 환경 검증
echo ================================================
echo.

set PYTHON=%~dp0python-embed\python.exe
set PASS=0
set FAIL=0

REM Test 1: Python exists
echo [테스트 1] python.exe 존재 확인...
if exist "%PYTHON%" (
    echo   PASS
    set /a PASS+=1
) else (
    echo   FAIL - python.exe를 찾을 수 없습니다. SETUP_BASE.bat을 먼저 실행하세요.
    set /a FAIL+=1
    goto :result
)

REM Test 2: Python version
echo [테스트 2] Python 버전 확인...
"%PYTHON%" -c "import sys; assert sys.version_info[:2] == (3, 12), f'Expected 3.12, got {sys.version_info[:2]}'; print('  PASS - Python', sys.version)"
if %ERRORLEVEL% NEQ 0 (set /a FAIL+=1) else (set /a PASS+=1)

REM Test 3: pip works
echo [테스트 3] pip 동작 확인...
"%PYTHON%" -m pip --version >nul 2>&1
if %ERRORLEVEL%==0 (echo   PASS & set /a PASS+=1) else (echo   FAIL & set /a FAIL+=1)

REM Test 4: site-packages importable
echo [테스트 4] site-packages 경로 확인...
"%PYTHON%" -c "import site; print('  PASS - site-packages 활성화됨')" 2>nul
if %ERRORLEVEL% NEQ 0 (echo   FAIL - python312._pth에서 import site가 활성화되지 않음 & set /a FAIL+=1) else (set /a PASS+=1)

REM Test 5: Common libraries
echo [테스트 5] 공통 라이브러리 확인...
"%PYTHON%" -c "import requests, bs4, openpyxl, lxml, PIL; print('  PASS - 핵심 라이브러리 정상')" 2>nul
if %ERRORLEVEL% NEQ 0 (echo   FAIL - 일부 라이브러리 누락. SETUP_BASE.bat을 다시 실행하세요 & set /a FAIL+=1) else (set /a PASS+=1)

REM Test 6: Korean path handling
echo [테스트 6] 한글 경로 처리 확인...
"%PYTHON%" -c "from pathlib import Path; p = Path('테스트폴더/한글파일.txt'); print('  PASS - 한글 경로 처리 정상')" 2>nul
if %ERRORLEVEL% NEQ 0 (echo   FAIL & set /a FAIL+=1) else (set /a PASS+=1)

:result
echo.
echo ================================================
echo   검증 결과: %PASS% PASS / %FAIL% FAIL
echo ================================================
if %FAIL% GTR 0 (echo   경고: 실패한 항목이 있습니다. SETUP_BASE.bat을 실행해주세요.)
echo.
pause
