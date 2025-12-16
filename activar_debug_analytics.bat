@echo off
echo Activando Firebase Analytics Debug Mode...
C:\Users\luisl\AppData\Local\Android\Sdk\platform-tools\adb.exe shell setprop debug.firebase.analytics.app com.example.foodmind_integrador
echo.
echo Modo debug activado!
echo Ahora abre tu app y ve a Firebase Console - DebugView
pause

