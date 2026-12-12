@echo off
rem Lanzador Windows para Backup de Equipos Windows en Red Local (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0backup-condenadoapalos.ps1" %*
exit /b %ERRORLEVEL%
