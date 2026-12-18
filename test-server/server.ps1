# RUN JEJU local AI test server (localhost only)
# - Serves the project files (app/index.html etc.)
# - POST /api/ai          : puts the request into test-server/queue/req-<id>.json and answers {"type":"pending","poll":...}
# - GET  /api/ai/result   : returns test-server/queue/res-<id>.json when the sub-agent has written it
# - GET  /api/ai/status   : is the sub-agent waiting? how many requests are queued?
# - feature "chat" (러닝 도우미): the server attaches test-server/data/courses.json as materials before queueing
# - Accounts and run records are NOT handled here any more: the app talks to Supabase directly (see docs/계정과기록.md)
# Run:  powershell -NoProfile -ExecutionPolicy Bypass -File test-server\server.ps1
# See docs/AI테스트서버.md
param([string]$Root = '', [int]$Port = 8770)
if (-not $Root) { $Root = Split-Path -Parent $PSScriptRoot }
$Root = [IO.Path]::GetFullPath($Root).TrimEnd('\')
$Queue = Join-Path $Root 'test-server\queue'
$Done = Join-Path $Queue 'done'
New-Item -ItemType Directory -Force $Done | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)
$types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.md'='text/markdown; charset=utf-8';
            '.svg'='image/svg+xml'; '.css'='text/css; charset=utf-8'; '.json'='application/json; charset=utf-8';
            '.png'='image/png'; '.jpg'='image/jpeg'; '.ico'='image/x-icon' }

$l = New-Object Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Host "RUN JEJU test server ready: http://localhost:$Port/app/index.html"
$n = 0

function Send-Bytes($ctx, [int]$code, [string]$type, [byte[]]$bytes) {
  $ctx.Response.StatusCode = $code
  $ctx.Response.ContentType = $type
  $ctx.Response.Headers['Cache-Control'] = 'no-store'
  $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  $ctx.Response.Close()
}
function Send-Json($ctx, [int]$code, [string]$json) { Send-Bytes $ctx $code 'application/json; charset=utf-8' ($utf8.GetBytes($json)) }

while ($l.IsListening) {
  $ctx = $l.GetContext()
  try {
    $req = $ctx.Request
    $path = $req.Url.AbsolutePath

    if ($path -eq '/api/ai' -and $req.HttpMethod -eq 'POST') {
      if ($req.ContentLength64 -gt 65536) { Send-Json $ctx 413 '{"type":"none"}'; continue }
      $sr = New-Object IO.StreamReader($req.InputStream, $utf8); $body = $sr.ReadToEnd(); $sr.Close()
      try { $obj = $body | ConvertFrom-Json } catch { Send-Json $ctx 400 '{"type":"none"}'; continue }
      if ($obj.feature -notin @('cheer', 'recap', 'chat')) { Send-Json $ctx 400 '{"type":"none"}'; continue }
      if ($obj.feature -eq 'chat') {
        # 러닝 도우미: 답에 쓸 정보는 앱이 보낸 것이 아니라 이 서버에 저장된 파일(test-server/data/courses.json)만 붙인다
        if (($body -notmatch '"question"\s*:\s*"[^"]') -or ($body -match '"materials"')) { Send-Json $ctx 400 '{"type":"none"}'; continue }
        $body = $body.TrimEnd().TrimEnd('}') + ',"materials":' + [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'data\courses.json'), $utf8) + '}'
      }
      $n++; $id = (Get-Date -Format 'HHmmss') + '-' + $n
      [IO.File]::WriteAllText((Join-Path $Queue "req-$id.json"), $body, $utf8)
      Write-Host "[$(Get-Date -Format T)] queued  $id ($($obj.feature))"
      Send-Json $ctx 202 ('{"type":"pending","id":"' + $id + '","poll":"/api/ai/result?id=' + $id + '"}')
    }
    elseif ($path -eq '/api/ai/result') {
      $id = $req.QueryString['id']
      if ($id -notmatch '^[0-9]{6}-[0-9]+$') { Send-Json $ctx 400 '{"type":"none"}'; continue }
      $res = Join-Path $Queue "res-$id.json"
      if (Test-Path $res) {
        $txt = [IO.File]::ReadAllText($res, $utf8).Trim([char]0xFEFF).Trim()
        Move-Item $res (Join-Path $Done "res-$id.json") -Force
        Get-ChildItem $Queue -Filter "req-$id.json*" | Move-Item -Destination $Done -Force
        Write-Host "[$(Get-Date -Format T)] answered $id"
        Send-Json $ctx 200 $txt
      } else { Send-Json $ctx 200 '{"type":"pending"}' }
    }
    elseif ($path -eq '/api/ai/status') {
      $hb = Join-Path $Queue 'agent-alive.txt'
      $alive = (Test-Path $hb) -and (((Get-Date) - (Get-Item $hb).LastWriteTime).TotalSeconds -lt 30)
      $waiting = @(Get-ChildItem $Queue -Filter 'req-*.json').Count
      $working = @(Get-ChildItem $Queue -Filter 'req-*.json.taken').Count
      Send-Json $ctx 200 ('{"agent_alive":' + "$alive".ToLower() + ',"waiting":' + $waiting + ',"working":' + $working + '}')
    }
    else {
      $rel = [Uri]::UnescapeDataString($path.TrimStart('/'))
      if ($rel -eq '') { $ctx.Response.Redirect('/app/index.html'); $ctx.Response.Close(); continue }
      $f = [IO.Path]::GetFullPath((Join-Path $Root $rel))
      $blocked = (-not $f.StartsWith($Root + '\')) -or $f.Contains('\.git') -or $f.StartsWith($Queue)
      if (-not $blocked -and (Test-Path $f -PathType Leaf)) {
        $ext = [IO.Path]::GetExtension($f).ToLower()
        $type = if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' }
        Send-Bytes $ctx 200 $type ([IO.File]::ReadAllBytes($f))
      } else { Send-Bytes $ctx 404 'text/plain' ($utf8.GetBytes('not found')) }
    }
  } catch {
    Write-Host "error: $($_.Exception.Message) @ line $($_.InvocationInfo.ScriptLineNumber): $($_.InvocationInfo.Line.Trim())"
    try { $ctx.Response.StatusCode = 500; $ctx.Response.Close() } catch {}
  }
}
