# Pictures of the demo on the Windows PC, after sp_run.ps1 has built it: into the save folder, splat_show.
#   sp_show.ps1 -Work <folder> [-Scene <name>] [-Seconds 10] [-Stills "1,2.5"] [-Look "x,y,z,yaw,pitch;..."]
# Scene: cubes, slices, flight, dance, fur, scan, spines, marbles or wave; 60 pictures for each second. Look: one picture of the scan from each place
# Started from SSH it makes a task in the desktop session of the user (a game can't open a window otherwise).
param([string]$Work, [string]$Scene = 'scan', [string]$Seconds = '10', [string]$Stills = '', [string]$Look = '', [switch]$Task)
$ErrorActionPreference = 'Stop'
$save = Join-Path $env:LOCALAPPDATA 'GMSplat\splat_show'
if (-not $Task) {
    $cmd = "powershell -NoProfile -WindowStyle Minimized -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Work `"$Work`" -Scene $Scene -Seconds $Seconds -Stills `"$Stills`" -Look `"$Look`" -Task"
    Set-Content "$Work\show.cmd" $cmd -Encoding ascii
    Remove-Item "$Work\show_done.txt" -ErrorAction SilentlyContinue
    schtasks /Create /TN GMSplatShow /TR "$Work\show.cmd" /SC ONCE /ST 23:59 /IT /F | Out-Null
    schtasks /Run /TN GMSplatShow | Out-Null
    for ($i = 0; $i -lt 9000 -and -not (Test-Path "$Work\show_done.txt"); $i++) { Start-Sleep -Milliseconds 400 }
    schtasks /Delete /TN GMSplatShow /F | Out-Null
    Get-Content "$Work\show_done.txt"
    exit
}
Get-ChildItem $save -Filter *.png -ErrorAction SilentlyContinue | Remove-Item -Confirm:$false
$env:GMSPLAT_SHOW = $Scene; $env:GMSPLAT_SECONDS = $Seconds; $env:GMSPLAT_STILLS = $Stills; $env:GMSPLAT_LOOK = $Look
$rt = (Get-ChildItem 'C:\ProgramData\GameMakerStudio2\Cache\runtimes' -Directory | Sort-Object Name | Select-Object -Last 1).FullName
$bin = (Get-ChildItem $Work -Recurse -Filter data.win | Select-Object -First 1).DirectoryName
$run = Get-ChildItem "$rt\windows" -Recurse -Filter Runner.exe | Where-Object { $_.FullName -match 'x64' } | Select-Object -First 1
$p = Start-Process -FilePath $run.FullName -ArgumentList "-game `"$bin\data.win`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(3400000)) { $p.Kill() }
"$((Get-ChildItem $save -Filter *.png).Count) pictures in $save" | Set-Content "$Work\show_done.txt"
