param([Parameter(Mandatory=$true)][string]$Config, [string]$ResumeTag)
$ErrorActionPreference='Stop'
$installRoot=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $installRoot
$c=Get-Content -LiteralPath $Config -Raw | ConvertFrom-Json
$jp='f7e01d3697148b90a46a97143b177d2362dd48f932deef9856aa3f3ab4d95024'
$en='77ebbf45d9867beb20fd453836efb33048c7cf7580eae73a937f7687753b798d'
function Run($exe,[string[]]$arguments){ & $exe @arguments; if($LASTEXITCODE -ne 0){throw "Process failed ($LASTEXITCODE): $exe"} }
function Step($s){Write-Host "=== $s ==="}
try {
 Write-Host ('Destination received: ['+[string]$c.dest+']')
 Write-Host ('ISO received: ['+[string]$c.iso+']')
 Write-Host ('HD ZIP received: ['+[string]$c.hdzip+']')
 $rawDest=([string]$c.dest).Trim()
 if([string]::IsNullOrWhiteSpace($rawDest) -or $rawDest -notmatch '^[A-Za-z]:\\'){throw 'Select an absolute destination folder, e.g. F:\prueba.'}
 $dest=[IO.Path]::GetFullPath($rawDest).TrimEnd('\')
 if($dest -match '^[A-Za-z]:$'){throw 'Select a folder, not the root of a drive.'}
 if(Test-Path -LiteralPath $dest){if(@(Get-ChildItem -LiteralPath $dest -Force).Count -gt 0){throw 'Choose a new or empty installation folder.'}}
 if($dest -eq $installRoot -or $installRoot.StartsWith($dest+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Choose a separate installation folder.'}
 if($ResumeTag -and $ResumeTag -notmatch '^Namco-Test-[0-9a-f]{10}$'){throw 'Invalid resume tag.'}
 $tag=if($ResumeTag){$ResumeTag}else{'Namco-Test-'+[Guid]::NewGuid().ToString('N').Substring(0,10)}
 $sourceRoot=$installRoot
 $driveRoot=[IO.Path]::GetPathRoot($dest)
 Write-Host ('Destination drive: '+$driveRoot)
 $drive=[IO.DriveInfo]::new($driveRoot)
 $hdBytes=0
 if($c.hd){
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $zip=[IO.Compression.ZipFile]::OpenRead($c.hdzip)
  try{foreach($entry in $zip.Entries){if($entry.FullName -match "(?i)(^|/)replacements/.*\.png$"){$hdBytes+=$entry.Length}}}finally{$zip.Dispose()}
  if(!$hdBytes){throw "No replacement PNG files found in HD ZIP."}
 }
 $required=$hdBytes+3*(Get-Item -LiteralPath $c.iso).Length + 12GB
 if($drive.AvailableFreeSpace -lt $required){throw ('Insufficient free space. Required: {0:N1} GB' -f ($required/1GB))}
 if($ResumeTag){throw 'Resume is not supported in v0.3.'}
 $destParent=[IO.Path]::GetDirectoryName($dest)
 if($destParent -and -not (Test-Path -LiteralPath $destParent)){New-Item -ItemType Directory -Path $destParent -Force | Out-Null}
 $workspace=Join-Path $destParent ('Namco-build-'+[Guid]::NewGuid().ToString('N'))
 $work=Join-Path $installRoot ('installer-work\'+$tag)
 $stage=$dest+'.partial-'+$tag
 if(!$ResumeTag){
 Step '1/7 Verify ISO'
 $hash=(Get-FileHash -LiteralPath $c.iso -Algorithm SHA256).Hash
 if($hash -ne $jp -and $hash -ne $en){throw 'Unknown ISO hash.'}
 if($c.translate -and $hash -ne $jp){throw 'PPF requires Japanese ISO.'}
 Step '2/7 Portable tools and dependencies'
 $ps=Join-Path $PSHOME 'powershell.exe'
 Run $ps @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $installRoot 'scripts\portable.ps1'),'-ForApp')
 . (Join-Path $installRoot 'tools\portable\env.ps1') -Quiet
 New-Item -ItemType Directory -Path $workspace | Out-Null
 foreach($item in 'CMakeLists.txt','LICENSE','app','assets','cmake','host','recomp','runtime','scripts','third_party','patches','tests','server','web'){
  $src=Join-Path $sourceRoot $item
  if(Test-Path -LiteralPath $src){Copy-Item -LiteralPath $src -Destination $workspace -Recurse -Force}
 }
 $installRoot=$workspace
 $work=Join-Path $workspace 'work';New-Item -ItemType Directory -Path $work | Out-Null
 Set-Location -LiteralPath $installRoot
 Run 'bash'  @('scripts/setup.sh','--native-only')
 Step '3/7 Prepare disc'
 $image=Join-Path $work 'disc.iso'
 if($c.translate){Run 'python' @((Join-Path $PSScriptRoot 'NamcoPPF.py'),$c.iso,$c.ppf,$image);$hash=$en}else{Copy-Item -LiteralPath $c.iso -Destination $image}
 if((Get-FileHash -LiteralPath $image -Algorithm SHA256).Hash -ne $hash){throw 'Prepared ISO hash mismatch.'}
 $crc=if($hash -eq $en){'9536E111'}else{'75C01A04'}
 $pnach="patches/SLPS-25505_$crc.pnach"
 if(!(Test-Path -LiteralPath $pnach)){throw "Missing widescreen patch: $pnach"}
 $classic=$tag+'-43';$wide=$tag+'-169';$posix=$image.Replace('\','/')
 Step '4/7 Compile 4:3'
 Run 'bash' @('scripts/port.sh',$classic,$posix,'--native-only')
 Step '5/7 Compile 16:9'
 Run 'bash' @('scripts/port.sh',$wide,$posix,'--native-only','--pnach',$pnach,'--pnach-section','Widescreen 16:9','--widescreen')
 }else{
 $image=Join-Path $work 'disc.iso'
 $classic=$tag+'-43';$wide=$tag+'-169'
 foreach($name in $classic,$wide){if(!(Test-Path -LiteralPath (Join-Path $installRoot "build\native-$name\ps2run.exe") -PathType Leaf)){throw "Missing compiled executable: $name"}}
 $hash=(Get-FileHash -LiteralPath $image -Algorithm SHA256).Hash
 if($hash -ne $jp -and $hash -ne $en){throw 'Prepared ISO hash mismatch.'}
 if($c.translate -and $hash -ne $en){throw 'Expected translated ISO.'}
 if(Test-Path -LiteralPath $stage){$stage=$dest+'.partial-recovery-'+[Guid]::NewGuid().ToString('N')}
 }
 Step '6/7 Assemble standalone game'
 New-Item -ItemType Directory -Path $stage -Force | Out-Null
 Copy-Item -LiteralPath $image -Destination (Join-Path $stage 'disc.iso')
 if($c.hd){
  $hdRoot=Join-Path $stage 'textures\replacements';New-Item -ItemType Directory -Path $hdRoot -Force|Out-Null
  $zip=[IO.Compression.ZipFile]::OpenRead($c.hdzip);$count=0
  try{foreach($entry in $zip.Entries){
   if($entry.FullName -notmatch '(?i)(^|/)replacements/.*\.png$'){continue}
   $name=$entry.Name
   if($name -notmatch '^[a-fA-F0-9-]+(?:realesrgan-x4plus|4x-AnimeSharp)?\.png$'){continue}
   $target=Join-Path $hdRoot $name
   if(Test-Path -LiteralPath $target){throw "Duplicate HD filename: $name"}
   [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$target,$false);$count++
  }}finally{$zip.Dispose()}
  if(!$count){throw 'No compatible HD PNG filenames extracted.'}
  Write-Host "HD PNG files extracted: $count"
 }

 foreach($pair in @(@($classic,'classic','Game43.exe'),@($wide,'wide','Game169.exe'))){
  $name=$pair[0];$g=Join-Path $installRoot "games\$name";$b=Join-Path $installRoot "build\native-$name";$out=Join-Path $stage ('games\'+$pair[1]);New-Item -ItemType Directory -Path $out -Force | Out-Null
  Copy-Item -LiteralPath (Join-Path $b 'ps2run.exe') -Destination (Join-Path $stage $pair[2])
  foreach($item in 'disc','patched','patches.txt','ee-live','vu0','vu1','vu1-live','keys.ini','entries.txt','overlays','programs'){ $src=Join-Path $g $item;if(Test-Path -LiteralPath $src){Copy-Item -LiteralPath $src -Destination $out -Recurse -Force}}
 }
 Copy-Item (Join-Path $installRoot "build\native-$wide\*.dll") -Destination $stage
 Copy-Item -LiteralPath (Join-Path $installRoot 'assets\fonts') -Destination (Join-Path $stage 'fonts') -Recurse
 if(Test-Path (Join-Path $installRoot 'LICENSE')){Copy-Item (Join-Path $installRoot 'LICENSE') $stage}
 $bin=Join-Path $sourceRoot 'tools\portable\llvm-mingw\bin'
 $rc=Join-Path $work 'icon.rc'; '1 ICON "Namco.ico"' | Set-Content -LiteralPath $rc -Encoding ASCII
 Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Namco.ico') -Destination $work
 Push-Location $work
 try{Run (Join-Path $bin 'llvm-windres.exe') @('icon.rc','-O','coff','-o','icon.o')}finally{Pop-Location}
 Run (Join-Path $bin 'x86_64-w64-mingw32-clang++.exe') @('-std=c++17','-O2','-static','-municode','-mwindows',(Join-Path $PSScriptRoot 'NamcoLauncherStandalone.cpp'),(Join-Path $work 'icon.o'),'-o',(Join-Path $stage 'NamcoXCapcom.exe'))
 @'
[Graphics]
AspectRatio=16:9
ResolutionScale=4
Fullscreen=0
PictureLook=4
TextAndMenus=2
OverscanCrop=0
HDTextures=0
'@ | ForEach-Object { $_ -replace 'HDTextures=0',('HDTextures='+[int][bool]$c.hd) } | Set-Content -LiteralPath (Join-Path $stage 'settings.ini') -Encoding ASCII
 foreach($file in 'NamcoXCapcom.exe','Game43.exe','Game169.exe','disc.iso','SDL2.dll','dxcompiler.dll','dxil.dll','games\classic\disc\SLPS_255.05','games\wide\patched\SLPS_255.05','games\wide\patches.txt'){if(!(Test-Path -LiteralPath (Join-Path $stage $file) -PathType Leaf)){throw "Missing output: $file"}}
 Step '7/7 Finalize'
 if(Test-Path -LiteralPath $dest){if(@(Get-ChildItem -LiteralPath $dest -Force).Count -gt 0){throw 'Destination is no longer empty.'};Remove-Item -LiteralPath $dest}
 [IO.Directory]::Move($stage,$dest)
 Set-Location -LiteralPath $sourceRoot
 try{Remove-Item -LiteralPath $workspace -Recurse -Force -ErrorAction Stop}catch{Write-Host ('WARNING: Temporary cleanup failed: '+$workspace)}
 Write-Host 'INSTALLATION COMPLETE';exit 0
}catch{Write-Host ('ERROR: '+$_.Exception.Message);Write-Host ('ERROR TYPE: '+$_.Exception.GetType().FullName);Write-Host ('LOCATION: '+$_.InvocationInfo.PositionMessage);Write-Host ('STACK: '+$_.ScriptStackTrace);exit 1}
