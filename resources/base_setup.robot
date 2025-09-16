*** Settings ***
Library           AppiumLibrary
Library           RequestsLibrary
Library           Process
Library           OperatingSystem
Library           Collections
Variables         variables.robot

*** Keywords ***
Setup Test Environment
    [Documentation]    Configura el entorno de testing una sola vez por suite
    Log    Configurando entorno de testing (UNA SOLA VEZ POR SUITE)
    Create Directory    ${SCREENSHOTS_DIR}
    Create Directory    ${REPORTS_DIR}
    Create Directory    ${LOGS_DIR}

    # Verificar servidor Appium
    Check Appium Server Is Running

    # Verificar APK existe
    Check APK Exists

    # Verificar dispositivo listo
    Check Device Is Ready

    Log    Entorno configurado correctamente

Check Appium Server Is Running
    [Documentation]    Verifica que el servidor Appium esté ejecutándose
    TRY
        Create Session    appium    ${APPIUM_SERVER}    timeout=5
        ${response}=    GET On Session    appium    /status
        Should Be Equal As Integers    ${response.status_code}    200
        Log    Servidor Appium está corriendo en ${APPIUM_SERVER}
    EXCEPT
        Fail    Servidor Appium no disponible en ${APPIUM_SERVER}. Inícialo.
    END

Check APK Exists
    [Documentation]    Verifica que el APK existe en la ruta especificada
    File Should Exist    ${APK_PATH}    APK no encontrado en la ruta: ${APK_PATH}
    Log    APK encontrado: ${APK_PATH}

Check Device Is Ready
    [Documentation]    Verifica que el dispositivo esté listo y autorizado
    Log    Verificando que el dispositivo '${DEVICE_NAME}' esté listo y autorizado...

    FOR    ${i}    IN RANGE    30
        ${result}=    Run Process    adb    devices    shell=True

        ${lines}=    Split To Lines    ${result.stdout}
        FOR    ${line}    IN    @{lines}
            ${contains_device}=    Run Keyword And Return Status    Should Contain    ${line}    ${DEVICE_NAME}
            ${contains_device_status}=    Run Keyword And Return Status    Should Contain    ${line}    device

            IF    ${contains_device} and ${contains_device_status}
                Log    Dispositivo '${DEVICE_NAME}' está en línea y autorizado
                Sleep    2s
                RETURN
            END
        END

        Log    Esperando dispositivo... intento ${i+1}/30
        Sleep    2s
    END

    Fail    CRÍTICO: El dispositivo '${DEVICE_NAME}' no está listo después de 60 segundos. Verifica que el emulador esté corriendo y autorizado.

Open Application With Config
    [Documentation]    Abre la aplicación con la configuración especificada
    Log    Iniciando aplicación móvil...

    &{desired_caps}=    Create Dictionary
    ...    platformName=${PLATFORM_NAME}
    ...    deviceName=${DEVICE_NAME}
    ...    app=${APK_PATH}
    ...    automationName=${AUTOMATION_NAME}
    ...    platformVersion=${PLATFORM_VERSION}
    ...    newCommandTimeout=${COMMAND_TIMEOUT}
    ...    autoGrantPermissions=${True}
    ...    fullReset=${False}
    ...    noReset=${True}

    Open Application    ${APPIUM_SERVER}    &{desired_caps}
    Set Appium Timeout    ${IMPLICIT_WAIT}
    Log    Aplicación iniciada exitosamente

Close Application And Quit
    [Documentation]    Cierra la aplicación y termina el driver
    TRY
        Close Application
        Log    Aplicación cerrada correctamente
    EXCEPT
        Log    No se pudo cerrar la aplicación correctamente
    END

Take Screenshot With Name
    [Documentation]    Toma screenshot con nombre personalizado
    [Arguments]    ${screenshot_name}
    ${timestamp}=    Get Current Date    result_format=%Y%m%d_%H%M%S
    ${test_name}=    Set Variable    ${TEST_NAME}
    ${filename}=    Set Variable    ${test_name}_${screenshot_name}_${timestamp}.png
    ${filepath}=    Join Path    ${SCREENSHOTS_DIR}    ${filename}

    TRY
        Capture Page Screenshot    ${filepath}
        Log    Screenshot guardado: ${filepath}
    EXCEPT
        Log    Error al guardar screenshot '${filename}'
    END

Wait And Log
    [Documentation]    Espera con logging
    [Arguments]    ${seconds}    ${message}=Esperando
    Log    ${message} (${seconds}s)...
    Sleep    ${seconds}s