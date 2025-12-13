@echo off
REM Script para actualizar el commit y hacer push automáticamente desde cualquier ubicación

cd /d "C:\Users\braia\Desktop\para convertir\flutter_mobile"

REM Obtener fecha y hora actual en formato YYYY-MM-DD HH:MM
for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set mydate=%%c-%%a-%%b)
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set mytime=%%a:%%b)

set commitmsg=Actualización automática %mydate% %mytime%

echo ========================================
echo   GUARDANDO Y SUBIENDO CAMBIOS A GITHUB
echo ========================================
echo.
echo [1/3] Agregando archivos...
git add .
echo [2/3] Creando commit...
git commit -m "%commitmsg%"
echo [3/3] Subiendo a GitHub...
git push origin main
echo.
echo ========================================
echo   CAMBIOS SUBIDOS EXITOSAMENTE!
echo ========================================
pause
