@echo off
::(*_*)::
if "%~1"=="zapret_game_init" (
    call :game_switch_status
    exit /b
)
::(*_*)::
if "%~1"=="zapret_set_ts" (
    call :tcp_enable
    exit /b
)
::(*_*)::
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [Error] Please run this file as Administrator.
    pause
    exit /b
)
::(*_*)::
setlocal enabledelayedexpansion
::(*_*)::
:menu
cls
::(*_*)::
call :game_switch_status
call :ipset_switch_status
::(*_*)::
set "menu_choice=null"
echo ==========================================
echo              ZAPRET MANAGER
echo ==========================================
echo 1. Game filter (%GameFilterStatus%)
echo 2. Ipset filter (%IPsetStatus%)
echo 3. Delete App and Services
echo 4. Hosts update (Recommended)
echo 5. Restore hosts update (Default Windows)
echo 6. Timestamps diagnostics (Quick)
echo 7. Zapret service info (Debug)
echo 8. Discord cache cleaner (All)
echo 9. Network Reset (Default Settings)
echo 10. Check Bypass Status (Discord, YouTube, DNS)
echo 11. Clear DNS Cache (Windows System)
echo 12. Replace Fake (Discord / Game)
echo 13. Download Latest Release (GitHub)
echo 14. Exit
echo ==========================================
set /p menu_choice=Enter option number (1-14): 
::(*_*)::
if "%menu_choice%"=="1" goto game_switch
if "%menu_choice%"=="2" goto ipset_switch
if "%menu_choice%"=="3" goto delete_zapret
if "%menu_choice%"=="4" goto hosts_run
if "%menu_choice%"=="5" goto hosts_undo
if "%menu_choice%"=="6" goto tcp_diagnostics
if "%menu_choice%"=="7" goto service_info
if "%menu_choice%"=="8" goto discord_cache
if "%menu_choice%"=="9" goto zapret_reset
if "%menu_choice%"=="10" goto zapret_test
if "%menu_choice%"=="11" goto flush_dns
if "%menu_choice%"=="12" goto fake_manager
if "%menu_choice%"=="13" goto open_site
if "%menu_choice%"=="14" goto exit
::(*_*)::
goto menu

::(*_*)::
:open_site
start "" "https://github.com/DIMINIRIMOTO/zapret-winws2-ru"
echo.
echo [info] Opening website...
echo.
timeout /t 2 >nul
goto menu

::(*_*)::
:fake_manager
chcp 437 > nul
set "SOURCE_DIR=%~dp0files"
set "LOG_FILE=%~dp0bins\zapret_fake.status"
set "DISCORD_TARGET=ACTIVE_DISCORD_UDP.bin"
set "GAME_TARGET=ACTIVE_GAME_UDP.bin"

if not exist "%SOURCE_DIR%" (
    cls
    echo [Error] Folder "%SOURCE_DIR%" not found.
    pause
    goto menu
)

::(*_*)::
if not exist "%SOURCE_DIR%\%DISCORD_TARGET%" if not exist "%SOURCE_DIR%\%GAME_TARGET%" (
    if exist "%LOG_FILE%" del /f /q "%LOG_FILE%" >nul
)

:fm_menu
cls
set "STATUS_DISCORD=Discord UDP (Voice): [Not selected]"
set "STATUS_GAME=GameFilter UDP: [Not selected]"

::(*_*)::
if exist "%LOG_FILE%" (
    for /f "usebackq delims=" %%A in ("%LOG_FILE%") do (
        set "line=%%A"
        if "!line:~0,19!"=="Discord UDP (Voice)" set "STATUS_DISCORD=!line!"
        if "!line:~0,14!"=="GameFilter UDP" set "STATUS_GAME=!line!"
    )
)

::(*_*)::
if not exist "%SOURCE_DIR%\%DISCORD_TARGET%" set "STATUS_DISCORD=Discord UDP (Voice): [Not selected]"
if not exist "%SOURCE_DIR%\%GAME_TARGET%" set "STATUS_GAME=GameFilter UDP: [Not selected]"

