@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

echo ================================================
echo   인간클로드 - 프로그램 패키징 도구
echo ================================================
echo.

REM -----------------------------------------------
REM Check arguments
REM -----------------------------------------------
if "%~1"=="" (
    echo [사용법] package.bat ^<프로젝트경로^>
    echo [예시]   package.bat ..\projects\project-001-coupang-monitor
    echo.
    echo 프로젝트 폴더 구조:
    echo   프로젝트폴더\
    echo     src\          ^(Python 소스 파일^)
    echo     requirements.txt  ^(pip 의존성^)
    exit /b 1
)

REM -----------------------------------------------
REM Resolve paths
REM -----------------------------------------------
set PROJECT_DIR=%~f1
set PROJECT_NAME=%~n1
set SCRIPT_DIR=%~dp0
REM Remove trailing backslash from SCRIPT_DIR if present
if "%SCRIPT_DIR:~-1%"=="\" set SCRIPT_DIR=%SCRIPT_DIR:~0,-1%

set BASE_DIR=%SCRIPT_DIR%\..
set PYTHON_BASE=%BASE_DIR%\_portable-python-base\python-embed
set DIST_DIR=%PROJECT_DIR%\dist
set BUNDLE_DIR=%DIST_DIR%\bundle
set TEMPLATE_DIR=%SCRIPT_DIR%\bundle_template

echo [1/6] 프로젝트 확인: %PROJECT_DIR%
echo.

REM Check project directory exists
if not exist "%PROJECT_DIR%" (
    echo [오류] 프로젝트 폴더를 찾을 수 없습니다: %PROJECT_DIR%
    exit /b 1
)

REM Check src/ exists
if not exist "%PROJECT_DIR%\src" (
    echo [오류] src\ 폴더가 없습니다: %PROJECT_DIR%\src
    echo 소스 파일을 src\ 폴더에 넣어주세요.
    exit /b 1
)

REM Check main.py exists in src/
if not exist "%PROJECT_DIR%\src\main.py" (
    echo [경고] src\main.py 파일이 없습니다. 진행합니다...
)

REM Check requirements.txt exists
if not exist "%PROJECT_DIR%\requirements.txt" (
    echo [경고] requirements.txt 파일이 없습니다. 빈 파일로 생성합니다.
    type nul > "%PROJECT_DIR%\requirements.txt"
)

REM Check portable Python base exists
if not exist "%PYTHON_BASE%\python.exe" (
    echo [오류] Portable Python을 찾을 수 없습니다: %PYTHON_BASE%\python.exe
    echo.
    echo _portable-python-base\python-embed\ 폴더에 Python 임베더블을 넣어주세요.
    echo 다운로드: https://www.python.org/downloads/windows/ ^(Embeddable Package^)
    exit /b 1
)

echo   프로젝트명: %PROJECT_NAME%
echo   소스 경로: %PROJECT_DIR%\src
echo   Python:   %PYTHON_BASE%
echo.

REM -----------------------------------------------
echo [2/6] 의존성 분석...
REM -----------------------------------------------
echo.
python "%SCRIPT_DIR%\detect_imports.py" "%PROJECT_DIR%\src" "%PROJECT_DIR%\requirements.txt"
REM Exit code 2 = warnings only (undeclared imports), not fatal
if %ERRORLEVEL% EQU 1 (
    echo [오류] 의존성 분석 실패
    exit /b 1
)
echo.

REM -----------------------------------------------
echo [3/6] 번들 구성...
REM -----------------------------------------------
echo.

REM Clean and create bundle directory
if exist "%BUNDLE_DIR%" (
    echo   기존 번들 삭제 중...
    rmdir /s /q "%BUNDLE_DIR%"
)
mkdir "%BUNDLE_DIR%"
mkdir "%DIST_DIR%" 2>nul

REM Copy portable Python
echo   Python 복사 중: %PYTHON_BASE% -> %BUNDLE_DIR%\python
xcopy /e /i /q /y "%PYTHON_BASE%" "%BUNDLE_DIR%\python" >nul
if %ERRORLEVEL% NEQ 0 (
    echo [오류] Python 복사 실패
    exit /b 1
)
echo   Python 복사 완료

REM Install dependencies with pip --target (installs into bundle\python\Lib\site-packages)
REM Check if requirements.txt is non-empty
for /f "usebackq" %%A in ("%PROJECT_DIR%\requirements.txt") do set REQ_NOTEMPTY=1

