@echo off
chcp 65001 > nul

:: Проверка прав администратора
net session >nul 2>&1

:: Указываем правильный путь к профилю Google Chrome
set "ParentDir=%LocalAppData%\Google\Chrome\User Data\Default"
set "target1=Code Cache"
set "target2=Cache"


set "FullPath1=%ParentDir%\%target1%"
set "FullPath2=%ParentDir%\%target2%"

if %errorLevel% == 0 (
    echo [УСПЕХ] Права администратора получены.
    goto :admin_start
) else (
    echo [ВНИМАНИЕ] У ВАС НЕТ ПРАВ АДМИНИСТРАТОРА! Перезапуск...
    goto :get_admin
)

:get_admin
    powershell -Command "Start-Process '%~dpnx0' -Verb RunAs"
    exit

:admin_start
    cls
    echo ============================================
    echo           ВЫБЕРИТЕ ЧТО ХОТИТЕ ОЧИСТИТЬ:
    echo ============================================
    echo  1. Корзина
    echo  2. КЭШ ПРОГРАММ
    echo  3. КЭШ ВЕБ-БРАУЗЕРОВ
    echo  4. ВСЁ
    echo  0. ВЫХОД
    echo ============================================
    echo.
    
    :: Запрос ввода у пользователя
    set /p option="Введите номер пункта (1-4) и нажмите Enter: "

    if "%option%"=="0" (
        echo ВЫХОД...
        exit
    )

    if "%option%"=="1" (
        cls
        echo [ПРОЦЕСС] Очистка корзины...
        powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1

        for %%d in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
            if exist "%%d:\$Recycle.Bin" (
                rd /s /q "%%d:\$Recycle.Bin" >nul 2>&1
            )
        )
        echo.
        echo [УСПЕХ] КОРЗИНА УСПЕШНО ОЧИЩЕНА!
        goto :end
    )

    if "%option%"=="2" (
        cls
        echo ОЧИСТКА КЭША...
        echo.
        
        :: Добавлены обязательные пробелы перед скобками
        if not exist "%TEMP%" (
            if not exist "%SystemRoot%" (
                echo [ОШИБКА] ПАПКА Temp НЕ НАЙДЕНА
            )
        )
        
        del /f /s /q "%TEMP%\*.*" 2>nul
        for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" 2>nul

        del /f /s /q "%SystemRoot%\Temp\*.*" 2>nul
        for /d %%p in ("%SystemRoot%\Temp\*") do rmdir /s /q "%%p" 2>nul
        
        echo [УСПЕХ] КЭШ ОЧИЩЕН!
        goto :end
    )

        if "%option%"=="3" (
        cls
        echo ОЧИСТКА КЭША ВЕБ-БРАУЗЕРОВ...
        echo.
        
        :: Сразу проверяем, существует ли первая папка на диске
        if exist "%ParentDir%\%target1%\" (
            if exist "%ParentDir%\%target2%\" (
                rd /s /q "%ParentDir%\%target1%"
                rd /s /q "%ParentDir%\%target2%"
                echo [УСПЕХ] Папки %target1% и %target2% успешно удалены.
                goto :end
            ) else (
                echo [ОШИБКА] ПУТЬ %ParentDir%\%target2% НЕ НАЙДЕН
            )
        ) else (
            echo [ОШИБКА] ПУТЬ %ParentDir%\%target1% НЕ НАЙДЕН
        )
        goto :end
    )


    if "%option%"=="4" (
        cls
        echo ОЧИСТКА ВСЕГО КЭША...
        echo.
        
        :: Очистка корзины
        powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1
        for %%d in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (if exist "%%d:\$Recycle.Bin" rd /s /q "%%d:\$Recycle.Bin" >nul 2>&1)
        
        :: Очистка Temp
        del /f /s /q "%TEMP%\*.*" 2>nul
        for /d %%p in ("%TEMP%\*") do rmdir /s /q "%%p" 2>nul
        del /f /s /q "%SystemRoot%\Temp\*.*" 2>nul
        for /d %%p in ("%SystemRoot%\Temp\*") do rmdir /s /q "%%p" 2>nul
        
        :: Очистка папок из пункта 3 (если target1 равен Default)
        if /I "%target1%"=="Default" (
            rd /s /q "%ParentDir%\%target1%" 2>nul
            rd /s /q "%ParentDir%\%target2%" 2>nul
        )
        
        echo [УСПЕХ] ВСЕ ПУНКТЫ ОЧИЩЕНЫ!
        goto :end
    )

    :: Если введено что-то другое
    echo.
    echo [ОШИБКА] Неверный выбор! Пожалуйста, попробуйте снова.
    pause
    goto :admin_start

:end
    echo.
    echo Нажмите любую клавишу для возврата в меню...
    pause >nul
    goto :admin_start


