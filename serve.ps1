# Homeland Group - All Dashboards Hub (local server, nothing to install)
# Run:   powershell -NoProfile -ExecutionPolicy Bypass -File .\serve.ps1
# Open:  http://localhost:6194      Stop: Ctrl + C
# The "Manage" button on the page saves changes to dashboards.json through this server.
param([int]$Port = 6194)
$root = $PSScriptRoot
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='application/javascript; charset=utf-8'; '.css'='text/css; charset=utf-8';
            '.json'='application/json; charset=utf-8'; '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.webp'='image/webp';
            '.svg'='image/svg+xml'; '.ico'='image/x-icon'; '.md'='text/plain; charset=utf-8' }
$utf8 = New-Object System.Text.UTF8Encoding $false

function Send-Text($res, [int]$code, [string]$text) {
  $res.StatusCode = $code
  $res.ContentType = 'text/plain; charset=utf-8'
  $b = $utf8.GetBytes($text)
  $res.ContentLength64 = $b.Length
  $res.OutputStream.Write($b, 0, $b.Length)
}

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
    $req = $ctx.Request
    $res = $ctx.Response
    try {
      $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath).TrimStart('/')

      # ---- Save the dashboard list (used by the Manage button) ----
      if ($path -eq 'api/dashboards') {
        if ($req.HttpMethod -ne 'POST') { Send-Text $res 405 'Use POST'; continue }
        $reader = New-Object System.IO.StreamReader($req.InputStream, $utf8)
        $body = $reader.ReadToEnd(); $reader.Close()
        if ($body.Length -gt 300000) { Send-Text $res 413 'Too large'; continue }
        try { $data = $body | ConvertFrom-Json } catch { Send-Text $res 400 'Invalid JSON'; continue }
        $items = @($data)
        $bad = @($items | Where-Object { -not $_.name -or -not $_.url -or ($_.url -notmatch '^https?://') })
        if ($items.Count -lt 1 -or $bad.Count -gt 0) { Send-Text $res 400 'Each dashboard needs a name and an http(s) link'; continue }
        $file = Join-Path $root 'dashboards.json'
        if (Test-Path $file) { Copy-Item $file (Join-Path $root 'dashboards.backup.json') -Force }
        [System.IO.File]::WriteAllText($file, $body.TrimEnd() + "`n", $utf8)
        Write-Host ("  {0}  Saved dashboards.json ({1} dashboards)" -f (Get-Date -Format 'HH:mm:ss'), $items.Count) -ForegroundColor Cyan
        Send-Text $res 200 'Saved'
        continue
      }

      # ---- Static files ----
      if ($path -eq '') { $path = 'index.html' }
      $file = [IO.Path]::GetFullPath((Join-Path $root $path))
      if ($file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -and (Test-Path $file -PathType Leaf) -and ($file -notlike '*.ps1') -and ($file -notlike '*.bat') -and ($file -notlike '*\.git\*')) {
        $bytes = [IO.File]::ReadAllBytes($file)
        $ext = [IO.Path]::GetExtension($file).ToLower()
        $res.ContentType = $(if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' })
        $res.Headers.Add('Cache-Control', 'no-cache')
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
      } else {
        Send-Text $res 404 'Not found'
      }
    } catch { } finally { $res.Close() }
  }
} finally { $listener.Stop() }
