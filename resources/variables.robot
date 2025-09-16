 *** Variables ***
# Configuración del entorno de testing
${APK_PATH}                     C:\\Users\\smora\\Documents\\poc\\appium-flutter\\app-release 11.apk
${APPIUM_SERVER}               http://127.0.0.1:4723
${DEVICE_NAME}                 emulator-5554
${PLATFORM_NAME}               Android
${PLATFORM_VERSION}            16
${AUTOMATION_NAME}             UiAutomator2

# Directorios
${SCREENSHOTS_DIR}             robot_screenshots
${REPORTS_DIR}                 robot_reports
${LOGS_DIR}                    robot_logs

# Timeouts y esperas
${IMPLICIT_WAIT}               5
${COMMAND_TIMEOUT}             120
${DEFAULT_WAIT}                3s
${SHORT_WAIT}                  1s

# Datos de prueba
${TEST_EMAIL}                  emailFalso@gmail.com
${TEST_USERNAME}               Alejandro.Morales
${TEST_PASSWORD}               Admin123