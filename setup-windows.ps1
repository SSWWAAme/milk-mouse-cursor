param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'milk-mouse-cursor-Windows.zip'
    $expected = '2dc632e83e2bac75fd640fd38df2c6501bd23d9b0f282916af369a8b033b33e4'
    $parts = @(
        ,@('milk-mouse-cursor-Windows.zip.001','d3edf64be6bd1e8dc07b914c4b9fd60163bdf9ef98deaa7af71f81959007d993')
        ,@('milk-mouse-cursor-Windows.zip.002','7fda6a74a1f51c23a7257cd68927c59647b9dd1f18eb39d0c015ee4d7efa3d81')
        ,@('milk-mouse-cursor-Windows.zip.003','01c6fb213262715ff088b1d2da644947a648470a80fedb2e7880bf5c504ae2ce')
        ,@('milk-mouse-cursor-Windows.zip.004','8a4ea60791ef9e5ffe58393f1ec8fcce5b3ab9d70a81dc6640e623161e0f5e45')
        ,@('milk-mouse-cursor-Windows.zip.005','f27de53c782e93c4e81ee7ebd49e44f928661471107814828e0acdc98be37904')
        ,@('milk-mouse-cursor-Windows.zip.006','4b123670fb88d8247d01e62326b283887bf0a151532dd820042bec92fa8a71e5')
        ,@('milk-mouse-cursor-Windows.zip.007','a504357d10eae5b3137a105da00acc283ec6526bc4a92306895021b48d26aeb0')
        ,@('milk-mouse-cursor-Windows.zip.008','94af564cd70825a39d0ad9ecdea3768264ad637b869d4d78ef346083a81e717a')
        ,@('milk-mouse-cursor-Windows.zip.009','47b4870648df5e6c84fe1773780ba1779100be75f405b40b70d74eccb84d3c7f')
        ,@('milk-mouse-cursor-Windows.zip.010','b4024a9b36689e91d286e02e55fdc73978715e92b4d3a674a92bcb773b8271b3')
        ,@('milk-mouse-cursor-Windows.zip.011','056d11b76f664a74b471b13587d6b40e7e789390497d42e6fd02c98e22396799')
        ,@('milk-mouse-cursor-Windows.zip.012','73b9587fdc7fccef79785df0249a30ede78b8824a09252659eb55f8c9b38b5fb')
        ,@('milk-mouse-cursor-Windows.zip.013','11ceb3639ace9b5b60e05afc57f83d63e9b3f2e878b850ae83647ecdc4610cc4')
        ,@('milk-mouse-cursor-Windows.zip.014','9d48412d9fec925475ac326960f2e9fe5537c87fb5f8227ab79002971f265986')
        ,@('milk-mouse-cursor-Windows.zip.015','c9590f7221bf9dd98d4287f4b0e75a312004650a45ccb18f9aa0ea1ca4d71245')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\milk-mouse-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/milk-mouse-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
