@echo off
REM =============================================================================
REM build.bat – Compila el Proyecto 1 con MASM (ml64) y cl.exe
REM Requiere Visual Studio Developer Command Prompt (x64)
REM =============================================================================

REM Ensamblar el archivo .asm con ml64
ml64 /c /Fo euclid.obj euclid.asm
IF ERRORLEVEL 1 (
    echo ERROR al ensamblar euclid.asm
    exit /b 1
)

REM Compilar el archivo C++
cl /c /EHsc /Fo main.obj main.cpp
IF ERRORLEVEL 1 (
    echo ERROR al compilar main.cpp
    exit /b 1
)

REM Enlazar ambos objetos
link /OUT:inverso.exe euclid.obj main.obj
IF ERRORLEVEL 1 (
    echo ERROR al enlazar
    exit /b 1
)

echo.
echo Compilacion exitosa. Ejecuta: inverso.exe