echo ==========================================
echo             Zapret: Change Fake
echo ==========================================
echo Active fakes:
echo %STATUS_DISCORD%
echo %STATUS_GAME%
echo ------------------------------------------
echo 1. Discord UDP (Voice) (%DISCORD_TARGET%)
echo 2. GameFilter UDP (%GAME_TARGET%)
echo 0. Back
echo ==========================================
set "fm_choice="
set /p "fm_choice=Enter option number (0-2): "

if "%fm_choice%"=="0" goto menu
if "%fm_choice%"=="1" set "TARGET_NAME=%DISCORD_TARGET%" & set "SERVICE_LABEL=Discord UDP (Voice)" & goto fm_select
if "%fm_choice%"=="2" set "TARGET_NAME=%GAME_TARGET%" & set "SERVICE_LABEL=GameFilter UDP" & goto fm_select
goto fm_menu

:fm_select
cls
echo ==========================================
echo  Select fake for: %SERVICE_LABEL%
echo ==========================================
set "count=0"
for %%F in ("%SOURCE_DIR%\*.bin") do (
    set "fname=%%~nxF"
    if /i "!fname!" neq "%DISCORD_TARGET%" (
        if /i "!fname!" neq "%GAME_TARGET%" (
            if /i "!fname:~0,3!" neq "tls" (
                set /a count+=1
                set "fake[!count!]=!fname!"
                echo !count!. !fname!
            )
        )
    )
)

if %count%==0 (
    echo [info] No .bin files found in "%SOURCE_DIR%".
    pause
    goto fm_menu
)

echo ------------------------------------------
echo 0. Back
echo ==========================================
set "f_choice="
set /p "f_choice=Select file (0-%count%): "

if "%f_choice%"=="0" goto fm_menu
if not defined fake[%f_choice%] goto fm_select

set "SELECTED_FAKE=!fake[%f_choice%]!"
copy /y "%SOURCE_DIR%\%SELECTED_FAKE%" "%SOURCE_DIR%\%TARGET_NAME%" >nul

if %errorlevel%==0 (
    if "%SERVICE_LABEL%"=="Discord UDP (Voice)" (
        set "STATUS_DISCORD=Discord UDP (Voice): %SELECTED_FAKE%"
    ) else (
        set "STATUS_GAME=GameFilter UDP: %SELECTED_FAKE%"
    )
    (
        echo !STATUS_DISCORD!
        echo !STATUS_GAME!
    ) > "%LOG_FILE%"
    echo.
    echo [info] File %SELECTED_FAKE% copied as %TARGET_NAME%.
    echo [info] Please restart Zapret to apply changes.
) else (
    echo.
    echo [Error] Failed to copy the file.
)
pause
goto fm_menu

::(*_*)::
:flush_dns
ipconfig /flushdns >nul 2>&1
echo.
echo [info] DNS cache successfully cleared.
echo.
pause
goto menu

::(*_*)::
:zapret_test
::(*_*)::
setlocal
::(*_*)::
set "ZAPRET_ACTIVE=0"
tasklist /fi "imagename eq winws.exe" 2>nul | find /i "winws.exe" >nul
if !errorlevel! equ 0 set "ZAPRET_ACTIVE=1"

::(*_*)::
sc query "zapret" 2>nul | find /i "RUNNING" >nul
if !errorlevel! equ 0 set "ZAPRET_ACTIVE=1"

::(*_*)::
if !ZAPRET_ACTIVE! equ 0 (
    echo.
    echo [info] Zapret is not active!
    echo.
    pause
    endlocal
    goto menu
)

::(*_*)::
set "FILE=%~dp0bins\zapret_targets.test"

if not exist "%FILE%" (
    echo.
    echo [info] zapret_targets.test is missing. Please redownload the application.
    echo.
    pause
    endlocal
    goto menu
)

