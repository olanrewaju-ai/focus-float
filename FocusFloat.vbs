'' FocusFloat.vbs
'' Silent launcher — opens Focus Float with no CMD window visible.
'' Double-click this file to launch the app.

Dim shell, fso, scriptDir
Set shell = CreateObject("WScript.Shell")
Set fso   = CreateObject("Scripting.FileSystemObject")

scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)

'' Run npm start in the project folder, hidden
shell.Run "cmd /c cd /d """ & scriptDir & """ && npm start", 0, False

Set shell = Nothing
Set fso   = Nothing
