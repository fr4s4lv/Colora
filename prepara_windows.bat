@echo off
REM Compila Pictura per Windows e crea:
REM   dist\Pictura-Setup.exe        (installer, se Inno Setup 6 e' installato)
REM   dist\Pictura-portatile.zip    (versione portatile, non richiede installazione)
REM Requisiti: Flutter, Visual Studio 2022 con "Sviluppo di applicazioni desktop con C++",
REM "Modalita sviluppatore" attiva in Windows; per l'installer: Inno Setup 6 (jrsoftware.org).
cd /d "%~dp0"
call flutter create --platforms=windows --org it.colora --project-name colora .
if errorlevel 1 goto :err
powershell -NoProfile -Command "(Get-Content windows/CMakeLists.txt) -replace 'set\(BINARY_NAME \"colora\"\)', 'set(BINARY_NAME \"Pictura\")' | Set-Content windows/CMakeLists.txt"
powershell -NoProfile -Command "(Get-Content windows/runner/main.cpp) -replace 'L\"colora\"', 'L\"Pictura\"' | Set-Content windows/runner/main.cpp"
call flutter pub get
if errorlevel 1 goto :err
call dart run flutter_launcher_icons -f icone_windows.yaml
call flutter build windows --release
if errorlevel 1 goto :err

set REL=build\windows\x64\runner\Release
for %%D in (msvcp140.dll vcruntime140.dll vcruntime140_1.dll) do if exist "%WINDIR%\System32\%%D" copy /y "%WINDIR%\System32\%%D" "%REL%" >nul

if exist dist rmdir /s /q dist
mkdir dist
xcopy /e /i /q "%REL%" "dist\Pictura" >nul
type nul > "dist\Pictura\portable"
powershell -NoProfile -Command "Compress-Archive -Path 'dist\Pictura' -DestinationPath 'dist\Pictura-portatile.zip' -Force"
rmdir /s /q "dist\Pictura"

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
