@echo off
setlocal DisableDelayedExpansion
title Mirror Backup con Robocopy

:: ============================================================
::  MIRROR BACKUP - Josimar M. (josmr.py)
::  Deja el destino IDENTICO a la carpeta donde esta este .bat.
::  Primero muestra una vista previa y despues pide confirmacion.
:: ============================================================

set "ORIGEN=%~dp0"
set "LOG=%~dp0mirror_log.txt"
set "PREVIA=%TEMP%\mirror_preview.txt"

echo Origen detectado:
echo   "%ORIGEN%"
echo.

set "DESTINO="
set /p "DESTINO=Ruta de destino (ej: D:\Backup): "
if not defined DESTINO goto SIN_DESTINO
:: Quita las comillas (al arrastrar una carpeta a la ventana)
set "DESTINO=%DESTINO:"=%"
if not defined DESTINO goto SIN_DESTINO

:: Solo rutas completas: X:\carpeta o \\servidor\recurso\carpeta
if "%DESTINO:~1,2%"==":\" goto RUTA_OK
if "%DESTINO:~0,2%"=="\\" goto RUTA_OK
echo [ERROR] Escribi una ruta completa, como D:\Backup
goto FIN

:RUTA_OK
:: Rechaza la raiz de un disco y carpetas que se contengan entre si
powershell -NoProfile -Command "$s=[IO.Path]::GetFullPath($env:ORIGEN).TrimEnd('\')+'\'; $d=[IO.Path]::GetFullPath($env:DESTINO).TrimEnd('\')+'\'; $r=[IO.Path]::GetPathRoot($d).TrimEnd('\')+'\'; if($d -eq $r){exit 2}; $c=[StringComparison]::OrdinalIgnoreCase; if($d.StartsWith($s,$c) -or $s.StartsWith($d,$c)){exit 3}; exit 0"
if errorlevel 4 goto ERR_VALIDACION
if errorlevel 3 goto ERR_CONTENIDO
if errorlevel 2 goto ERR_RAIZ
if errorlevel 1 goto ERR_VALIDACION

for %%I in ("%DESTINO%") do set "DESTINO=%%~fI"
if "%DESTINO:~-1%"=="\" set "DESTINO=%DESTINO:~0,-1%"

echo.
echo Generando vista previa, no se copia ni se borra nada...
robocopy "%ORIGEN%." "%DESTINO%\." /MIR /L /COPY:DAT /R:0 /W:0 /XJ /XD "System Volume Information" "$RECYCLE.BIN" /XF "%LOG%" /NP /LOG:"%PREVIA%"
if errorlevel 8 goto ERR_PREVIA

echo.
echo Se va a abrir la vista previa.
echo Las lineas con *EXTRA son las que se BORRARAN del destino.
echo Cerra el Bloc de notas para continuar.
start "" /wait notepad "%PREVIA%"

echo.
echo Origen : "%ORIGEN%"
echo Destino: "%DESTINO%"
echo.
set "CONFIRMA="
set /p "CONFIRMA=Escribi SI para hacer el mirror: "
if /I not "%CONFIRMA%"=="SI" goto CANCELADO

echo.
echo Iniciando copia...
robocopy "%ORIGEN%." "%DESTINO%\." /MIR /COPY:DAT /R:2 /W:5 /MT:8 /XJ /XD "System Volume Information" "$RECYCLE.BIN" /XF "%LOG%" /NP /LOG:"%LOG%" /TEE
set "RC=%errorlevel%"

:: Si el origen es la raiz de un disco, el destino puede quedar oculto
if "%ORIGEN:~3%"=="" attrib -h -s "%DESTINO%"

echo.
if %RC% GEQ 8 goto ERR_COPIA
echo [OK] Mirror terminado. Codigo de robocopy: %RC%
echo Log: "%LOG%"
goto FIN

:SIN_DESTINO
echo No ingresaste ningun destino. Cancelando...
goto FIN
:ERR_RAIZ
echo [ERROR] El destino no puede ser la raiz de un disco o recurso. Usa una carpeta.
goto FIN
:ERR_CONTENIDO
echo [ERROR] Origen y destino no pueden ser iguales ni estar uno dentro del otro.
goto FIN
:ERR_VALIDACION
echo [ERROR] No se pudo validar la ruta. No se hizo nada.
goto FIN
:ERR_PREVIA
echo [ERROR] Fallo la vista previa. Revisa: "%PREVIA%"
goto FIN
:CANCELADO
echo Cancelado. No se copio ni se borro nada.
goto FIN
:ERR_COPIA
echo [ERROR] Hubo fallos en la copia. Codigo: %RC%
echo Revisa el log: "%LOG%"

:FIN
echo.
pause