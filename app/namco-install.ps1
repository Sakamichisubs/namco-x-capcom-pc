# Functional installation test.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$root = Split-Path -Parent $PSScriptRoot
$art = Join-Path $root 'assets\artwork'
$workerPath = Join-Path $PSScriptRoot 'namco-install-worker.ps1'
Add-Type -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Windows.Forms;
public static class NamcoShape {
 public static GraphicsPath Round(Rectangle r,int radius){GraphicsPath p=new GraphicsPath();int d=Math.Min(radius*2,Math.Min(r.Width,r.Height));p.AddArc(r.X,r.Y,d,d,180,90);p.AddArc(r.Right-d,r.Y,d,d,270,90);p.AddArc(r.Right-d,r.Bottom-d,d,d,0,90);p.AddArc(r.X,r.Bottom-d,d,d,90,90);p.CloseFigure();return p;}
}
public class NamcoButton : Button {
 public NamcoButton(){SetStyle(ControlStyles.UserPaint|ControlStyles.OptimizedDoubleBuffer|ControlStyles.AllPaintingInWmPaint|ControlStyles.SupportsTransparentBackColor,true);FlatStyle=FlatStyle.Flat;}
 protected override void OnPaint(PaintEventArgs e){Graphics g=e.Graphics;g.SmoothingMode=SmoothingMode.AntiAlias;Color bg=BackColor,fg=ForeColor;bool primary=bg.R>180;if(!Enabled){bg=Color.FromArgb(25,32,44);fg=Color.FromArgb(110,120,135);}using(GraphicsPath p=NamcoShape.Round(new Rectangle(1,1,Width-3,Height-3),8))using(SolidBrush b=new SolidBrush(bg))using(Pen pen=new Pen(primary?bg:(Enabled?Color.FromArgb(239,198,116):Color.FromArgb(65,73,88)))){g.FillPath(b,p);g.DrawPath(pen,p);}TextRenderer.DrawText(g,Text,Font,ClientRectangle,fg,TextFormatFlags.HorizontalCenter|TextFormatFlags.VerticalCenter|TextFormatFlags.SingleLine);if(Focused&&ShowFocusCues)ControlPaint.DrawFocusRectangle(g,new Rectangle(5,5,Width-10,Height-10));}
}
public class NamcoField : TextBox {
 public NamcoField(){BorderStyle=BorderStyle.None;AutoSize=false;}
 protected override void OnSizeChanged(EventArgs e){base.OnSizeChanged(e);if(Width>4&&Height>4){using(GraphicsPath p=NamcoShape.Round(new Rectangle(0,0,Width,Height),10)){Region old=Region;Region=new Region(p);if(old!=null)old.Dispose();}}}
}
public class NamcoProgress : Control {
 int val=0; public int Minimum{get;set;} public int Maximum{get;set;} public int Value{get{return val;}set{val=value;Invalidate();}}
 public NamcoProgress(){DoubleBuffered=true;Maximum=7;SetStyle(ControlStyles.SupportsTransparentBackColor,true);BackColor=Color.Transparent;}
 protected override void OnPaint(PaintEventArgs e){Graphics g=e.Graphics;g.SmoothingMode=SmoothingMode.AntiAlias;using(GraphicsPath p=NamcoShape.Round(new Rectangle(0,0,Width-1,Height-1),8))using(SolidBrush b=new SolidBrush(Color.FromArgb(65,73,88)))using(SolidBrush f=new SolidBrush(Color.FromArgb(239,198,116))){g.FillPath(b,p);g.SetClip(p);g.FillRectangle(f,0,0,Width*(float)(val-Minimum)/Math.Max(1,Maximum-Minimum),Height);g.ResetClip();}}
}
public class NamcoBackdrop : Panel {
 public Image[] Art = new Image[0]; public Image Cover; public bool Welcome=true; public int Frame=0; public float Blend=0; public int RightFrame=0; public float RightBlend=0;
 public NamcoBackdrop(){DoubleBuffered=true; ResizeRedraw=true;}
 void DrawArt(Graphics g,Image im,Rectangle r,float alpha){if(im==null)return; float scale=Math.Max((float)r.Width/im.Width,(float)r.Height/im.Height); int dw=(int)(im.Width*scale),dh=(int)(im.Height*scale); GraphicsState state=g.Save();g.SetClip(r);using(ImageAttributes a=new ImageAttributes()){ColorMatrix m=new ColorMatrix();m.Matrix33=alpha;a.SetColorMatrix(m);g.DrawImage(im,new Rectangle(r.X+(r.Width-dw)/2,r.Y+(r.Height-dh)/2,dw,dh),0,0,im.Width,im.Height,GraphicsUnit.Pixel,a);}g.Restore(state);}
 protected override void OnPaintBackground(PaintEventArgs e){Graphics g=e.Graphics;g.Clear(Color.FromArgb(16,21,33));g.InterpolationMode=InterpolationMode.HighQualityBicubic;if(Width<2||Height<2)return;int split=Width*59/100;Rectangle l=new Rectangle(0,0,split,Height),r=new Rectangle(split,0,Width-split,Height);if(Art.Length>0){DrawArt(g,Art[Frame%Art.Length],l,1);DrawArt(g,Art[(Frame+1)%Art.Length],l,Blend);DrawArt(g,Art[RightFrame%Art.Length],r,1);DrawArt(g,Art[(RightFrame+1)%Art.Length],r,RightBlend);}using(SolidBrush shade=new SolidBrush(Color.FromArgb(240,20,27,41)))g.FillRectangle(shade,l);using(SolidBrush shade=new SolidBrush(Color.FromArgb(105,16,21,33)))g.FillRectangle(shade,r);if(Cover!=null){int h=430,w=(int)(h*(float)Cover.Width/Cover.Height),x=split+(r.Width-w)/2,y=112;using(SolidBrush shadow=new SolidBrush(Color.FromArgb(150,0,0,0)))g.FillRectangle(shadow,x+7,y+8,w+12,h+12);using(SolidBrush border=new SolidBrush(Color.FromArgb(239,198,116)))g.FillRectangle(border,x-3,y-3,w+6,h+6);g.DrawImage(Cover,new Rectangle(x,y,w,h));}}
}
'@ -ReferencedAssemblies System.Windows.Forms,System.Drawing
$gold=[Drawing.Color]::FromArgb(239,198,116); $ink=[Drawing.Color]::FromArgb(242,243,245); $muted=[Drawing.Color]::FromArgb(183,201,223); $dark=[Drawing.Color]::FromArgb(25,34,48)
$fonts=New-Object Drawing.Text.PrivateFontCollection
Get-ChildItem (Join-Path $root 'assets\fonts') -Filter '*.ttf' -ErrorAction SilentlyContinue | ForEach-Object {$fonts.AddFontFile($_.FullName)}
$family='Segoe UI'; if($fonts.Families.Count -gt 0){$family=$fonts.Families[0]}
$form=New-Object Windows.Forms.Form; $form.Text='Namco x Capcom PC Edition - Installer v0.7 Beta'; $form.ClientSize=New-Object Drawing.Size(1280,720); $form.StartPosition='CenterScreen'; $form.FormBorderStyle='FixedSingle'; $form.MaximizeBox=$false; $form.Font=New-Object Drawing.Font('Segoe UI',11)
$form.Icon=New-Object Drawing.Icon((Join-Path $PSScriptRoot 'Namco.ico')); $page=New-Object NamcoBackdrop; $page.Welcome=$false; $page.RightFrame=3; $page.Dock='Fill'; $form.Controls.Add($page)
$imgs=@(); foreach($n in 'v05-art1.jpg','v05-art2.jpg','v05-art3.jpg','v05-art4.jpg','v05-art5.jpg','v05-art6.jpg'){ $p=Join-Path $art $n; if(Test-Path $p){$imgs+= [Drawing.Image]::FromFile($p)}}; $page.Art=[Drawing.Image[]]$imgs
$p=Join-Path $art 'v05-cover.jpg'; if(Test-Path $p){$page.Cover=[Drawing.Image]::FromFile($p)}
function Label($text,$x,$y,$w,$h,$size,$color){$c=New-Object Windows.Forms.Label;$c.Text=$text;$c.SetBounds($x,$y,$w,$h);$c.ForeColor=$color;$c.BackColor=[Drawing.Color]::Transparent;$c.Font=New-Object Drawing.Font('Segoe UI',$size);$page.Controls.Add($c);return $c}
function Button($text,$x,$y,$w,$h){$c=New-Object NamcoButton;$c.Text=$text;$c.SetBounds($x,$y,$w,$h);$c.FlatStyle='Flat';$c.BackColor=$dark;$c.Font=New-Object Drawing.Font('Segoe UI',10,[Drawing.FontStyle]::Regular);$c.ForeColor=$gold;$page.Controls.Add($c);return $c}
function Field($x,$y,$w){$c=New-Object NamcoField;$c.SetBounds($x,$y,$w,30);$c.Font=New-Object Drawing.Font('Segoe UI',11);$c.BackColor=$dark;$c.ForeColor=$ink;$c.ReadOnly=$true;$page.Controls.Add($c);return $c}
function Check($text,$y){$c=New-Object Windows.Forms.CheckBox;$c.Text=$text;$c.SetBounds(35,$y,675,30);$c.BackColor=[Drawing.Color]::Transparent;$c.ForeColor=$ink;$c.Font=New-Object Drawing.Font('Segoe UI',11);$page.Controls.Add($c);return $c}
$title=Label 'NAMCO x CAPCOM' 30 24 480 50 30 $gold;$title.Font=New-Object Drawing.Font($family,30,[Drawing.FontStyle]::Bold)
$sub=Label 'PC EDITION / INSTALLER' 35 77 500 30 15 $muted
$coverTitle=Label 'NAMCO x CAPCOM' 810 560 410 35 17 $gold;$coverTitle.TextAlign='MiddleCenter'
$coverSub=Label '2005 / PLAYSTATION 2' 810 598 410 28 12 $ink;$coverSub.TextAlign='MiddleCenter'
$credits=Label 'Developed and tested using PS2 Native Recomp, behonArt HD and TransGen translation.' 35 658 710 22 9 $muted
$footer=Label 'Credit to their respective creators. | Unofficial fan project | v0.7 Beta' 35 681 710 30 9 $muted
$welcome=Label "Welcome to Namco x Capcom PC Edition.`n`nInstall from your own game ISO." 35 155 470 130 18 $ink
$next=Button 'GET STARTED' 35 340 350 50
$controls=@()
$isoHeading=Label '01 / GAME ISO' 35 120 660 25 14 $gold;$controls+=$isoHeading
$iso=Field 35 150 550; $controls+=$iso; $browse=Button 'Browse...' 600 148 110 34;$controls+=$browse
$isoHint=Label 'Original Japanese or English fan-translated ISO.' 35 185 675 25 11 $muted;$controls+=$isoHint
$status=Label 'No ISO selected' 35 210 675 26 11 $muted;$controls+=$status
$optional=Label '02 / OPTIONAL RESOURCES' 35 239 675 25 14 $gold;$controls+=$optional
$ppf=Check 'Apply English translation (PPF)' 267;$ppf.Enabled=$false;$controls+=$ppf
$ppfHint=Label 'Only if you install the Japanese ISO.' 55 295 650 23 11 $muted;$controls+=$ppfHint
$patch=Field 55 320 530;$patch.Enabled=$false;$controls+=$patch;$pb=Button 'Browse...' 600 318 110 32;$pb.Enabled=$false;$controls+=$pb
$hd=Check 'Install original PCSX2 HD pack (ZIP)' 355;$hd.Enabled=$true;$controls+=$hd
$hdHint=Label "Tested with behonArt's original HD pack only." 55 383 650 24 11 $muted;$controls+=$hdHint
$tex=Field 55 408 530;$tex.Enabled=$false;$controls+=$tex;$tb=Button 'Browse...' 600 406 110 32;$tb.Enabled=$false;$controls+=$tb
$destHeading=Label '03 / INSTALLATION FOLDER' 35 452 675 25 14 $gold;$controls+=$destHeading
$dest=Field 35 482 550;$dest.Text='C:\Games\Namco X Capcom PC';$controls+=$dest;$db=Button 'Browse...' 600 480 110 32;$controls+=$db
$install=Button 'INSTALL GAME' 35 545 675 52;$install.BackColor=$gold;$install.ForeColor=$dark;$controls+=$install
$welcome.Visible=$false;$next.Visible=$false
$next.Add_Click({$welcome.Visible=$false;$next.Visible=$false;$page.Welcome=$false;foreach($c in $controls){$c.Visible=$true};$page.Invalidate($true)})
$browse.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='ISO images (*.iso)|*.iso';if($d.ShowDialog() -eq 'OK'){$iso.Text=$d.FileName;$ppf.Checked=$false;$ppf.Enabled=$false;$script:isoStatus='Checking SHA256...';UpdateLanguage;$status.Refresh();try{$hash=(Get-FileHash -LiteralPath $d.FileName -Algorithm SHA256).Hash;switch($hash){'f7e01d3697148b90a46a97143b177d2362dd48f932deef9856aa3f3ab4d95024' {$script:isoStatus='Japanese version detected';$ppf.Enabled=$true};'77ebbf45d9867beb20fd453836efb33048c7cf7580eae73a937f7687753b798d' {$script:isoStatus='English translated version detected'};default {$script:isoStatus='Unknown ISO - not validated'}}}catch{$script:isoStatus='Unable to read ISO'};UpdateLanguage};$d.Dispose()})
$ppf.Add_CheckedChanged({$patch.Enabled=$ppf.Checked;$pb.Enabled=$ppf.Checked});$hd.Add_CheckedChanged({$tex.Enabled=$hd.Checked;$tb.Enabled=$hd.Checked})
$pb.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='PPF patch (*.ppf)|*.ppf';if($d.ShowDialog() -eq 'OK'){$patch.Text=$d.FileName};$d.Dispose()})
$tb.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='HD texture ZIP (*.zip)|*.zip';if($d.ShowDialog() -eq 'OK'){$tex.Text=$d.FileName};$d.Dispose()})
$db.Add_Click({$d=New-Object Windows.Forms.FolderBrowserDialog;if($d.ShowDialog() -eq 'OK'){$dest.Text=$d.SelectedPath};$d.Dispose()})
$logbox=New-Object Windows.Forms.TextBox;$logbox.Multiline=$true;$logbox.ReadOnly=$true;$logbox.ScrollBars='Vertical';$logbox.BackColor=$dark;$logbox.ForeColor=$ink;$logbox.Font=New-Object Drawing.Font('Consolas',10);$logbox.SetBounds(35,230,675,290);$page.Controls.Add($logbox);$logbox.Visible=$false
$progress=Label 'Installing...' 35 120 675 35 16 $gold;$progress.Visible=$false
$bar=New-Object NamcoProgress;$bar.SetBounds(35,160,675,18);$bar.Minimum=0;$bar.Maximum=7;$page.Controls.Add($bar);$bar.Visible=$false
$toggleLog=Button 'Show installation log v' 35 190 270 34;$toggleLog.Visible=$false
$toggleLog.Add_Click({$logbox.Visible=!$logbox.Visible;if($script:complete){foreach($q in $quick){$q.Visible=!$logbox.Visible}};if($logbox.Visible){ $toggleLog.Text=(Tr 'Hide installation log ^');$logbox.SelectionStart=$logbox.TextLength;$logbox.ScrollToCaret()}else{ $toggleLog.Text=(Tr 'Show installation log v')};$page.Invalidate($true)})
$play=Button 'PLAY GAME' 35 570 675 45;$play.Visible=$false;$play.BackColor=$gold;$play.ForeColor=$dark
$folder=Button 'OPEN GAME FOLDER' 35 622 310 35;$folder.Visible=$false
$folder.Add_Click({Start-Process -FilePath (Join-Path $env:WINDIR 'explorer.exe') -ArgumentList ('"'+$script:target+'"')})
$shortcut=Button 'CREATE DESKTOP SHORTCUT' 355 622 355 35;$shortcut.Visible=$false
$back=Button 'BACK' 35 570 220 45;$back.Visible=$false
$quick=@();$quick+=Label 'QUICK CONTROLS' 35 230 675 32 17 $gold
$i=0;foreach($line in @('F1    Open quick menu','F2    Change picture look','F3    Toggle HD textures ON / OFF','F5    Quick save','F8    Quick load','F11   Toggle fullscreen')){$quick+=Label $line 45 (275+38*$i) 650 32 14 $ink;$i++};foreach($q in $quick){$q.Visible=$false}
$script:complete=$false
$script:child=$null
$poll=New-Object Windows.Forms.Timer;$poll.Interval=1000
$poll.Add_Tick({
 if(!$script:child){return}
 try{ $lines=@(Get-Content -LiteralPath $script:outlog -Tail 100 -ErrorAction SilentlyContinue);$err=@(Get-Content -LiteralPath $script:errlog -Tail 15 -ErrorAction SilentlyContinue);$text=($lines+$err) -join "`r`n";if($logbox.Text -ne $text){$logbox.Text=$text;$logbox.SelectionStart=$logbox.TextLength;$logbox.ScrollToCaret()};$last=$lines | Where-Object {$_ -like '===*'} | Select-Object -Last 1;if($last){$script:progressText=$last.Trim([char[]]'= ');if($script:progressText -match '^(\d+)/7\b'){$bar.Value=[Math]::Min(7,[int]$Matches[1])}} ;UpdateLanguage }catch{}
 if($script:child.HasExited){$poll.Stop();$script:child.WaitForExit();$ok= (Test-Path -LiteralPath (Join-Path $script:target 'NamcoXCapcom.exe') -PathType Leaf) -and [bool](Get-Content -LiteralPath $script:outlog -Tail 20 | Where-Object {$_ -eq 'INSTALLATION COMPLETE'});$script:child.Dispose();$script:child=$null;if($ok){$script:complete=$true;foreach($q in $quick){$q.Visible=$true};$script:progressText='Installation complete';$bar.Value=7;$play.Visible=$true;$folder.Visible=$true;$shortcut.Visible=$true;$logbox.Visible=$false; $toggleLog.Text=(Tr 'Show installation log v')}else{$script:progressText='Installation failed - see log';$logbox.Visible=$true; $toggleLog.Text=(Tr 'Hide installation log ^');$back.Visible=$true};UpdateLanguage}
})
$back.Add_Click({$script:progressText='Installing...';$back.Visible=$false;$logbox.Visible=$false;$progress.Visible=$false;$bar.Visible=$false;$toggleLog.Visible=$false;foreach($c in $controls){$c.Visible=$true}})
$play.Add_Click({Start-Process -FilePath (Join-Path $script:target 'NamcoXCapcom.exe') -WorkingDirectory $script:target})
$shortcut.Add_Click({try{$s=New-Object -ComObject WScript.Shell;$link=$s.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Namco x Capcom PC.lnk'));$link.TargetPath=Join-Path $script:target 'NamcoXCapcom.exe';$link.WorkingDirectory=$script:target;$link.IconLocation=$link.TargetPath+',0';$link.Save();$script:shortcutCreated=$true;UpdateLanguage}catch{[Windows.Forms.MessageBox]::Show($_.Exception.Message)|Out-Null}})
$form.Add_FormClosing({param($sender,$e) if($script:child -and !$script:child.HasExited){$e.Cancel=$true;[Windows.Forms.MessageBox]::Show((Tr 'Please wait until the build finishes.'))|Out-Null}})
$install.Add_Click({try{
 if($script:isoStatus -notin @('Japanese version detected','English translated version detected')){throw 'Select a recognized ISO first.'}
 if($ppf.Checked -and !(Test-Path -LiteralPath $patch.Text -PathType Leaf)){throw 'Select the PPF file.'}
 if($hd.Checked -and !(Test-Path -LiteralPath $tex.Text -PathType Leaf)){throw 'Select the HD texture ZIP.'}
 if(Test-Path -LiteralPath $dest.Text){if(@(Get-ChildItem -LiteralPath $dest.Text -Force).Count -gt 0){throw 'Select a new or empty destination folder.'}}
 $script:target=$dest.Text;$run=Join-Path $root ('installer-logs\'+[Guid]::NewGuid().ToString('N'));New-Item -ItemType Directory -Path $run -Force|Out-Null
 $config=Join-Path $run 'config.json';@{iso=$iso.Text;translate=$ppf.Checked;ppf=$patch.Text;dest=$dest.Text;hd=$hd.Checked;hdzip=$tex.Text}|ConvertTo-Json|Set-Content -LiteralPath $config -Encoding UTF8
 $script:outlog=Join-Path $run 'install.log';$script:errlog=Join-Path $run 'errors.log'
 $args0='-NoProfile -ExecutionPolicy Bypass -File "'+$workerPath+'" -Config "'+$config+'"'
 $script:child=Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList $args0 -WorkingDirectory $root -RedirectStandardOutput $script:outlog -RedirectStandardError $script:errlog -WindowStyle Hidden -PassThru
 foreach($c in $controls){$c.Visible=$false};$logbox.Clear();$logbox.Visible=$false; $toggleLog.Text=(Tr 'Show installation log v');$toggleLog.Visible=$true;$bar.Value=0;$bar.Visible=$true;$progress.Visible=$true;$script:progressText='Starting installation...';UpdateLanguage;$poll.Start()
}catch{[Windows.Forms.MessageBox]::Show((Tr $_.Exception.Message),(Tr 'Installation'))|Out-Null}})

$script:language="en"
$script:isoStatus="No ISO selected"
$script:progressText="Installing..."
$script:shortcutCreated=$false
$script:dictionary=@{
'PC EDITION / INSTALLER'='EDICIÓN PC / INSTALADOR'
'01 / GAME ISO'='01 / ISO DEL JUEGO'
'Original Japanese or English fan-translated ISO.'='ISO japonesa original o traducida al inglés.'
'02 / OPTIONAL RESOURCES'='02 / RECURSOS OPCIONALES'
'Apply English translation (PPF)'='Aplicar traducción al inglés (PPF)'
'Only if you install the Japanese ISO.'='Solo si instalas la ISO japonesa.'
'Install original PCSX2 HD pack (ZIP)'='Instalar paquete HD original de PCSX2 (ZIP)'
'Tested with behonArt''s original HD pack only.'='Probado únicamente con el paquete HD original de behonArt.'
'03 / INSTALLATION FOLDER'='03 / CARPETA DE INSTALACIÓN'
'Browse...'='Examinar...'
'INSTALL GAME'='INSTALAR JUEGO'
'No ISO selected'='Ninguna ISO seleccionada'
'Checking SHA256...'='Comprobando SHA256...'
'Japanese version detected'='Versión japonesa detectada'
'English translated version detected'='Versión inglesa detectada'
'Unknown ISO - not validated'='ISO desconocida - no validada'
'Unable to read ISO'='No se pudo leer la ISO'
'Installing...'='Instalando...'
'Starting installation...'='Iniciando instalación...'
'Installation complete'='Instalación completada'
'Installation failed - see log'='Error de instalación - ver registro'
'Show installation log v'='Mostrar registro v'
'Hide installation log ^'='Ocultar registro ^'
'PLAY GAME'='JUGAR'
'OPEN GAME FOLDER'='ABRIR CARPETA DEL JUEGO'
'CREATE DESKTOP SHORTCUT'='CREAR ACCESO DIRECTO'
'SHORTCUT CREATED'='ACCESO DIRECTO CREADO'
'BACK'='VOLVER'
'QUICK CONTROLS'='CONTROLES RÁPIDOS'
'F1    Open quick menu'='F1    Abrir menú rápido'
'F2    Change picture look'='F2    Cambiar estilo de imagen'
'F3    Toggle HD textures ON / OFF'='F3    Activar / desactivar texturas HD'
'F5    Quick save'='F5    Guardado rápido'
'F8    Quick load'='F8    Carga rápida'
'F11   Toggle fullscreen'='F11   Pantalla completa'
'Developed and tested using PS2 Native Recomp, behonArt HD and TransGen translation.'='Desarrollado y probado con PS2 Native Recomp, HD de behonArt y traducción de TransGen.'
'Credit to their respective creators. | Unofficial fan project | v0.7 Beta'='Créditos a sus respectivos creadores. | Proyecto no oficial | v0.7 Beta'
'Please wait until the build finishes.'='Espera a que termine la compilación.'
'Select a recognized ISO first.'='Selecciona primero una ISO reconocida.'
'Select the PPF file.'='Selecciona el archivo PPF.'
'Select the HD texture ZIP.'='Selecciona el ZIP de texturas HD.'
'Select a new or empty destination folder.'='Selecciona una carpeta nueva o vacía.'
'Installation'='Instalación'
'1/7 Verify ISO'='1/7 Verificar ISO'
'2/7 Portable tools and dependencies'='2/7 Herramientas portátiles y dependencias'
'3/7 Prepare disc'='3/7 Preparar disco'
'4/7 Compile 4:3'='4/7 Compilar 4:3'
'5/7 Compile 16:9'='5/7 Compilar 16:9'
'6/7 Assemble standalone game'='6/7 Preparar juego independiente'
'7/7 Finalize'='7/7 Finalizar'
}
$languageButton=Button 'English / Español' 520 35 190 34
$languageButton.BringToFront()
$staticControls=@($sub,$isoHeading,$isoHint,$optional,$ppf,$ppfHint,$hd,$hdHint,$destHeading,$browse,$pb,$tb,$db,$install,$credits,$footer,$play,$folder,$back)+$quick
$staticText=@($staticControls | ForEach-Object {$_.Text})
function Tr([string]$value){if($script:language -eq 'es' -and $script:dictionary.ContainsKey($value)){return $script:dictionary[$value]};return $value}
function UpdateLanguage {
 for($j=0;$j -lt $staticControls.Count;$j++){$staticControls[$j].Text=Tr $staticText[$j]}
 $status.Text=Tr $script:isoStatus
 $progress.Text=Tr $script:progressText
 $toggleLog.Text=Tr $(if($logbox.Visible){'Hide installation log ^'}else{'Show installation log v'})
 $shortcut.Text=Tr $(if($script:shortcutCreated){'SHORTCUT CREATED'}else{'CREATE DESKTOP SHORTCUT'})
 $form.Text=if($script:language -eq 'es'){'Namco x Capcom PC Edition - Instalador v0.7 Beta'}else{'Namco x Capcom PC Edition - Installer v0.7 Beta'}
}
$languageButton.Add_Click({$script:language=if($script:language -eq 'en'){'es'}else{'en'};UpdateLanguage})
UpdateLanguage

$timer=New-Object Windows.Forms.Timer;$timer.Interval=100;$script:tick=0;$script:rightTick=50;$timer.Add_Tick({if($page.Art.Length -lt 2){return};$script:tick++;$script:rightTick++;if($script:tick -ge 100){$page.Frame=($page.Frame+1)%$page.Art.Length;$script:tick=0};if($script:rightTick -ge 100){$page.RightFrame=($page.RightFrame+1)%$page.Art.Length;$script:rightTick=0};$page.Blend=[Math]::Max(0,($script:tick-90)/10.0);$page.RightBlend=[Math]::Max(0,($script:rightTick-90)/10.0);if($script:tick -ge 90 -or $script:tick -eq 0 -or $script:rightTick -ge 90 -or $script:rightTick -eq 0){$page.Invalidate($true)}});$timer.Start()
try{[void]$form.ShowDialog()}finally{$timer.Stop();$timer.Dispose();$form.Dispose();foreach($im in $imgs){$im.Dispose()};if($page.Cover){$page.Cover.Dispose()};$fonts.Dispose()}
