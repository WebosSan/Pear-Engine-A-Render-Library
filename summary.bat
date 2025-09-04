@echo off
setlocal enabledelayedexpansion

echo ========================================
echo     EXPERIMENTAL GL ENGINE SUMMARY
echo ========================================
echo.

REM Verificar si existe la carpeta src
if not exist "src" (
    echo Error: Could'nt find src directory
    echo.
    pause
    exit /b 1
)

echo Reading src directory....
echo.

REM Contar archivos .hx
set /a hx_files=0
for /r "src" %%f in (*.hx) do set /a hx_files+=1

REM Contar todos los archivos
set /a total_files=0
for /r "src" %%f in (*) do set /a total_files+=1

REM Contar directorios (excluyendo el directorio actual)
set /a total_dirs=-1
for /d /r "src" %%d in (*) do set /a total_dirs+=1

REM Contar líneas de código en archivos .hx
set /a total_lines=0
for /r "src" %%f in (*.hx) do (
    for /f "usebackq" %%l in ("%%f") do set /a total_lines+=1
)

echo SUMMARY:
echo ==========
echo .hx File:       !hx_files!
echo Amount of files:  !total_files!
echo Directories:        !total_dirs!
echo Line of codes:   !total_lines!
echo.

REM Mostrar distribución por archivos .hx
if !hx_files! gtr 0 (
    echo Lines of each .hx files:
    echo --------------------------------------
    for /r "src" %%f in (*.hx) do (
        set /a file_lines=0
        for /f "usebackq" %%l in ("%%f") do set /a file_lines+=1
        echo %%f - !file_lines! lines
    )
    echo.
)

echo Analisis completado.
pause