set "OK_CNT=0"
set "ERR_CNT=0"

echo.
echo ============================================================================
echo                         CONNECTION ^& BYPASS CHECK
echo ============================================================================
echo.

for /f "usebackq tokens=1,* delims==" %%A in ("%FILE%") do (
    set "KEY=%%A"
    set "VAL=%%B"

    ::(*_*)::
    set "KEY=!KEY: =!"

    ::(*_*)::
    if defined KEY (
        if not "!KEY:~0,1!"=="#" (
            ::(*_*)::
            set "VAL=!VAL:"=!"
            for /f "tokens=* delims= " %%X in ("!VAL!") do set "VAL=%%X"

            if "!VAL:~0,5!"=="PING:" (
                set "IP=!VAL:~5!"
                call :_zt_CheckPing "!KEY!" "!IP!"
            ) else (
                call :_zt_CheckWeb "!KEY!" "!VAL!"
            )
        )
    )
)

set /a TOTAL_CNT=OK_CNT+ERR_CNT

echo.
echo ============================================================================
echo   Summary: Total: !TOTAL_CNT! ^| OK: !OK_CNT! ^| Errors: !ERR_CNT!
echo ============================================================================
echo.
pause
endlocal
goto menu

:_zt_CheckPing
set "NAME=%~1"
set "HOST=%~2"

::(*_*)::
set "PAD_NAME=!NAME!                     "
set "PAD_NAME=!PAD_NAME:~0,21!"

::(*_*)::
set "PING_VAL="
for /f "tokens=*" %%A in ('ping -n 1 -w 1000 !HOST! 2^>nul ^| findstr /i "TTL="') do (
    for %%B in (%%A) do (
        set "TOK=%%B"
        echo !TOK! | findstr /r "[0-9][mм][sс]" >nul && set "PING_VAL=!TOK!"
    )
)

if defined PING_VAL (
    set /a OK_CNT+=1
    set "NUM="
    for /f "tokens=2 delims==<" %%N in ("!PING_VAL!") do set "NUM=%%N"
    if not defined NUM set "NUM=!PING_VAL!"
    set "NUM=!NUM:ms=!"
    set "NUM=!NUM:мс=!"
    echo   !PAD_NAME!^| Ping: !NUM! ms
) else (
    set /a ERR_CNT+=1
    echo   !PAD_NAME!^| Ping: Timeout
)
exit /b

:_zt_CheckWeb
set "NAME=%~1"
set "URL=%~2"
set "HOST=%~2"
set "HOST=!HOST:https://=!"
set "HOST=!HOST:http://=!"
for /f "tokens=1 delims=/" %%H in ("!HOST!") do set "HOST=%%H"

::(*_*)::
set "PAD_NAME=!NAME!                     "
set "PAD_NAME=!PAD_NAME:~0,21!"

::(*_*)::
set "HTTP_CODE=000"
for /f %%C in ('curl.exe -q --noproxy * -I -s -m 4 --connect-timeout 2 -o NUL -w %%{http_code} --show-error --http1.1 "!URL!" 2^>nul') do set "HTTP_CODE=%%C"

if not "!HTTP_CODE!"=="000" (
    set "HTTP_RES=HTTP:OK"
) else (
    set "HTTP_RES=HTTP:ERROR"
)
set "PAD_HTTP=!HTTP_RES!           "
set "PAD_HTTP=!PAD_HTTP:~0,11!"

::(*_*)::
set "TLS12_CODE=000"
for /f %%C in ('curl.exe -q --noproxy * -I -s -m 4 --connect-timeout 2 -o NUL -w %%{http_code} --show-error --tlsv1.2 --tls-max 1.2 "!URL!" 2^>nul') do set "TLS12_CODE=%%C"

if not "!TLS12_CODE!"=="000" (
    set "TLS12_RES=TLS1.2:OK"
) else (
    set "TLS12_RES=TLS1.2:ERROR"
)
set "PAD_T12=!TLS12_RES!             "
set "PAD_T12=!PAD_T12:~0,13!"

