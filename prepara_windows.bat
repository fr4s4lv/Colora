@echo off
REM Compila Colora per Windows e crea:
REM   dist\Colora-Setup.exe        (installer, se Inno Setup 6 e' installato)
REM   dist\Colora-portatile.zip    (versione portatile, non richiede installazione)
REM Requisiti: Flutter, Visual Studio 2022 con "Sviluppo di applicazioni desktop con C++",
REM "Modalita sviluppatore" attiva in Windows; per l'installer: Inno Setup 6 (jrsoftware.org).
cd /d "%~dp0"
call flutter create --platforms=windows --org it.colora --project-name colora .
if errorlevel 1 goto :err
call flutter pub get
if errorlevel 1 goto :err
call flutter build windows --release
if errorlevel 1 goto :err

set REL=build\windows\x64\runner\Release
for %%D in (msvcp140.dll vcruntime140.dll vcruntime140_1.dll) do if exist "%WINDIR%\System32\%%D" copy /y "%WINDIR%\System32\%%D" "%REL%" >nul

if exist dist rmdir /s /q dist
mkdir dist
xcopy /e /i /q "%REL%" "dist\Colora" >nul
type nul > "dist\Colora\portable"
powershell -NoProfile -Command "Compress-Archive -Path 'dist\Colora' -DestinationPath 'dist\Colora-portatile.zip' -Force"
rmdir /s /q "dist\Colora"

set ISCC="%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if exist %ISCC% (
  %ISCC% windows_installer\colora.iss
) else (
  echo Inno Setup 6 non trovato: creata solo la versione portatile.
)
echo.
echo Fatto! Guarda nella cartella dist.
pause
exit /b 0
:err
echo Si e' verificato un errore: copia il messaggio qui sopra e mandalo a Claude.
pause
exit /b 1
