# UI-only prototype. Does not install or modify game files.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$root = Split-Path -Parent $PSScriptRoot
$art = Join-Path $root 'assets\artwork'
Add-Type -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Windows.Forms;
public class NamcoBackdrop : Panel {
 public Image[] Art = new Image[0]; public Image Cover; public bool Welcome=true; public int Frame=0; public float Blend=0;
 public NamcoBackdrop(){DoubleBuffered=true; ResizeRedraw=true;}
 void DrawArt(Graphics g,Image im,float alpha){if(im==null)return; int w=Width,h=Height; float s=Math.Max((w*.65f)/im.Width,(float)h/im.Height); int dw=(int)(im.Width*s),dh=(int)(im.Height*s); using(ImageAttributes a=new ImageAttributes()){ColorMatrix m=new ColorMatrix();m.Matrix33=alpha;a.SetColorMatrix(m);g.DrawImage(im,new Rectangle(w-dw,(h-dh)/2,dw,dh),0,0,im.Width,im.Height,GraphicsUnit.Pixel,a);}}
 protected override void OnPaintBackground(PaintEventArgs e){Graphics g=e.Graphics;g.Clear(Color.FromArgb(16,21,33));g.InterpolationMode=InterpolationMode.HighQualityBicubic; if(Width<2||Height<2)return; if(Art.Length>0){DrawArt(g,Art[Frame%Art.Length],1);if(Blend>0)DrawArt(g,Art[(Frame+1)%Art.Length],Blend);} using(LinearGradientBrush b=new LinearGradientBrush(new Rectangle(0,0,Width,Height),Color.FromArgb(255,16,21,33),Color.FromArgb(30,16,21,33),0f)){ColorBlend cb=new ColorBlend();cb.Positions=new float[]{0,.48f,.72f,1};cb.Colors=new Color[]{Color.FromArgb(255,16,21,33),Color.FromArgb(250,16,21,33),Color.FromArgb(100,16,21,33),Color.FromArgb(30,16,21,33)};b.InterpolationColors=cb;g.FillRectangle(b,ClientRectangle);} if(Welcome&&Cover!=null){int h=360,w=(int)(h*(float)Cover.Width/Cover.Height);g.DrawImage(Cover,new Rectangle(Width-w-40,105,w,h));}}
}
'@ -ReferencedAssemblies System.Windows.Forms,System.Drawing
$gold=[Drawing.Color]::FromArgb(240,200,120); $ink=[Drawing.Color]::FromArgb(235,239,245); $muted=[Drawing.Color]::FromArgb(177,190,210); $dark=[Drawing.Color]::FromArgb(26,36,53)
$fonts=New-Object Drawing.Text.PrivateFontCollection
Get-ChildItem (Join-Path $root 'assets\fonts') -Filter '*.ttf' -ErrorAction SilentlyContinue | ForEach-Object {$fonts.AddFontFile($_.FullName)}
$family='Segoe UI'; if($fonts.Families.Count -gt 0){$family=$fonts.Families[0]}
$form=New-Object Windows.Forms.Form; $form.Text='Namco x Capcom PC Edition - UI Preview'; $form.ClientSize=New-Object Drawing.Size(920,620); $form.StartPosition='CenterScreen'; $form.FormBorderStyle='FixedSingle'; $form.MaximizeBox=$false; $form.Font=New-Object Drawing.Font($family,12)
$page=New-Object NamcoBackdrop; $page.Dock='Fill'; $form.Controls.Add($page)
$imgs=@(); foreach($n in 'art1.jpg','art2.jpg','art3.jpg'){ $p=Join-Path $art $n; if(Test-Path $p){$imgs+= [Drawing.Image]::FromFile($p)}}; $page.Art=[Drawing.Image[]]$imgs
$p=Join-Path $art 'cover.jpg'; if(Test-Path $p){$page.Cover=[Drawing.Image]::FromFile($p)}
function Label($text,$x,$y,$w,$h,$size,$color){$c=New-Object Windows.Forms.Label;$c.Text=$text;$c.SetBounds($x,$y,$w,$h);$c.ForeColor=$color;$c.BackColor=[Drawing.Color]::Transparent;$c.Font=New-Object Drawing.Font($family,$size);$page.Controls.Add($c);return $c}
function Button($text,$x,$y,$w,$h){$c=New-Object Windows.Forms.Button;$c.Text=$text;$c.SetBounds($x,$y,$w,$h);$c.FlatStyle='Flat';$c.BackColor=$dark;$c.ForeColor=$gold;$page.Controls.Add($c);return $c}
function Field($x,$y,$w){$c=New-Object Windows.Forms.TextBox;$c.SetBounds($x,$y,$w,30);$c.BackColor=$dark;$c.ForeColor=$ink;$c.ReadOnly=$true;$page.Controls.Add($c);return $c}
function Check($text,$y){$c=New-Object Windows.Forms.CheckBox;$c.Text=$text;$c.SetBounds(35,$y,440,30);$c.BackColor=[Drawing.Color]::Transparent;$c.ForeColor=$ink;$page.Controls.Add($c);return $c}
$title=Label 'NAMCO x CAPCOM' 30 24 650 50 30 $gold
$sub=Label 'PC EDITION / INSTALLER' 35 77 500 30 15 $muted
$footer=Label 'Unofficial fan project - Powered by PS2 Native Recomp | UI preview' 35 580 850 30 10 $muted
$welcome=Label "Welcome to Namco x Capcom PC Edition.`n`nInstall from your own game ISO." 35 155 470 130 18 $ink
$next=Button 'GET STARTED' 35 340 350 50
$controls=@()
$controls+=Label '01 / GAME ISO' 35 120 440 25 14 $gold
$iso=Field 35 150 345; $controls+=$iso; $browse=Button 'Browse...' 390 148 100 34;$controls+=$browse
$controls+=Label 'Original Japanese or English fan-translated ISO.' 35 185 470 25 11 $muted
$status=Label 'No ISO selected' 35 210 470 26 11 $muted;$controls+=$status
$ppf=Check 'Apply English translation (PPF)' 240;$ppf.Enabled=$false;$controls+=$ppf
$controls+=Label 'Only for the original Japanese ISO.' 55 270 440 23 10 $muted
$patch=Field 55 296 325;$patch.Enabled=$false;$controls+=$patch;$pb=Button 'Browse...' 390 294 100 32;$pb.Enabled=$false;$controls+=$pb
$hd=Check 'Install HD textures' 335;$controls+=$hd
$tex=Field 55 370 325;$tex.Enabled=$false;$controls+=$tex;$tb=Button 'Browse...' 390 368 100 32;$tb.Enabled=$false;$controls+=$tb
$controls+=Label '02 / INSTALLATION FOLDER' 35 414 450 25 14 $gold
$dest=Field 35 445 345;$dest.Text='C:\Games\Namco X Capcom PC';$controls+=$dest;$db=Button 'Browse...' 390 443 100 32;$controls+=$db
$install=Button 'INSTALL GAME (PREVIEW)' 35 500 455 50;$install.BackColor=$gold;$install.ForeColor=$dark;$controls+=$install
foreach($c in $controls){$c.Visible=$false}
$next.Add_Click({$welcome.Visible=$false;$next.Visible=$false;$page.Welcome=$false;foreach($c in $controls){$c.Visible=$true};$page.Invalidate($true)})
$browse.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='ISO images (*.iso)|*.iso';if($d.ShowDialog() -eq 'OK'){$iso.Text=$d.FileName;$ppf.Checked=$false;$ppf.Enabled=$false;$status.Text='Checking SHA256...';$status.Refresh();try{$hash=(Get-FileHash -LiteralPath $d.FileName -Algorithm SHA256).Hash;switch($hash){'f7e01d3697148b90a46a97143b177d2362dd48f932deef9856aa3f3ab4d95024' {$status.Text='Japanese version detected';$ppf.Enabled=$true};'77ebbf45d9867beb20fd453836efb33048c7cf7580eae73a937f7687753b798d' {$status.Text='English translated version detected'};default {$status.Text='Unknown ISO - not validated'}}}catch{$status.Text='Unable to read ISO'}};$d.Dispose()})
$ppf.Add_CheckedChanged({$patch.Enabled=$ppf.Checked;$pb.Enabled=$ppf.Checked});$hd.Add_CheckedChanged({$tex.Enabled=$hd.Checked;$tb.Enabled=$hd.Checked})
$pb.Add_Click({$d=New-Object Windows.Forms.OpenFileDialog;$d.Filter='PPF patch (*.ppf)|*.ppf';if($d.ShowDialog() -eq 'OK'){$patch.Text=$d.FileName};$d.Dispose()})
$tb.Add_Click({$d=New-Object Windows.Forms.FolderBrowserDialog;if($d.ShowDialog() -eq 'OK'){$tex.Text=$d.SelectedPath};$d.Dispose()})
$db.Add_Click({$d=New-Object Windows.Forms.FolderBrowserDialog;if($d.ShowDialog() -eq 'OK'){$dest.Text=$d.SelectedPath};$d.Dispose()})
$install.Add_Click({[Windows.Forms.MessageBox]::Show('UI preview only. No game files will be installed.','Namco x Capcom') | Out-Null})
$timer=New-Object Windows.Forms.Timer;$timer.Interval=100;$script:tick=0;$timer.Add_Tick({if($page.Art.Length -lt 2){return};$script:tick++;if($script:tick -ge 80){$page.Frame=($page.Frame+1)%$page.Art.Length;$script:tick=0};$page.Blend=[Math]::Max(0,($script:tick-70)/10.0);if($script:tick -ge 70 -or $script:tick -eq 0){$page.Invalidate($true)}});$timer.Start()
try{[void]$form.ShowDialog()}finally{$timer.Stop();$timer.Dispose();$form.Dispose();foreach($im in $imgs){$im.Dispose()};if($page.Cover){$page.Cover.Dispose()};$fonts.Dispose()}
