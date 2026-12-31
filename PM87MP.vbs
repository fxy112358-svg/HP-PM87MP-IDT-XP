Option Explicit
Dim sh, dev, devices, prefix, key, count, pin, mute, oldPin, oldMute, alt, answer, target, value, fso, backup, file, os
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
prefix = "HKLM\SYSTEM\CurrentControlSet\"
Sub Fail(msg)
  MsgBox msg, 16, "PM87MP XP audio"
  WScript.Quit 1
End Sub
Function Read(path)
  On Error Resume Next
  Read = sh.RegRead(path)
  If Err.Number <> 0 Then Fail "Cannot read " & path
End Function
Function Put(path, val, kind)
  On Error Resume Next
  sh.RegWrite path, val, kind
  Put = (Err.Number = 0)
End Function
If Left(Read("HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\CurrentVersion"),3) <> "5.1" Then Fail "Requires Windows XP x86."
count = 0
Set devices = GetObject("winmgmts:\\.\root\cimv2").ExecQuery("SELECT * FROM Win32_PnPEntity WHERE PNPDeviceID LIKE 'HDAUDIO%'")
For Each dev In devices
  If InStr(1,dev.PNPDeviceID,"HDAUDIO\FUNC_01&VEN_111D&DEV_76F3&SUBSYS_103C2AF7",1) = 1 Then
    key = Read(prefix & "Enum\" & dev.PNPDeviceID & "\Driver")
    count = count + 1
  End If
Next
If count <> 1 Then Fail "Expected exactly one HP 103C2AF7 IDT device."
If LCase(Left(key,39)) <> "{4d36e96c-e325-11ce-bfc1-08002be10318}\" Then Fail "Unexpected device class."
key = prefix & "Control\Class\" & key & "\"
If Read(key & "DriverVersion") <> "5.10.6427.0" Then Fail "Requires IDT 5.10.6427.0."
pin = key & "Settings\Pin\0B\CfgDflt"
mute = key & "Settings\SlavedHpMutesSpeakers"
oldPin = Read(pin)
oldMute = Read(mute)
alt = Read(key & "Settings\Pin\0B\AltCfg")
If Not IsArray(alt) Or Not IsArray(oldMute) Then Fail "Unexpected registry data."
If UBound(alt) <> 3 Or UBound(oldMute) <> 0 Then Fail "Unexpected binary length."
If alt(0) <> 31 Or alt(1) <> 144 Or alt(2) <> 33 Or alt(3) <> 2 Then Fail "Unexpected alternate pin."
If oldPin <> 44142625 And oldPin <> 35754015 Then Fail "Unknown pin configuration."
If oldMute(0) > 1 Then Fail "Unknown mute setting."
answer = MsgBox("YES = Apply rear green audio fix" & vbCrLf & "NO = Restore stock IDT defaults" & vbCrLf & "CANCEL = Exit without changes",35,"HP PM87MP / XP x86")
If answer = 2 Then WScript.Quit
target = 35754015
value = "00"
If answer = 7 Then
  target = 44142625
  value = "01"
End If
If oldPin = target And oldMute(0) = CInt(value) Then Fail "Already set. No changes made."
backup = fso.BuildPath(fso.GetParentFolderName(WScript.ScriptFullName),fso.GetTempName & ".reg")
Set file = fso.CreateTextFile(backup,False,True)
file.WriteLine "Windows Registry Editor Version 5.00"
file.WriteLine ""
file.WriteLine "[HKEY_LOCAL_MACHINE" & Mid(key,5) & "Settings]"
file.WriteLine """SlavedHpMutesSpeakers""=hex:0" & oldMute(0)
file.WriteLine ""
file.WriteLine "[HKEY_LOCAL_MACHINE" & Mid(key,5) & "Settings\Pin\0B]"
file.WriteLine """CfgDflt""=dword:" & Right("00000000" & Hex(oldPin),8)
file.WriteLine ""
file.Close
If Not Put(pin, target, "REG_DWORD") Then Fail "Write failed. Run as administrator."
If sh.Run("reg.exe add """ & key & "Settings"" /v SlavedHpMutesSpeakers /t REG_BINARY /d " & value & " /f",0,True) <> 0 Then
  Call Put(pin,oldPin,"REG_DWORD")
  Fail "Mute write failed. Check backup: " & backup
End If
oldMute = Read(mute)
If Read(pin) <> target Or oldMute(0) <> CInt(value) Then Fail "Verification failed. Restore " & backup
MsgBox "Verified. Restart XP with volume low." & vbCrLf & "Backup: " & backup,64,"PM87MP"
