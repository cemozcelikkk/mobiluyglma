@echo off
chcp 65001 >nul
title ITSM Tek Tikla Baslatici (Backend + Pixel 8 Emulator + Mobil Uygulama)

echo ========================================================
echo   ITSM KURUMSAL KISI YONETIM SISTEMI BASLATILIYOR...
echo ========================================================
echo.

set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
set "EMU=%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe"
set "AVD_DIR=%USERPROFILE%\.android\avd\Medium_Phone.avd"

:: 1) Backend 8000 portu kapaliysa yeni pencerede baslat
netstat -ano | findstr ":8000 " | findstr "LISTENING" >nul
if %errorlevel% neq 0 (
    echo [1/3] Django Backend API sunucusu baslatiliyor ^(Port 8000^)...
    start "ITSM Backend API (Port 8000)" cmd /k "cd /d "%~dp0backend_api" && .\.venv\Scripts\python.exe manage.py runserver 0.0.0.0:8000"
) else (
    echo [1/3] Django Backend API sunucusu zaten calisiyor ^(Port 8000^).
)

:: 2) Android Emulator acik degilse kilit kalintilarini temizle ve Pixel 8 kasasiyla ac
"%ADB%" devices | findstr "emulator-5554" | findstr "device" >nul
if %errorlevel% neq 0 (
    echo [2/3] Android Telefon Emulatoru ^(Pixel 8 gorunumu^) aciliyor...
    taskkill /F /IM qemu-system-x86_64.exe >nul 2>&1
    taskkill /F /IM emulator.exe >nul 2>&1
    timeout /t 2 /nobreak >nul
    if exist "%AVD_DIR%\*.lock" del /f /q "%AVD_DIR%\*.lock" >nul 2>&1
    for /d %%D in ("%AVD_DIR%\*.lock") do rmdir /s /q "%%D" >nul 2>&1

    start "" "%EMU%" -avd Medium_Phone_API_37.0 -skin pixel_8 -skindir "%LOCALAPPDATA%\Android\Sdk\skins"

    echo       Telefonun acilmasi bekleniyor ^(yaklasik 30-45 saniye^)...
    "%ADB%" -s emulator-5554 wait-for-device
    :WAIT_BOOT
    for /f "delims=" %%A in ('"%ADB%" -s emulator-5554 shell getprop sys.boot_completed 2^>nul') do set "BOOTED=%%A"
    if not "%BOOTED%"=="1" (
        timeout /t 2 /nobreak >nul
        goto WAIT_BOOT
    )
    echo       Telefon hazir!
) else (
    echo [2/3] Android Telefon Emulatoru zaten acik ve hazir!
)

:: 3) Mobil uygulamayi dogrudan emulatorde baslat (asla Web'de acmaz)
echo [3/3] Flutter uygulamasi telefon ekranina yukleniyor...
echo       ^(Acildiktan sonra kod degistirdiginizde bu ekranda 'r' tusuna basabilirsiniz^)
echo.
cd /d "%~dp0mobile_app"
call flutter run -d emulator-5554
pause
