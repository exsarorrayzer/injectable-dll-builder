param(
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)][long]$TargetSize
)

$ErrorActionPreference = 'Stop'
$item = Get-Item -LiteralPath $Path
if ($item.Length -ge $TargetSize) {
    Write-Host ("{0}: already {1} bytes (>= target {2}), no padding" -f $item.Name, $item.Length, $TargetSize)
    exit 0
}

$need = $TargetSize - $item.Length
$fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write)
try {
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $remaining = $need
    $maxChunk = 1MB
    while ($remaining -gt 0) {
        $n = [Math]::Min($remaining, $maxChunk)
        $chunk = New-Object byte[] $n
        $rng.GetBytes($chunk)
        $fs.Write($chunk, 0, $n)
        $remaining -= $n
    }
} finally {
    $fs.Close()
}

$after = (Get-Item -LiteralPath $Path).Length
Write-Host ("{0}: padded with {1} random bytes -> {2} bytes total" -f $item.Name, $need, $after)
