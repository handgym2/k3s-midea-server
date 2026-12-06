@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

set "ENV_FILE=%~dp0monitoring.env"

if not exist "%ENV_FILE%" (
    echo [오류] monitoring.env 파일이 없습니다.
    echo monitoring.env.example 파일을 monitoring.env 로 복사한 뒤 실제 값을 입력하세요.
    pause
    exit /b 1
)

for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%ENV_FILE%") do (
    if not "%%~A"=="" set "%%~A=%%~B"
)

if "%SERVER_IP%"=="" (
    echo [오류] monitoring.env 에 SERVER_IP 가 설정되지 않았습니다.
    pause
    exit /b 1
)
if "%SSH_USER%"=="" (
    echo [오류] monitoring.env 에 SSH_USER 가 설정되지 않았습니다.
    pause
    exit /b 1
)
if "%SSH_KEY%"=="" (
    echo [오류] monitoring.env 에 SSH_KEY 가 설정되지 않았습니다.
    pause
    exit /b 1
)
if not exist "%SSH_KEY%" (
    echo [오류] SSH 키 파일을 찾을 수 없습니다: "%SSH_KEY%"
    pause
    exit /b 1
)

echo ============================================================
echo   k3s internal 모니터링 SSH 포트 포워딩 시작
echo ============================================================
echo   - Grafana    : http://localhost:3000
echo   - Jellystat  : http://localhost:3001
echo   - Prometheus : http://localhost:9090/targets
echo ============================================================
echo   종료하려면 Ctrl+C 를 누르거나 이 창을 닫으세요.
echo.

ssh -t -i "%SSH_KEY%" -L 3000:127.0.0.1:3000 -L 3001:127.0.0.1:3001 -L 9090:127.0.0.1:9090 %SSH_USER%@%SERVER_IP% "sudo bash -c 'trap \"kill 0\" EXIT INT TERM HUP; kubectl port-forward -n internal svc/monitoring-grafana 3000:80 & kubectl port-forward -n internal svc/jellystat-api 3001:3000 & kubectl port-forward -n internal svc/monitoring-kube-prometheus-prometheus 9090:9090 & wait'"

pause
