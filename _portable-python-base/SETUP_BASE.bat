@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

echo ================================================
echo   인간클로드 - Portable Python 기본 환경 설정
echo ================================================
echo.
echo 이 스크립트는 최초 1회만 실행하면 됩니다.
echo Python 3.12 임베디드 배포판을 다운로드하고 설정합니다.
echo.

set BASE_DIR=%~dp0
set PYTHON_DIR=%BASE_DIR%python-embed
set PYTHON_URL=https://www.python.org/ftp/python/3.12.8/python-3.12.8-embed-amd64.zip
set PYTHON_ZIP=%BASE_DIR%python-3.12.8-embed-amd64.zip
set GETPIP_URL=https://bootstrap.pypa.io/get-pip.py
set GETPIP=%BASE_DIR%get-pip.py

echo [1/5] Python 3.12.8 임베디드 다운로드 중...
if not exist "%PYTHON_ZIP%" (
    curl -L -o "%PYTHON_ZIP%" "%PYTHON_URL%"
    if %ERRORLEVEL% NEQ 0 (
        echo [오류] 다운로드 실패. 인터넷 연결을 확인하세요.
        pause
        exit /b 1
    )
) else (
    echo      이미 다운로드됨. 건너뜁니다.
)

echo [2/5] 압축 해제 중...
if exist "%PYTHON_DIR%" rmdir /s /q "%PYTHON_DIR%"
mkdir "%PYTHON_DIR%"
powershell -Command "Expand-Archive -Path '%PYTHON_ZIP%' -DestinationPath '%PYTHON_DIR%' -Force"

echo [3/5] _pth 파일 수정 중... (import site 활성화)
REM This is CRITICAL: without this, pip packages won't be importable
REM Find the ._pth file and modify it
for %%f in ("%PYTHON_DIR%\python*._pth") do (
    echo python312.zip> "%%f"
    echo .>> "%%f"
    echo Lib\site-packages>> "%%f"
    echo import site>> "%%f"
)
REM Create site-packages directory
mkdir "%PYTHON_DIR%\Lib\site-packages" 2>nul

echo [4/5] pip 설치 중...
if not exist "%GETPIP%" (
    curl -L -o "%GETPIP%" "%GETPIP_URL%"
)
"%PYTHON_DIR%\python.exe" "%GETPIP%" --no-warn-script-location

echo [5/5] 공통 라이브러리 사전 설치 중...
"%PYTHON_DIR%\python.exe" -m pip install --no-warn-script-location requests beautifulsoup4 openpyxl lxml pdfplumber Pillow python-dotenv schedule --quiet

echo.
echo ================================================
echo   설정 완료!
echo ================================================
echo.
echo Portable Python 위치: %PYTHON_DIR%
echo Python 버전:
"%PYTHON_DIR%\python.exe" --version
echo.
echo 설치된 패키지:
"%PYTHON_DIR%\python.exe" -m pip list --format=columns
echo.
pause
