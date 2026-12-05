@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Git Assistant
cd /d "%~dp0"

REM ============================================================
REM GIT ASSISTANT - PURE BATCH
REM Letakkan file ini di root repository Git.
REM Membutuhkan Git for Windows dan Windows Terminal/CMD modern
REM yang mendukung ANSI Virtual Terminal.
REM ============================================================

for /f %%E in ('echo prompt $E^| cmd') do set "ESC=%%E"
if not defined ESC set "ESC="

call :header

REM ------------------------------------------------------------
REM TAHAP 1: PEMERIKSAAN REPOSITORY DAN KONEKSI REMOTE
REM ------------------------------------------------------------
call :info "[1/7] Memeriksa Git..."
where git >nul 2>&1
if errorlevel 1 (
    call :fail "Git tidak ditemukan. Instal Git for Windows terlebih dahulu."
    goto :failed
)

git rev-parse --show-toplevel >nul 2>&1
if errorlevel 1 (
    call :fail "Folder ini bukan repository Git."
    call :info "Letakkan file BAT di dalam root folder repository."
    goto :failed
)

for /f "delims=" %%R in ('git rev-parse --show-toplevel 2^>nul') do set "REPO_ROOT=%%R"
cd /d "%REPO_ROOT%" >nul 2>&1

set "REMOTE_NAME=origin"
git remote get-url "%REMOTE_NAME%" >nul 2>&1
if errorlevel 1 (
    for /f "delims=" %%N in ('git remote') do if not defined REMOTE_FOUND set "REMOTE_FOUND=%%N"
    if defined REMOTE_FOUND set "REMOTE_NAME=%REMOTE_FOUND%"
)

if not defined REMOTE_FOUND (
    git remote get-url "%REMOTE_NAME%" >nul 2>&1
    if errorlevel 1 (
        call :fail "Remote repository belum dikonfigurasi."
        call :info "Tambahkan remote, misalnya: git remote add origin URL_REPOSITORY"
        goto :failed
    )
)

for /f "delims=" %%U in ('git remote get-url "%REMOTE_NAME%" 2^>nul') do set "REMOTE_URL=%%U"
if not defined REMOTE_URL (
    call :fail "Alamat remote tidak dapat dibaca."
    goto :failed
)

call :info "[2/7] Memeriksa koneksi ke %REMOTE_NAME%..."
git ls-remote "%REMOTE_NAME%" >nul 2>&1
if errorlevel 1 (
    call :fail "Koneksi ke remote gagal."
    call :info "Periksa internet, URL remote, autentikasi, dan izin repository."
    goto :failed
)
call :success "Repository terdeteksi dan koneksi remote berhasil."
echo.

REM Jangan mencampur staging yang sudah disiapkan sebelum aplikasi berjalan.
git diff --cached --quiet
if errorlevel 1 (
    call :fail "Staging area tidak kosong."
    call :info "Selesaikan atau keluarkan staging sebelumnya sebelum memakai Git Assistant."
    call :info "Perintah untuk mengosongkan staging: git restore --staged ."
    goto :failed
)