::(*_*)::
set "TLS13_CODE=000"
set "TLS13_ERR="
for /f "delims=" %%C in ('curl.exe -q --noproxy * -I -s -m 4 --connect-timeout 2 -o NUL -w "CODE:%%{http_code}" --show-error --tlsv1.3 --tls-max 1.3 "!URL!" 2^>^&1') do (
    set "LINE=%%C"
    if "!LINE:~0,5!"=="CODE:" (
        set "TLS13_CODE=!LINE:~5!"
    ) else (
        set "TLS13_ERR=!TLS13_ERR! !LINE!"
    )
)

if not "!TLS13_CODE!"=="000" (
    set "TLS13_RES=TLS1.3:OK"
) else (
    echo !TLS13_ERR! | findstr /i /c:"not supported" /c:"does not support" /c:"unsupported" >nul
    if !errorlevel! equ 0 (
        set "TLS13_RES=TLS1.3:UNSUP"
    ) else (
        set "TLS13_RES=TLS1.3:ERROR"
    )
)

set "PAD_T13=!TLS13_RES!             "
set "PAD_T13=!PAD_T13:~0,13!"

::(*_*)::
set "ROW_OK=1"
if "!HTTP_CODE!"=="000" set "ROW_OK=0"
if "!TLS12_CODE!"=="000" set "ROW_OK=0"
if "!TLS13_RES!"=="TLS1.3:ERROR" set "ROW_OK=0"

if "!ROW_OK!"=="1" (
    set /a OK_CNT+=1
) else (
    set /a ERR_CNT+=1
)

::(*_*)::
set "PING_VAL="
for /f "tokens=*" %%A in ('ping -n 1 -w 1000 !HOST! 2^>nul ^| findstr /i "TTL="') do (
    for %%B in (%%A) do (
        set "TOK=%%B"
        echo !TOK! | findstr /r "[0-9][mм][sс]" >nul && set "PING_VAL=!TOK!"
    )
)

if defined PING_VAL (
    set "NUM="
    for /f "tokens=2 delims==<" %%N in ("!PING_VAL!") do set "NUM=%%N"
    if not defined NUM set "NUM=!PING_VAL!"
    set "NUM=!NUM:ms=!"
    set "NUM=!NUM:мс=!"
    set "PING_RES=Ping: !NUM! ms"
) else (
    set "PING_RES=Ping: Timeout"
)

echo   !PAD_NAME!^| !PAD_HTTP!^| !PAD_T12!^| !PAD_T13!^| !PING_RES!
exit /b

::(*_*)::
:zapret_reset
@echo off
netsh winsock reset >nul 2>&1
netsh int ip reset all >nul 2>&1
netsh winhttp reset proxy >nul 2>&1
ipconfig /flushdns >nul 2>&1
::(*_*)::
echo [info] Network has been reset. Please restart your PC.
::(*_*)::
pause
goto menu

::(*_*)::
:discord_cache
chcp 437 > nul
cls
::(*_*)::
set /p answer=Clear Discord cache (All versions)? (YES/NO):
::(*_*)::
if /i "%answer%"=="YES" (
    echo [info] Shutting down all Discord applications...
    taskkill /IM Discord.exe /F >nul 2>&1
    taskkill /IM DiscordPTB.exe /F >nul 2>&1
    taskkill /IM DiscordCanary.exe /F >nul 2>&1
    taskkill /IM DiscordDevelopment.exe /F >nul 2>&1
	::(*_*)::
    echo [info] Waiting for applications to close...
    timeout /t 2 >nul
	::(*_*)::
    echo [info] Clearing cache for all installed Discord versions...
	::(*_*)::
    if exist "%APPDATA%\discord" rd /s /q "%APPDATA%\discord" 2>nul
	::(*_*)::
    if exist "%APPDATA%\discordptb" rd /s /q "%APPDATA%\discordptb" 2>nul
	::(*_*)::
    if exist "%APPDATA%\discordcanary" rd /s /q "%APPDATA%\discordcanary" 2>nul
	::(*_*)::
    if exist "%APPDATA%\discorddevelopment" rd /s /q "%APPDATA%\discorddevelopment" 2>nul
	::(*_*)::
    echo [info] Operation completed.
) else (
    echo [info] Operation canceled.
)
::(*_*)::
pause
goto menu

