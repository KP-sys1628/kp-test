# Local preview of the whole website (KP-website-files) at http://localhost:8080
# Run:  right-click > Run with PowerShell   (or: powershell -ExecutionPolicy Bypass -File preview-server.ps1)
# Stop: close the window or press Ctrl+C.
# Serves the files exactly as Vercel does: /, /pricing.html, /pricing (clean URL), 404.html for missing pages,
# and supports video seeking (HTTP Range requests).
param([int]$Port = 8080)
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\KP-website-files')).Path
$types = @{
  '.html'='text/html; charset=utf-8'; '.css'='text/css; charset=utf-8'; '.js'='text/javascript; charset=utf-8'
  '.json'='application/json'; '.xml'='application/xml'; '.txt'='text/plain; charset=utf-8'; '.md'='text/plain; charset=utf-8'
  '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.svg'='image/svg+xml'; '.ico'='image/x-icon'; '.webp'='image/webp'
  '.mp4'='video/mp4'; '.woff2'='font/woff2'
}
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "KiwoProductions preview running at http://localhost:$Port  (Ctrl+C to stop)"
try {
  while ($listener.IsListening) {
    $ctx = $listener.GetContext(); $req = $ctx.Request; $res = $ctx.Response
    try {
      $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath).TrimStart('/')
      if ($path -eq '') { $path = 'index.html' }
      $file = Join-Path $root $path
      if (-not (Test-Path $file -PathType Leaf) -and (Test-Path "$file.html" -PathType Leaf)) { $file = "$file.html" }
      $full = [IO.Path]::GetFullPath($file)
      $status = 200
      if (-not $full.StartsWith($root) -or -not (Test-Path $full -PathType Leaf)) { $full = Join-Path $root '404.html'; $status = 404 }
      $ext = [IO.Path]::GetExtension($full).ToLower()
      $res.ContentType = if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' }
      $res.Headers['Cache-Control'] = 'no-cache'
      $res.Headers['Accept-Ranges'] = 'bytes'
      $fs = [IO.File]::OpenRead($full)
      try {
        $len = $fs.Length; $start = 0; $end = $len - 1
        $range = $req.Headers['Range']
        if ($status -eq 200 -and $range -match '^bytes=(\d*)-(\d*)$') {
          if ($matches[1] -ne '') { $start = [int64]$matches[1] }
          if ($matches[2] -ne '') { $end = [Math]::Min([int64]$matches[2], $len - 1) }
          if ($matches[1] -eq '' -and $matches[2] -ne '') { $start = $len - [int64]$matches[2]; $end = $len - 1 }
          $status = 206; $res.Headers['Content-Range'] = "bytes $start-$end/$len"
        }
        $res.StatusCode = $status
        $count = $end - $start + 1
        $res.ContentLength64 = $count
        if ($req.HttpMethod -ne 'HEAD') {
          $fs.Seek($start, 'Begin') | Out-Null
          $buf = New-Object byte[] 65536; $left = $count
          while ($left -gt 0) { $n = $fs.Read($buf, 0, [Math]::Min($buf.Length, $left)); if ($n -le 0) { break }; $res.OutputStream.Write($buf, 0, $n); $left -= $n }
        }
      } finally { $fs.Close() }
      Write-Host ("{0} {1} {2}" -f $status, $req.HttpMethod, $req.Url.AbsolutePath)
    } catch { try { $res.StatusCode = 500 } catch {} }
    finally { try { $res.OutputStream.Close() } catch {} }
  }
} finally { $listener.Stop() }
