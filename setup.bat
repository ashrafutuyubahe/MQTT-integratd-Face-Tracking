@echo off
REM ==============================================================
REM Face Locking System - Automated Setup for Windows
REM ==============================================================

SETLOCAL ENABLEDELAYEDEXPANSION

echo =============================================================
echo Face Locking System - Automated Setup
echo =============================================================

REM -------------------- Check Python Version --------------------
for /f "tokens=2 delims= " %%a in ('python --version 2^>^&1') do set PYVER=%%a
for /f "tokens=1,2 delims=." %%i in ("!PYVER!") do set MAJOR=%%i& set MINOR=%%j

echo Checking Python version...
if %MAJOR% LSS 3 (
    echo ✗ Python 3.9+ required, found %PYVER%
    exit /b 1
) else if %MAJOR%==3 if %MINOR% LSS 9 (
    echo ✗ Python 3.9+ required, found %PYVER%
    exit /b 1
)
echo ✓ Python %PYVER%

REM -------------------- Create Virtual Environment --------------------
if not exist ".venv" (
    python -m venv .venv
    echo ✓ Virtual environment created
) else (
    echo ⚠ Virtual environment already exists
)

REM -------------------- Activate Virtual Environment --------------------
call .venv\Scripts\activate.bat
if ERRORLEVEL 1 (
    echo ✗ Failed to activate virtual environment
    exit /b 1
)
echo ✓ Virtual environment activated

REM -------------------- Upgrade pip --------------------
python -m pip install --upgrade pip setuptools wheel
echo ✓ pip upgraded

REM -------------------- Install Dependencies --------------------
if exist "requirements.txt" (
    pip install -r requirements.txt
    echo ✓ Dependencies installed from requirements.txt
) else (
    echo Installing packages manually...
    pip install opencv-python numpy onnxruntime scipy tqdm mediapipe protobuf
    echo ✓ Dependencies installed
)

REM -------------------- Check ArcFace model --------------------
if not exist "models\embedder_arcface.onnx" (
    echo ⚠ Model not found. Downloading...
    if not exist "models" mkdir models

    echo Downloading buffalo_l.zip...
    powershell -Command "Invoke-WebRequest -Uri 'https://sourceforge.net/projects/insightface.mirror/files/v0.7/buffalo_l.zip/download' -OutFile 'buffalo_l.zip'"

    echo Extracting...
    powershell -Command "Expand-Archive -Force 'buffalo_l.zip' -DestinationPath '.'"

    copy /Y w600k_r50.onnx models\embedder_arcface.onnx >nul

    del /F /Q buffalo_l.zip w600k_r50.onnx 1k3d68.onnx 2d106det.onnx det_10g.onnx genderage.onnx

    echo ✓ Model downloaded and installed
) else (
    echo ✓ Model found
)

REM -------------------- Create Directories --------------------
if not exist "data\db" mkdir data\db
if not exist "data\enroll" mkdir data\enroll
if not exist "data\face_histories" mkdir data\face_histories
echo ✓ Directories created

REM -------------------- Run verification tests --------------------
python -m src.test_face_locking
if ERRORLEVEL 1 (
    echo =============================================================
    echo ✗ Setup completed with warnings
    echo =============================================================
    echo Please check the test output above and install missing components.
    echo See GUIDE.md for detailed troubleshooting.
) else (
    echo =============================================================
    echo ✓ SETUP COMPLETE!
    echo =============================================================
    echo.
    echo Next steps:
    echo   1. Enroll faces:      python -m src.enroll
    echo   2. Evaluate threshold: python -m src.evaluate
    echo   3. Start face locking: python -m src.face_lock
    echo.
    echo For detailed documentation, see:
    echo   - README.md
    echo   - FACE_LOCKING_GUIDE.md
    echo   - GUIDE.md
)

echo To activate the environment in future sessions, run:
echo   .venv\Scripts\activate.bat

ENDLOCAL
pause
