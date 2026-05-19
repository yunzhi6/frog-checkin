@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo.
echo ============================================
echo   一键更新网站到 GitHub
echo ============================================
echo.

set /p msg="提交说明 (回车默认 update): "
if "%msg%"=="" set msg=update

echo.
echo [1/3] 添加改动...
git add .

echo [2/3] 创建提交...
git commit -m "%msg%"
if errorlevel 1 (
  echo.
  echo 没有需要提交的改动，或提交失败
  pause
  exit /b
)

echo [3/3] 推送到 GitHub...
git push
if errorlevel 1 (
  echo.
  echo 推送失败，请检查网络或登录状态
  pause
  exit /b
)

echo.
echo ============================================
echo   完成！网页 30 秒后自动更新
echo   访问：https://yunzhi6.github.io/frog-checkin/
echo ============================================
echo.
timeout /t 5

