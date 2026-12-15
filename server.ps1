$port = 8000
$root = $PSScriptRoot
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.css'='text/css; charset=utf-8'; '.json'='application/json; charset=utf-8'; '.txt'='text/plain; charset=utf-8'; '.png'='image/png'; '.jpg'='image/jpeg'; '.svg'='image/svg+xml' }

# 모든 네트워크 카드에서 접속 허용 (같은 Wi-Fi의 다른 기기도 접속 가능)
$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Any, $port)
$listener.Start()
Write-Host "Server running on port $port  (Ctrl+C to stop)"

function Send-Response($stream, $code, $ctype, [byte[]]$body) {
  $status = if ($code -eq 200) { 'OK' } else { 'Not Found' }
  $head = "HTTP/1.1 $code $status`r`nContent-Type: $ctype`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
  $hb = [Text.Encoding]::ASCII.GetBytes($head)
  $stream.Write($hb, 0, $hb.Length)
  if ($body.Length -gt 0) { $stream.Write($body, 0, $body.Length) }
}

while ($true) {
  $client = $listener.AcceptTcpClient()
  try {
    $client.ReceiveTimeout = 3000
    $stream = $client.GetStream()
    $reader = New-Object IO.StreamReader($stream, [Text.Encoding]::ASCII)
    $line = $reader.ReadLine()
    if ($line -match '^GET\s+(\S+)') {
      $path = [Uri]::UnescapeDataString(($Matches[1] -split '\?')[0])
      if ($path -eq '/') { $path = '/index.html' }
      $full = [IO.Path]::GetFullPath((Join-Path $root ($path.TrimStart('/') -replace '/', '\')))
      if ($full.StartsWith($root) -and (Test-Path $full -PathType Leaf) -and ([IO.Path]::GetFileName($full) -ne 'server.ps1')) {
        $ext = [IO.Path]::GetExtension($full).ToLower()
        $ct = if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' }
        Send-Response $stream 200 $ct ([IO.File]::ReadAllBytes($full))
      } else {
        Send-Response $stream 404 'text/plain' ([Text.Encoding]::UTF8.GetBytes('Not found'))
      }
    }
  } catch {} finally { $client.Close() }
}