if defined REQ_NOTEMPTY (
    echo   pip 의존성 설치 중...
    "%BUNDLE_DIR%\python\python.exe" -m pip install ^
        --target "%BUNDLE_DIR%\python\Lib\site-packages" ^
        --no-warn-script-location ^
        --quiet ^
        -r "%PROJECT_DIR%\requirements.txt"
    if %ERRORLEVEL% NEQ 0 (
        echo [오류] pip 설치 실패. 인터넷 연결을 확인해주세요.
        exit /b 1
    )
    echo   의존성 설치 완료
) else (
    echo   requirements.txt 비어있음. 의존성 설치 건너뜀.
)
echo.

REM -----------------------------------------------
echo [4/6] 소스 컴파일 (.py -> .pyc)...
REM -----------------------------------------------
echo.
python "%SCRIPT_DIR%\compile_sources.py" "%PROJECT_DIR%\src" "%BUNDLE_DIR%\app"
if %ERRORLEVEL% NEQ 0 (
    echo [오류] 소스 컴파일 실패
    exit /b 1
)
echo.

REM -----------------------------------------------
echo [5/6] 런처 및 README 생성...
REM -----------------------------------------------
echo.

REM Get optional metadata from project (or use defaults)
set GITHUB_LINK=https://github.com/human-claude
set YOUTUBE_LINK=https://youtube.com/@human-claude

REM Check if project has a packaging config
if exist "%PROJECT_DIR%\packaging.ini" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%PROJECT_DIR%\packaging.ini") do (
        if "%%A"=="GITHUB_LINK" set GITHUB_LINK=%%B
        if "%%A"=="YOUTUBE_LINK" set YOUTUBE_LINK=%%B
        if "%%A"=="VERSION" set PROJECT_VERSION=%%B
    )
)
if not defined PROJECT_VERSION set PROJECT_VERSION=1.0

REM Generate 실행.bat from template
if exist "%TEMPLATE_DIR%\실행.bat.template" (
    python -c "
import sys
template = open(r'%TEMPLATE_DIR%\실행.bat.template', encoding='utf-8').read()
result = template.replace('{{PROJECT_NAME}}', '%PROJECT_NAME%')
open(r'%BUNDLE_DIR%\실행.bat', 'w', encoding='utf-8').write(result)
print('  실행.bat 생성 완료')
"
) else (
    echo   [경고] 실행.bat.template 없음 - 기본 런처 생성 중...
    (
        echo @echo off
        echo chcp 65001 ^>nul 2^>^&1
        echo cd /d "%%~dp0"
        echo set PYTHONPATH=%%~dp0app;%%~dp0python\Lib\site-packages
        echo set PYTHONHOME=
        echo set PYTHONDONTWRITEBYTECODE=1
        echo "%%~dp0python\python.exe" "%%~dp0app\main.pyc" %%*
        echo pause
    ) > "%BUNDLE_DIR%\실행.bat"
    echo   기본 실행.bat 생성 완료
)

REM Generate README from template
if exist "%TEMPLATE_DIR%\README_사용법.txt.template" (
    python -c "
template = open(r'%TEMPLATE_DIR%\README_사용법.txt.template', encoding='utf-8').read()
result = template.replace('{{PROJECT_NAME}}', '%PROJECT_NAME%')
result = result.replace('{{GITHUB_LINK}}', '%GITHUB_LINK%')
result = result.replace('{{YOUTUBE_LINK}}', '%YOUTUBE_LINK%')
open(r'%BUNDLE_DIR%\README_사용법.txt', 'w', encoding='utf-8').write(result)
print('  README_사용법.txt 생성 완료')
"
) else (
    echo   [경고] README_사용법.txt.template 없음 - 건너뜀
)
echo.

REM -----------------------------------------------
echo [6/6] ZIP 패키징...
REM -----------------------------------------------
echo.

set ZIP_NAME=%PROJECT_NAME%-v%PROJECT_VERSION%
set ZIP_PATH=%DIST_DIR%\%ZIP_NAME%.zip

REM Remove old zip if exists
if exist "%ZIP_PATH%" del /q "%ZIP_PATH%"

python -c "
import shutil, os, sys
bundle = r'%BUNDLE_DIR%'
output = r'%DIST_DIR%\%ZIP_NAME%'
print(f'  압축 중: {bundle}')
shutil.make_archive(output, 'zip', bundle)
zip_path = output + '.zip'
size_mb = os.path.getsize(zip_path) / 1024 / 1024
print(f'  압축 완료: {os.path.basename(zip_path)} ({size_mb:.1f} MB)')
"
if %ERRORLEVEL% NEQ 0 (
    echo [오류] ZIP 패키징 실패
    exit /b 1
)

echo.
echo ================================================
echo   패키징 완료!
echo.
echo   결과물: %DIST_DIR%\%ZIP_NAME%.zip
echo.
echo   배포 전 테스트:
echo   1. ZIP 파일을 다른 폴더에 압축 해제
echo   2. 실행.bat 더블클릭으로 동작 확인
echo ================================================
echo.

endlocal
