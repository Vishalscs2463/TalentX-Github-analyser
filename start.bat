@echo off
title GitHub Talent Analyzer Launcher

set "ROOT=%~dp0"
set "PYTHON_EXE=D:\app\anaconda\envs\talentx\python.exe"

if not exist "%PYTHON_EXE%" (
    echo [ERROR] Python environment not found at:
    echo   %PYTHON_EXE%
    pause
    exit /b 1
)

echo Starting GitHub Talent Analyzer...
echo.

echo [1/2] Starting FastAPI backend on http://localhost:8000 ...
start "TalentX Backend" /D "%ROOT%backend" cmd /k "%PYTHON_EXE%" -m uvicorn main:app --port 8000 --reload

echo [2/2] Starting Vite frontend on http://localhost:5173 ...
start "TalentX Frontend" /D "%ROOT%frontend" cmd /k npm.cmd run dev

echo.
echo Waiting for servers to start...
timeout /t 4 /nobreak >nul

echo Opening http://localhost:5173/ in your browser...
start "" "http://localhost:5173/"

echo.
echo Done! Close the two server windows (or press Ctrl+C in each) to stop the app.
timeout /t 3 >nul
