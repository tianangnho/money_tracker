@echo off
rem Build Money Tracker bang CMake + Ninja.
rem   build.cmd              -> build APK + ban Windows (release) vao dist\
rem   build.cmd <lenh> ...   -> chay lenh, vd: build.cmd check apk
rem   build.cmd help         -> danh sach lenh
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "LENH="
set "CAU_HINH_LAI="
for %%a in (%*) do (
  if /i "%%~a"=="help" goto :help
  if /i "%%~a"=="/?" goto :help
  if /i "%%~a"=="reconfigure" (
    set "CAU_HINH_LAI=1"
  ) else (
    set "LENH=!LENH! %%~a"
  )
)

if defined CAU_HINH_LAI (
  if exist build rmdir /s /q build
)

if not exist build\build.ninja (
  where ninja >nul 2>nul || (
    echo [LOI] Khong tim thay ninja.exe trong PATH. Cai Ninja hoac them thu muc chua ninja.exe vao PATH.
    exit /b 1
  )
  cmake -S . -B build -G Ninja || exit /b 1
)

if "!LENH!"=="" (
  cmake --build build
) else (
  cmake --build build --target!LENH!
)
exit /b !errorlevel!

:help
echo Cach dung: build.cmd [lenh ...]
echo.
echo   (trong)        Build APK + ban Windows (release), chep vao dist\
echo   apk            Build APK release
echo   apk_debug      Build APK debug
echo   windows        Build ban Windows release (thu muc + file .zip)
echo   exe            Build ban Windows release, khong chep dist\, khong nen zip
echo   run_windows    Chay app tren Windows de thu
echo   setup          Tao thu muc android\ neu thieu + tai thu vien
echo   pub_get        Tai thu vien
echo   analyze        Kiem tra code
echo   run_tests      Chay test
echo   check          analyze + run_tests
echo   run_app        Chay app tren dien thoai/emulator dang cam
echo   flutter_clean  Xoa ket qua build cua Flutter
echo   doctor         Kiem tra moi truong Flutter/Android
echo   reconfigure    Xoa thu muc build\ cua CMake roi cau hinh lai
echo.
echo Vi du: build.cmd check apk
exit /b 0
