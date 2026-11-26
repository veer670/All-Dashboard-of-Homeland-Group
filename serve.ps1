# Homeland Group - All Dashboards Hub (local server, nothing to install)
# Run:   powershell -NoProfile -ExecutionPolicy Bypass -File .\serve.ps1
# Open:  http://localhost:6194      Stop: Ctrl + C
param([int]$Port = 6194)
$root = $PSScriptRoot
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='application/javascript; charset=utf-8'; '.css'='text/css; charset=utf-8';
            '.json'='application/json; charset=utf-8'; '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.webp'='image/webp'; '.svg'='image/svg+xml'; '.ico'='image/x-icon'; '.md'='text/plain; charset=utf-8' }

$listener = $null
for ($i = 0; $i -lt 5; $i++) {
  $try = New-Object System.Net.HttpListener
  $try.Prefixes.Add("http://localhost:$Port/")
  try { $try.Start(); $listener = $try; break }
  catch { Write-Host "Port $Port is busy. Trying $($Port+1)..." -ForegroundColor Yellow; $Port++ }
}
if (-not $listener) { Write-Host "Could not start the server. Close other servers and try again." -ForegroundColor Red; exit 1 }

$url = "http://localhost:$Port/"
Write-Host ''
Write-Host "  Homeland Dashboards Hub is running at  $url" -ForegroundColor Green
Write-Host '  Keep this window open. Press Ctrl+C to stop.'
Write-Host ''
Start-Process $url

try {
  while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $res = $ctx.Response
    try {
      $path = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
      if ($path -eq '') { $path = 'index.html' }
      $file = [IO.Path]::GetFullPath((Join-Path $root $path))
      if ($file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -and (Test-Path $file -PathType Leaf) -and ($file -notlike '*.ps1') -and ($file -notlike '*.bat')) {
        $bytes = [IO.File]::ReadAllBytes($file)
        $ext = [IO.Path]::GetExtension($file).ToLower()
        $res.ContentType = $(if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' })
        $res.Headers.Add('Cache-Control', 'no-cache')
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
      } else {
        $res.StatusCode = 404
        $b = [Text.Encoding]::UTF8.GetBytes('Not found')
        $res.OutputStream.Write($b, 0, $b.Length)
      }
    } catch { } finally { $res.Close() }
  }
} finally { $listener.Stop() }