::(*_*)::
:service_info
chcp 437 > nul
cls
::(*_*)::
echo ===================================================
echo           Zapret: Service Info
echo ===================================================
echo.

reg query "HKLM\SYSTEM\CurrentControlSet\Services\zapret" /s 2>nul

if %errorlevel% neq 0 (
    echo [info] Zapret service not found in the registry.
    echo [info] It may be installed under a different name or deleted.
)

echo.
echo ===================================================
::(*_*)::
pause
goto menu

::(*_*)::
:tcp_diagnostics
chcp 437 > nul
cls
::(*_*)::
netsh interface tcp show global | findstr /i "timestamps" | findstr /i "enabled" > nul
if !errorlevel!==0 (
    echo [info] No errors found.
) else (
    echo [info] Error detected, fixing...
    netsh interface tcp set global timestamps=enabled > nul 2>&1
    if !errorlevel!==0 (
        echo [info] Error fixed successfully.
    ) else (
        echo [info] Error not fixed, please contact support.
    )
)
::(*_*)::
pause
goto menu

::(*_*)::
:tcp_enable
chcp 437 > nul
netsh interface tcp show global | findstr /i "timestamps" | findstr /i "enabled" > nul || netsh interface tcp set global timestamps=enabled > nul 2>&1
exit /b

::(*_*)::
:game_switch_status
chcp 437 > nul
::(*_*)::
set "gameFlagFile=%~dp0bins\game_filter.status"
::(*_*)::
if not exist "%gameFlagFile%" (
    set "GameFilterStatus=disabled"
    set "GameFilterTCP=12"
    set "GameFilterUDP=12"
    exit /b
)
::(*_*)::
set "GameFilterMode="
for /f "usebackq delims=" %%A in ("%gameFlagFile%") do (
    if not defined GameFilterMode set "GameFilterMode=%%A"
)
::(*_*)::
if /i "%GameFilterMode%"=="all" (
    set "GameFilterStatus=enabled [TCP / UDP]"
    set "GameFilterTCP=1024-65535"
    set "GameFilterUDP=1024-65535"
) else if /i "%GameFilterMode%"=="tcp" (
    set "GameFilterStatus=enabled [TCP]"
    set "GameFilterTCP=1024-65535"
    set "GameFilterUDP=12"
) else (
    set "GameFilterStatus=enabled [UDP]"
    set "GameFilterTCP=12"
    set "GameFilterUDP=1024-65535"
)
exit /b

::(*_*)::
:game_switch
chcp 437 > nul
cls
::(*_*)::
echo ==========================================
echo Game filter mode selection:
echo   0. disabled
echo   1. enabled [TCP / UDP]
echo   2. enabled [TCP]
echo   3. enabled [UDP]
echo ==========================================
::(*_*)::
set "GameFilterChoice=0"
set /p "GameFilterChoice=Mode selection (0-3): "
if "%GameFilterChoice%"=="" set "GameFilterChoice=0"
::(*_*)::
if "%GameFilterChoice%"=="0" (
    if exist "%gameFlagFile%" (
        del /f /q "%gameFlagFile%"
    ) else (
        goto menu
    )
) else if "%GameFilterChoice%"=="1" (
    echo all>"%gameFlagFile%"
) else if "%GameFilterChoice%"=="2" (
    echo tcp>"%gameFlagFile%"
) else if "%GameFilterChoice%"=="3" (
    echo udp>"%gameFlagFile%"
) else (
    echo > nul
    pause
    goto menu
	)