REM ------------------------------------------------------------
REM TAHAP 2: PILIH CAKUPAN UPDATE
REM ------------------------------------------------------------
:scope_menu
set "TARGET_LABEL="
set "TARGET_PATH="
set "COMMIT_MESSAGE="
echo %ESC%[96mPILIH CAKUPAN UPDATE%ESC%[0m
echo.
echo   [1] Seluruh repository
echo   [2] File atau folder tertentu
echo   [0] Keluar
echo.
choice /c 120 /n /m "Pilihan Anda [1/2/0]: "
if errorlevel 3 goto :exit
if errorlevel 2 goto :specific
if errorlevel 1 goto :all

:all
set "TARGET_LABEL=Seluruh repository"
set "TARGET_PATH=."
git add -A
if errorlevel 1 (
    call :fail "Gagal menambahkan perubahan ke staging area."
    goto :failed
)
goto :check_staged

:specific
echo.
echo Masukkan path relatif dari root repository.
echo Contoh: index.html  atau  assets\css\
echo.
set "TARGET_PATH="
set /p "TARGET_PATH=Path file/folder: "
if not defined TARGET_PATH (
    call :warn "Path tidak boleh kosong."
    goto :specific
)

REM Tolak path absolut dan pola yang berpotensi keluar dari root repository.
if "%TARGET_PATH:~1,1%"==":" (
    call :fail "Gunakan path relatif, bukan path absolut."
    goto :specific
)
if "%TARGET_PATH:~0,2%"=="\\" (
    call :fail "Gunakan path relatif, bukan path jaringan."
    goto :specific
)
echo("%TARGET_PATH%" | findstr /c:".." >nul
if not errorlevel 1 (
    call :fail "Path tidak boleh mengandung '..'."
    goto :specific
)

REM Pastikan target ada sebagai file/folder, atau pernah dilacak Git (mis. file terhapus).
if exist "%TARGET_PATH%" goto :specific_valid
if exist "%TARGET_PATH%\NUL" goto :specific_valid
git ls-files --error-unmatch -- "%TARGET_PATH%" >nul 2>&1
if errorlevel 1 (
    call :fail "File atau folder tidak ditemukan di repository."
    goto :specific
)

:specific_valid
set "TARGET_LABEL=%TARGET_PATH%"
git add -A -- "%TARGET_PATH%"
if errorlevel 1 (
    call :fail "Gagal menambahkan target ke staging area."
    goto :failed
)

:check_staged
git diff --cached --quiet
if not errorlevel 1 (
    call :warn "Tidak ada perubahan untuk di-commit pada cakupan yang dipilih."
    goto :exit
)

REM ------------------------------------------------------------
REM TAHAP 3: KETERANGAN COMMIT
REM ------------------------------------------------------------
echo.
call :line
echo Target update : %TARGET_LABEL%
echo.
echo Ringkasan perubahan yang akan di-commit:
git diff --cached --stat
echo.
set "COMMIT_MESSAGE="
set /p "COMMIT_MESSAGE=Keterangan commit: "
if not defined COMMIT_MESSAGE (
    call :fail "Keterangan commit tidak boleh kosong."
    goto :cancel
)

REM ------------------------------------------------------------
REM TAHAP 4: KONFIRMASI
REM ------------------------------------------------------------
echo.
call :line
echo Target  : %TARGET_LABEL%
echo Commit  : %COMMIT_MESSAGE%
echo.
choice /c YT /n /m "Lanjutkan? [Y] Ya / [T] Tidak: "
if errorlevel 2 goto :cancel

REM ------------------------------------------------------------
REM TAHAP 5: COMMIT
REM ------------------------------------------------------------
echo.
call :info "Sedang membuat commit..."
git commit -m "%COMMIT_MESSAGE%"
if errorlevel 1 (
    call :fail "Commit gagal. Push tidak dijalankan."
    goto :failed
)
call :success "COMMIT BERHASIL."

REM ------------------------------------------------------------
REM TAHAP 6: PUSH
REM ------------------------------------------------------------
echo.
call :info "Mengirim commit ke remote repository..."
git push "%REMOTE_NAME%" HEAD
if errorlevel 1 (
    call :fail "Push gagal. Commit tersimpan lokal, tetapi belum terkirim."
    call :info "Jalankan Git Assistant lagi setelah masalah remote diperbaiki."
    goto :failed
)
call :success "PUSH BERHASIL. Commit sudah dikirim ke remote."

REM ------------------------------------------------------------
REM TAHAP 7: LAPORAN FILE YANG ADA DI COMMIT BARU
REM ------------------------------------------------------------
echo.
call :line
call :success "LAPORAN FILE DALAM COMMIT YANG BARU DI-PUSH"
echo.
git diff-tree --root --no-commit-id --name-status -r HEAD
echo.
call :line
echo Tekan sembarang tombol untuk kembali ke menu lebih awal.
<nul set /p "=Kembali ke menu dalam ("
<nul set /p "=%ESC%[s"
set /a "SECONDS_LEFT=60"

:countdown
set "SECONDS_TEXT=0%SECONDS_LEFT%"
set "SECONDS_TEXT=%SECONDS_TEXT:~-2%"
<nul set /p "=%ESC%[u%ESC%[5;92m%SECONDS_TEXT%%ESC%[0m) detik.   "
timeout /t 1 >nul
if errorlevel 1 goto :scope_menu
set /a "SECONDS_LEFT-=1"
if %SECONDS_LEFT% LEQ 0 goto :scope_menu
goto :countdown

:cancel
echo.
call :warn "Proses dibatalkan. Tidak ada commit atau push yang dilakukan."
git restore --staged .
goto :exit

:failed
echo.
call :line
echo Proses dihentikan karena terjadi kesalahan.
echo Tekan sembarang tombol untuk menutup CMD.
pause >nul
goto :exit

:exit
endlocal
exit /b

REM ============================================================
REM FUNGSI TAMPILAN
REM ============================================================
:header
cls
echo.
echo %ESC%[96m============================================================%ESC%[0m
echo %ESC%[96m                       GIT ASSISTANT%ESC%[0m
echo %ESC%[96m============================================================%ESC%[0m
echo.
exit /b

:line
echo %ESC%[90m------------------------------------------------------------%ESC%[0m
exit /b

:success
echo %ESC%[92m[BERHASIL] %~1%ESC%[0m
exit /b

:fail
echo %ESC%[91m[GAGAL] %~1%ESC%[0m
exit /b

:warn
echo %ESC%[93m[PERINGATAN] %~1%ESC%[0m
exit /b

:info
echo %ESC%[96m[INFO] %~1%ESC%[0m
exit /b
