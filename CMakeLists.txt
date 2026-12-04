# Money Tracker — các lệnh build gói gọn trong CMake (CMake chỉ gọi Flutter, không biên dịch C/C++).
#
#   build.cmd                 -> build APK + bản Windows (release), chép vào dist\
#   build.cmd run_tests       -> chạy test
#   build.cmd help            -> xem tất cả lệnh
#
# Hoặc gọi trực tiếp:
#   cmake -S . -B build -G Ninja
#   cmake --build build --target apk

cmake_minimum_required(VERSION 3.21)
project(money_tracker NONE)

set(APP_DIR "${CMAKE_CURRENT_SOURCE_DIR}/app")
set(DIST_DIR "${CMAKE_CURRENT_SOURCE_DIR}/dist")

# Tìm Flutter: PATH, biến FLUTTER_ROOT, hoặc C:/dev/flutter (nơi cài theo tài liệu).
# Đổi đường dẫn: cmake -S . -B build -G Ninja -DFLUTTER_EXE=D:/flutter/bin/flutter.bat
find_program(FLUTTER_EXE
  NAMES flutter.bat flutter
  HINTS "$ENV{FLUTTER_ROOT}/bin" "C:/dev/flutter/bin"
  REQUIRED)
message(STATUS "Flutter: ${FLUTTER_EXE}")

set(_BUOC "${CMAKE_CURRENT_SOURCE_DIR}/cmake/flutter_buoc.cmake")

# them_buoc(<tên target> <mô tả> [ALL])
function(them_buoc ten mo_ta)
  add_custom_target(${ten} ${ARGN}
    COMMAND "${CMAKE_COMMAND}"
            "-DFLUTTER=${FLUTTER_EXE}"
            "-DAPP_DIR=${APP_DIR}"
            "-DDIST_DIR=${DIST_DIR}"
            "-DBUOC=${ten}"
            -P "${_BUOC}"
    WORKING_DIRECTORY "${APP_DIR}"
    USES_TERMINAL
    VERBATIM
    COMMENT "${mo_ta}")
endfunction()

them_buoc(apk           "Build APK release -> dist/" ALL)
them_buoc(apk_debug     "Build APK debug -> dist/")
them_buoc(windows       "Build ban Windows release -> dist/" ALL)
them_buoc(exe           "Build ban Windows release, khong chep dist/, khong nen zip")
them_buoc(run_windows   "Chay app tren Windows (flutter run -d windows)")
them_buoc(setup         "Tao thu muc android/ (neu thieu) + tai thu vien")
them_buoc(pub_get       "Tai thu vien (flutter pub get)")
them_buoc(analyze       "Kiem tra code (flutter analyze)")
them_buoc(run_tests     "Chay test (flutter test)")
them_buoc(check         "analyze + test")
them_buoc(run_app       "Chay app tren dien thoai/emulator dang cam (flutter run)")
them_buoc(flutter_clean "Xoa ket qua build cua Flutter (flutter clean)")
them_buoc(doctor        "Kiem tra moi truong (flutter doctor)")
