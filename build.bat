@echo off
setlocal EnableExtensions
title OpenVR Advanced Settings - Official x64-Release build

rem ============================================================
rem  Official build following docs\building.md ("Building on Windows")
rem    1. vcvars64.bat  (MSVC environment)
rem    2. Qt6_DIR       (Qt kit)
rem    3. cmake --preset x64-Release
rem    4. cmake --build --preset x64-Release
rem    5. cmake --install (portable package with MSVC runtime DLLs)
rem  Edit the paths below if a tool is installed somewhere else.
rem ============================================================

set "SRC=Z:\A\OpenVR-AdvancedSettings-master"
set "QT=C:\Qt\6.12.0\msvc2022_64"
set "VS_VCVARS=C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
set "CMAKE_DIR=Z:\A\tools\cmake-4.5.1\bin"
set "NINJA_DIR=C:\Qt\Tools\Ninja"
set "VULKAN_DIR=C:\VulkanSDK\1.4.363.1"

echo [1/5] Checking tool paths...
if not exist "%SRC%\CMakePresets.json" (
    echo   ERROR: source folder not found: %SRC%
    goto :fail
)
if not exist "%VS_VCVARS%" (
    echo   ERROR: vcvars64.bat not found: %VS_VCVARS%
    goto :fail
)
if not exist "%QT%\lib\cmake\Qt6\Qt6Config.cmake" (
    echo   ERROR: Qt 6 kit not found: %QT%
    goto :fail
)
if not exist "%CMAKE_DIR%\cmake.exe" (
    echo   ERROR: CMake 4.1+ not found: %CMAKE_DIR%\cmake.exe
    goto :fail
)
if not exist "%NINJA_DIR%\ninja.exe" (
    echo   ERROR: Ninja not found: %NINJA_DIR%\ninja.exe
    goto :fail
)

rem Locate Vulkan SDK if the hard-coded folder is missing.
if not exist "%VULKAN_DIR%\Bin\glslc.exe" (
    set "VULKAN_DIR="
    for /f "delims=" %%D in ('dir /b /ad /o-n "C:\VulkanSDK" 2^>nul') do (
        if not defined VULKAN_DIR if exist "C:\VulkanSDK\%%D\Bin\glslc.exe" set "VULKAN_DIR=C:\VulkanSDK\%%D"
    )
)
if not defined VULKAN_DIR (
    echo   ERROR: Vulkan SDK not found under C:\VulkanSDK
    goto :fail
)

echo [2/5] Loading MSVC x64 environment...
call "%VS_VCVARS%" >nul
if errorlevel 1 (
    echo   ERROR: failed to load MSVC environment
    goto :fail
)

set "PATH=%CMAKE_DIR%;%NINJA_DIR%;%QT%\bin;%VULKAN_DIR%\Bin;%PATH%"
set "Qt6_DIR=%QT%\lib\cmake\Qt6"
set "CMAKE_PREFIX_PATH=%QT%"
set "VULKAN_SDK=%VULKAN_DIR%"

cd /d "%SRC%"
cmake --version | findstr /b "cmake version"

echo [3/5] Configuring (preset x64-Release)...
cmake --preset x64-Release
if errorlevel 1 goto :fail

echo [4/5] Building (preset x64-Release)...
cmake --build --preset x64-Release
if errorlevel 1 goto :fail

echo [5/5] Creating portable package (out\portable\x64-Release)...
cmake --install "%SRC%\out\build\x64-Release" --config Release
if errorlevel 1 goto :fail

rem Flatten bin + plugins + qml into one folder next to AdvancedSettings.exe.
set "INSTALL_DIR=%SRC%\out\install\x64-Release"
set "FLAT_DIR=%SRC%\out\portable\x64-Release"
if exist "%FLAT_DIR%" rmdir /s /q "%FLAT_DIR%"
mkdir "%FLAT_DIR%"
xcopy "%INSTALL_DIR%\bin\*" "%FLAT_DIR%\" /E /I /Q /Y >nul
if errorlevel 1 goto :fail
xcopy "%INSTALL_DIR%\plugins\*" "%FLAT_DIR%\" /E /I /Q /Y >nul
if errorlevel 1 goto :fail
xcopy "%INSTALL_DIR%\qml" "%FLAT_DIR%\qml\" /E /I /Q /Y >nul
if errorlevel 1 goto :fail
(
    echo [Paths]
    echo Prefix = .
    echo Plugins = .
    echo QmlImports = qml
) > "%FLAT_DIR%\qt.conf"

echo.
echo ============================================================
echo  BUILD SUCCEEDED
echo  Run locally:   %SRC%\out\build\x64-Release\Release\AdvancedSettings.exe
echo  Portable copy: %FLAT_DIR%\AdvancedSettings.exe
echo ============================================================
pause
exit /b 0

:fail
echo.
echo ============================================================
echo  BUILD FAILED - see the messages above
echo ============================================================
pause
exit /b 1
