@echo off
chcp 1251 >nul
setlocal

:: ============================================================
:: unblock.cmd - розблокування всіх файлів у поточній папці
:: (та всіх підпапках) - зняття позначки "Заблоковано" (Zone.Identifier)
:: ============================================================


:: Удаляем этот блок
:: set "TARGET=%~1"
:: if "%TARGET%"=="" set "TARGET=%CD%"

:: Определение цели: если передан файл — берем его папку, если папка — берем ее, иначе — текущая папка
if "%~1"=="" (
    set "TARGET=%CD%"
) else if exist "%~1\" (
    set "TARGET=%~f1"
) else (
    set "TARGET=%~dp1"
)
:: Удаляем завершающий слэш, чтобы PowerShell корректно обработал путь
if "%TARGET:~-1%"=="\" set "TARGET=%TARGET:~0,-1%"


echo Розблокування файлів у папці:
echo   %TARGET%
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$path = $env:TARGET;" ^
    "$files = Get-ChildItem -LiteralPath $path -Recurse -File -ErrorAction SilentlyContinue;" ^
    "$total = $files.Count; $wasBlocked = 0; $unblocked = 0; $errors = 0; $unblockedList = @();" ^
    "foreach ($f in $files) {" ^
    "    $stream = Get-Item -LiteralPath $f.FullName -Stream 'Zone.Identifier' -ErrorAction SilentlyContinue;" ^
    "    if ($stream) {" ^
    "        $wasBlocked++;" ^
    "        try {" ^
    "            Unblock-File -LiteralPath $f.FullName -ErrorAction Stop;" ^
    "            $unblocked++;" ^
    "            $relPath = $f.FullName.Substring($path.Length).TrimStart('\');" ^
    "            $unblockedList += $relPath;" ^
    "        } catch {" ^
    "            $errors++;" ^
    "            Write-Host ('Помилка: ' + $f.FullName) -ForegroundColor Red;" ^
    "        }" ^
    "    }" ^
    "};" ^
    "if ($unblockedList.Count -gt 0) {" ^
    "    Write-Host '';" ^
    "    Write-Host 'Розблоковані файли:' -ForegroundColor Green;" ^
    "    foreach ($p in $unblockedList) { Write-Host ('  ' + $p) };" ^
    "};" ^
    "Write-Host '';" ^
    "Write-Host ('Всього файлів перевірено: ' + $total) -ForegroundColor Cyan;" ^
    "Write-Host ('Було заблоковано: ' + $wasBlocked) -ForegroundColor Yellow;" ^
    "Write-Host ('Розблоковано успішно: ' + $unblocked) -ForegroundColor Green;" ^
    "if ($errors -gt 0) { Write-Host ('Помилок: ' + $errors) -ForegroundColor Red };"

:: echo.
:: echo Готово.
:: pause
echo.
echo Готово. Окно закроется через 5 секунд...
timeout /t 5
endlocal
endlocal
