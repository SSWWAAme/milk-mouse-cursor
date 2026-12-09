param([string]$Archive)
$ErrorActionPreference = 'Stop'
$tempDir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tempDir)
try {
    if (!$Archive) {
        $Archive = Join-Path $tempDir 'Windows.zip'
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        (New-Object Net.WebClient).DownloadFile('https://github.com/SSWWAAme/milk-mouse-cursor/releases/download/v1.1.0/milk-mouse-cursor-Windows.zip', $Archive)
    }
    $stream = [IO.File]::OpenRead((Get-Item -LiteralPath $Archive).FullName)
    try { $hash = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($stream)).Replace('-','').ToLowerInvariant() } finally { $stream.Dispose() }
    if ($hash -ne '2dc632e83e2bac75fd640fd38df2c6501bd23d9b0f282916af369a8b033b33e4') { throw '下载不完整，SHA-256 校验失败' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive, $tempDir)
    & (Join-Path $tempDir 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    if ($tempDir -and (Test-Path -LiteralPath $tempDir)) { Remove-Item -LiteralPath $tempDir -Recurse -Force }
}
