@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ==================================================
echo   Snufkin Federation - Local-First Sync (v2.1)
echo ==================================================
echo.

echo [1/4] Updating Dot-to-Dot Graph Map and RAG Bundles...
python snufkin-federation/build_rag_map.py
if errorlevel 1 (
    echo [ERROR] build_rag_map.py failed!
    pause
    exit /b 1
)

echo.
echo [2/4] Checking changed files...
git status -s
echo.

set "MSG="
set /p "MSG=Enter commit message (press Enter for default): "
if "%MSG%"=="" set "MSG=docs: update Obsidian knowledge notes"

echo.
echo [3/4] Committing and syncing with GitHub...
git add .
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "%MSG%"
    if errorlevel 1 (
        echo [ERROR] git commit failed!
        pause
        exit /b 1
    )
) else (
    echo [INFO] No local changes to commit. Pulling latest updates only.
)

git -c http.sslBackend=openssl pull --rebase origin main
if errorlevel 1 (
    echo [ERROR] git pull --rebase failed. Please check conflicts.
    pause
    exit /b 1
)

echo.
echo [4/4] Pushing to GitHub (auto-syncs GitBook)...
git -c http.sslBackend=openssl push origin main
if errorlevel 1 (
    echo [ERROR] git push failed. See error message above.
    pause
    exit /b 1
)

echo.
echo [OK] Sync complete! GitHub, GitBook, and local knowledge_rag_bundles are up to date.
pause
