param([ValidateSet('Check','Install')][string]$Mode='Check', [version]$Current, [int]$OwnerId)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
$feed=$env:NEURALCORD_RELEASE_FEED
if (!$feed) { $feed=$env:AMBACROD_RELEASE_FEED }
if (!$feed) { $feed='https://github.com/TofuuCheers/neuralcord/releases/latest/download' }
$remote=$feed -match '^https://'
$staging=$null
$ownerClosed=$false
$app=Join-Path $PSScriptRoot 'NeuralCord.exe'
if (!(Test-Path -LiteralPath $app)) { $app=Join-Path $PSScriptRoot 'AMBACROD.exe' }
function Get-ReleaseFile($name,$destination) {
    if ($remote) {
        $uri=$feed.TrimEnd('/')+'/'+$name
        Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $destination -TimeoutSec 90
    } else {
        Copy-Item -LiteralPath (Join-Path $feed $name) -Destination $destination
    }
}
try {
    $installedVersionFile=Join-Path $PSScriptRoot 'package-version.txt'
    if (Test-Path -LiteralPath $installedVersionFile) {
        $packageVersion=[version]([IO.File]::ReadAllText($installedVersionFile).Trim())
        if ($packageVersion -gt $Current) { $Current=$packageVersion }
    }
    $staging=Join-Path ([IO.Path]::GetTempPath()) ('NeuralCord-update-'+[guid]::NewGuid())
    [void][IO.Directory]::CreateDirectory($staging)
    $manifest=Join-Path $staging 'release.json'
    Get-ReleaseFile 'release.json' $manifest
    $r=Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
    if ($r.version -notmatch '^\d+\.\d+\.\d+\.\d+$' -or $r.sha256 -cnotmatch '^[0-9a-f]{64}$') { throw 'Format rilis tidak valid.' }
    $payload=[Text.Encoding]::UTF8.GetBytes("AMBACROD $($r.version) $($r.sha256)")
    $rsa=[Security.Cryptography.RSA]::Create()
    $rsa.FromXmlString([IO.File]::ReadAllText((Join-Path $PSScriptRoot 'release-public.xml')))
    if (!$rsa.VerifyData($payload,[Convert]::FromBase64String($r.signature),'SHA256',[Security.Cryptography.RSASignaturePadding]::Pkcs1)) {throw 'Tanda tangan rilis tidak valid.'}
    if ([version]$r.version -le $Current) { Write-Output "Paket NeuralCord $Current sudah yang terbaru."; exit 0 }
    if ($Mode -eq 'Check') { Write-Output "Versi $($r.version) tersedia."; exit 10 }
    $setup=Join-Path $staging 'NeuralCord-Setup.exe'
    Get-ReleaseFile 'NeuralCord-Setup.exe' $setup
    $guard=[IO.File]::Open($setup,'Open','Read','Read')
    if ((Get-FileHash -InputStream $guard -Algorithm SHA256).Hash -ine $r.sha256) {throw 'Isi installer tidak cocok dengan rilis yang ditandatangani.'}
    $owner=Get-Process -Id $OwnerId
    if ($owner.Path -ine $app) {throw 'Lokasi aplikasi yang berjalan berbeda.'}
    Add-Type -Name Tray -Namespace Ambacrod -MemberDefinition @"
[System.Runtime.InteropServices.DllImport("user32",CharSet=System.Runtime.InteropServices.CharSet.Unicode)] public static extern System.IntPtr FindWindow(string name,System.IntPtr title);
[System.Runtime.InteropServices.DllImport("user32",CharSet=System.Runtime.InteropServices.CharSet.Unicode)] public static extern uint RegisterWindowMessage(string name);
[System.Runtime.InteropServices.DllImport("user32")] public static extern uint GetWindowThreadProcessId(System.IntPtr handle,out uint process);
[System.Runtime.InteropServices.DllImport("user32")] public static extern bool PostMessage(System.IntPtr handle,uint message,System.IntPtr w,System.IntPtr l);
"@
    $window=[Ambacrod.Tray]::FindWindow('AmbacrodTrayWindow',[IntPtr]::Zero)
    [uint32]$actual=0
    [void][Ambacrod.Tray]::GetWindowThreadProcessId($window,[ref]$actual)
    if ($actual -ne $OwnerId) {throw 'Tutup jendela NeuralCord lain dan coba lagi.'}
    $message=[Ambacrod.Tray]::RegisterWindowMessage('RustCordQuit')
    if (![Ambacrod.Tray]::PostMessage($window,$message,[IntPtr]::Zero,[IntPtr]::Zero) -or !$owner.WaitForExit(20000)) {throw 'Aplikasi belum bisa ditutup.'}
    $ownerClosed=$true
    $install=Start-Process -FilePath $setup -ArgumentList '/S',("/D="+$PSScriptRoot) -Wait -PassThru
    if ($install.ExitCode -ne 0) {throw "Installer mengembalikan kode $($install.ExitCode)."}
    Start-Process -FilePath $app -WorkingDirectory $PSScriptRoot
    $ownerClosed=$false
} catch {
    $detail=$_.Exception.Message
    if ($ownerClosed) {
        if (Test-Path -LiteralPath $app) {Start-Process -FilePath $app -WorkingDirectory $PSScriptRoot}
        Add-Type -AssemblyName System.Windows.Forms
        [void][Windows.Forms.MessageBox]::Show($detail,'Pembaruan NeuralCord')
    }
    Write-Output "Pembaruan gagal. $detail"
    exit 1
} finally {
    if ($guard) {$guard.Dispose()}
    if ($staging) {
        foreach ($name in 'release.json','NeuralCord-Setup.exe') {
            $file=Join-Path $staging $name
            if ([IO.File]::Exists($file)) {[IO.File]::Delete($file)}
        }
        if ([IO.Directory]::Exists($staging)) {[IO.Directory]::Delete($staging)}
    }
}