::(*_*)::	
echo [info] Changes applied. Please restart the application.
::(*_*)::
pause
goto menu

::(*_*)::
:ipset_switch_status
chcp 437 > nul
::(*_*)::
set "listFile=%~dp0files\ipset-general.txt"
for /f %%i in ('type "%listFile%" 2^>nul ^| find /c /v ""') do set "lineCount=%%i"
::(*_*)::
if !lineCount!==0 (
    set "IPsetStatus=empty"
) else (
    findstr /C:"203.0.113.113/32" "%listFile%" >nul
    if !errorlevel!==0 (
        set "IPsetStatus=disabled"
    ) else (
        set "IPsetStatus=enabled"
    )
)
exit /b

::(*_*)::
:ipset_switch
chcp 437 > nul
cls
::(*_*)::
set "listFile=%~dp0files\ipset-general.txt"
set "backupFile=%listFile%.old"
::(*_*)::
if "%IPsetStatus%"=="enabled" (
    echo [info] Changes applied. Please restart the application.
    if not exist "%backupFile%" (
        ren "%listFile%" "ipset-general.txt.old"
    ) else (
        del /f /q "%backupFile%"
        ren "%listFile%" "ipset-general.txt.old"
    )
    >"%listFile%" (
        echo 203.0.113.113/32
    )
) else if "%IPsetStatus%"=="disabled" (
    echo [info] Changes applied. Please restart the application.
    >"%listFile%" (
    rem CREATE EMPTY FILE.
    )
) else if "%IPsetStatus%"=="empty" (
    echo [info] Changes applied. Please restart the application.
    if exist "%backupFile%" (
        del /f /q "%listFile%"
        ren "%backupFile%" "ipset-general.txt"
    ) else (
        echo [info] Unable to read backup, please redownload the application.
        pause
        goto menu
    )
)
::(*_*)::
pause
goto menu

::(*_*)::
:delete_zapret
@echo off
set SRVCNAME=zapret
net stop "%SRVCNAME%" >nul 2>&1
sc delete "%SRVCNAME%" >nul 2>&1
net stop "WinDivert" >nul 2>&1
sc delete "WinDivert" >nul 2>&1
net stop "WinDivert14" >nul 2>&1
sc delete "WinDivert14" >nul 2>&1
net stop "Monkey" >nul 2>&1
sc delete "Monkey" >nul 2>&1
::(*_*)::
echo [info] Application has been deleted.
::(*_*)::
pause
goto menu

::(*_*)::
:hosts_run
@echo off
::(*_*)::
set "sourceFile=%~dp0bins\hosts_update.run"
set "hostFile=%SystemRoot%\System32\drivers\etc\hosts"
::(*_*)::
if not exist "%sourceFile%" (
    echo Files with new lines not found: %sourceFile%
    goto :EOF
)
::(*_*)::
echo. >> "%hostFile%"
::
for /f "usebackq delims=" %%A in ("%sourceFile%") do (
    findstr /x /c:"%%A" "%hostFile%" >nul
    if errorlevel 1 (
        echo %%A>>"%hostFile%"
    )
)
::(*_*)::
echo [info] Hosts file successfully modified.
::(*_*)::
pause
goto menu

::(*_*)::
:hosts_undo
@echo off
::(*_*)::
setlocal
::(*_*)::
set "hostFile=%SystemRoot%\System32\drivers\etc\hosts"
set "replacementFile=%~dp0bins\hosts_update.undo"
::(*_*)::
if not exist "%replacementFile%" (
    echo Files %replacementFile% not found.
    goto :EOF
)
::(*_*)::
copy /Y "%replacementFile%" "%hostFile%" >nul
::(*_*)::
echo [info] Hosts file restored to default state.
::(*_*)::
pause
goto menu

::(*_*)::
:exit
endlocal
exit /b
