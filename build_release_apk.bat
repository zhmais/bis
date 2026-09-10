@echo off
setlocal
echo ========================================
echo  BIS APK 4.1.6+26
echo ========================================

set JAVA_HOME=C:\Users\Padrao\Documents\jdk-17\jdk-17.0.20+8
set ANDROID_HOME=C:\Users\Padrao\Documents\Android\Sdk
set ANDROID_SDK_ROOT=%ANDROID_HOME%
set PATH=%JAVA_HOME%\bin;%ANDROID_HOME%\platform-tools;C:\Users\Padrao\Documents\flutter_sdk\flutter\bin;%PATH%

cd /d C:\Users\Padrao\Downloads\bis\hudson_services-bis-20299ac7d2c4

echo Limpando locks Gradle...
taskkill /F /IM java.exe >nul 2>&1
taskkill /F /IM dart.exe >nul 2>&1
taskkill /F /IM dartvm.exe >nul 2>&1
del /F /Q android\.gradle\noVersion\buildLogic.lock >nul 2>&1

echo Parando processos pesados (Chrome/Oracle/SQL)...
taskkill /F /IM chrome.exe >nul 2>&1
taskkill /F /IM sqldeveloper64W.exe >nul 2>&1
net stop OracleServiceORACLE19C >nul 2>&1
net stop OracleOraDB19Home2TNSListener >nul 2>&1
timeout /t 5 /nobreak >nul

echo.
echo [1/2] Tentando RELEASE arm64...
call flutter build apk --release --target-platform=android-arm64 --build-name=4.1.6 --build-number=26 --android-skip-build-dependency-validation
set ERR=%ERRORLEVEL%

if exist build\app\outputs\flutter-apk\app-release.apk (
  copy /Y build\app\outputs\flutter-apk\app-release.apk bis-4.1.6-26-release.apk >nul
  echo.
  echo OK RELEASE: %CD%\bis-4.1.6-26-release.apk
  goto :restart_oracle
)

echo.
echo RELEASE falhou (codigo %ERR%^).
echo Motivo tipico nesta maquina: compressed heap (memoria virtual do Windows^).
echo.
echo [2/2] Gerando APK DEBUG instalavel (mesma versao 4.1.6+26^)...
call flutter build apk --debug --build-name=4.1.6 --build-number=26 --android-skip-build-dependency-validation
if exist build\app\outputs\flutter-apk\app-debug.apk (
  copy /Y build\app\outputs\flutter-apk\app-debug.apk bis-4.1.6-26-debug.apk >nul
  echo.
  echo OK DEBUG: %CD%\bis-4.1.6-26-debug.apk
  echo Use este APK para testar. Para RELEASE, reinicie o Windows e rode este .bat na hora.
) else (
  echo.
  echo FALHOU tambem o DEBUG.
)

:restart_oracle
echo.
echo Reiniciando Oracle...
net start OracleServiceORACLE19C >nul 2>&1
net start OracleOraDB19Home2TNSListener >nul 2>&1
echo Pronto.
pause
endlocal
