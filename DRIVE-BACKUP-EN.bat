@echo off
setlocal DisableDelayedExpansion
title Robocopy Mirror Backup

:: ============================================================
::  MIRROR BACKUP - Josimar M. (josmr.py)
::  Makes the destination IDENTICAL to the folder containing this .bat.
::  Shows a preview first, then asks for confirmation.
:: ============================================================

set "SOURCE=%~dp0"
set "LOG=%~dp0mirror_log.txt"
set "PREVIEW=%TEMP%\mirror_preview.txt"

echo Detected source:
echo   "%SOURCE%"
echo.

set "DEST="
set /p "DEST=Destination path (e.g. D:\Backup): "
if not defined DEST goto NO_DEST
:: Strip quotes (added when dragging a folder into the window)
set "DEST=%DEST:"=%"
if not defined DEST goto NO_DEST

:: Full paths only: X:\folder or \\server\share\folder
if "%DEST:~1,2%"==":\" goto PATH_OK
if "%DEST:~0,2%"=="\\" goto PATH_OK
echo [ERROR] Enter a full path, such as D:\Backup
goto END

:PATH_OK
:: Reject drive roots and folders that contain each other
powershell -NoProfile -Command "$s=[IO.Path]::GetFullPath($env:SOURCE).TrimEnd('\')+'\'; $d=[IO.Path]::GetFullPath($env:DEST).TrimEnd('\')+'\'; $r=[IO.Path]::GetPathRoot($d).TrimEnd('\')+'\'; if($d -eq $r){exit 2}; $c=[StringComparison]::OrdinalIgnoreCase; if($d.StartsWith($s,$c) -or $s.StartsWith($d,$c)){exit 3}; exit 0"
if errorlevel 4 goto ERR_VALIDATE
if errorlevel 3 goto ERR_NESTED
if errorlevel 2 goto ERR_ROOT
if errorlevel 1 goto ERR_VALIDATE

for %%I in ("%DEST%") do set "DEST=%%~fI"
if "%DEST:~-1%"=="\" set "DEST=%DEST:~0,-1%"

echo.
echo Building preview, nothing is copied or deleted...
robocopy "%SOURCE%." "%DEST%\." /MIR /L /COPY:DAT /R:0 /W:0 /XJ /XD "System Volume Information" "$RECYCLE.BIN" /XF "%LOG%" /NP /LOG:"%PREVIEW%"
if errorlevel 8 goto ERR_PREVIEW

echo.
echo The preview will now open.
echo Lines marked *EXTRA will be DELETED from the destination.
echo Close Notepad to continue.
start "" /wait notepad "%PREVIEW%"

echo.
echo Source     : "%SOURCE%"
echo Destination: "%DEST%"
echo.
set "CONFIRM="
set /p "CONFIRM=Type YES to start the mirror: "
if /I not "%CONFIRM%"=="YES" goto CANCELLED

echo.
echo Copying...
robocopy "%SOURCE%." "%DEST%\." /MIR /COPY:DAT /R:2 /W:5 /MT:8 /XJ /XD "System Volume Information" "$RECYCLE.BIN" /XF "%LOG%" /NP /LOG:"%LOG%" /TEE
set "RC=%errorlevel%"

:: If the source is a drive root, the destination may end up hidden
if "%SOURCE:~3%"=="" attrib -h -s "%DEST%"

echo.
if %RC% GEQ 8 goto ERR_COPY
echo [OK] Mirror finished. Robocopy exit code: %RC%
echo Log: "%LOG%"
goto END

:NO_DEST
echo No destination entered. Cancelling...
goto END
:ERR_ROOT
echo [ERROR] The destination cannot be a drive or share root. Use a folder.
goto END
:ERR_NESTED
echo [ERROR] Source and destination cannot be the same or inside each other.
goto END
:ERR_VALIDATE
echo [ERROR] Could not validate the path. Nothing was done.
goto END
:ERR_PREVIEW
echo [ERROR] Preview failed. Check: "%PREVIEW%"
goto END
:CANCELLED
echo Cancelled. Nothing was copied or deleted.
goto END
:ERR_COPY
echo [ERROR] Some files failed to copy. Exit code: %RC%
echo Check the log: "%LOG%"

:END
echo.
pause