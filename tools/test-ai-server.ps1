# 내 컴퓨터에서만 쓰는 AI 추천 테스트 서버 (http://localhost:8787)
# - 앱 파일(index.html 등)을 보여 주고,
# - 앱의 AI 추천 요청(POST /api/recommend)을 .ai-test 폴더에 req-<번호>.json 으로 저장한 뒤,
#   하위 에이전트가 res-<번호>.json 으로 답을 넣어 줄 때까지 기다렸다가 앱에 돌려준다.
# 이 서버는 localhost 에서만 열리고, API 키를 쓰지 않는다.
param([int]$Port = 8787, [int]$WaitSeconds = 110)
$ErrorActionPreference = 'Stop'
$Root  = Split-Path -Parent $PSScriptRoot
$Queue = Join-Path $Root '.ai-test'
New-Item -ItemType Directory -Force $Queue | Out-Null

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "테스트 서버 시작: http://localhost:$Port/index.html  (끄려면 Ctrl+C 또는 이 프로세스를 종료)"
Write-Host "요청 보관 폴더: $Queue"

$handler = {
  param($ctx, $Root, $Queue, $WaitSeconds)
  $req = $ctx.Request; $res = $ctx.Response
  $types = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.json'='application/json; charset=utf-8'; '.md'='text/markdown; charset=utf-8'; '.css'='text/css; charset=utf-8'; '.txt'='text/plain; charset=utf-8'; '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.webp'='image/webp'; '.gif'='image/gif'; '.ico'='image/x-icon'; '.svg'='image/svg+xml' }
  function Send($code, [byte[]]$bytes, $type) {
    $res.StatusCode = $code; $res.ContentType = $type
    $res.Headers.Add('Cache-Control', 'no-store')
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length); $res.OutputStream.Close()
  }
  function SendText($code, $text, $type) { Send $code ([Text.Encoding]::UTF8.GetBytes($text)) $type }
  try {
    $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath)
    if ($path -eq '/api/recommend') {
      if ($req.HttpMethod -ne 'POST') { SendText 405 '{"error":"POST only"}' 'application/json'; return }
      $sr = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8); $body = $sr.ReadToEnd()
      $id = [guid]::NewGuid().ToString('N').Substring(0, 8)
      $reqFile = Join-Path $Queue "req-$id.json"; $resFile = Join-Path $Queue "res-$id.json"
      [IO.File]::WriteAllText($reqFile, $body, (New-Object Text.UTF8Encoding($false)))
      $deadline = (Get-Date).AddSeconds($WaitSeconds)
      while ((Get-Date) -lt $deadline -and -not (Test-Path $resFile)) { Start-Sleep -Milliseconds 400 }
      if (Test-Path $resFile) { Send 200 ([IO.File]::ReadAllBytes($resFile)) 'application/json; charset=utf-8' }
      else { Rename-Item $reqFile "req-$id.expired" -ErrorAction SilentlyContinue; SendText 504 '{"error":"timeout"}' 'application/json' }
      return
    }
    # 가입·로그인·기록: 코드는 tools\auth-lib.ps1, 저장은 .data 폴더(웹으로 보이지 않고 GitHub 에도 올라가지 않는다).
    if ($path -in '/api/signup', '/api/login', '/api/logout', '/api/records') {
      if ($req.ContentLength64 -gt 20000) { SendText 413 '{"error":"too large"}' 'application/json; charset=utf-8'; return }
      $body = ''; if ($req.HasEntityBody) { $sr = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8); $body = $sr.ReadToEnd() }
      . (Join-Path $Root 'tools\auth-lib.ps1')
      $a = Invoke-Auth $Root $path $req.HttpMethod $body $req.Headers['Authorization']
      SendText $a.Code $a.Json 'application/json; charset=utf-8'; return
    }
    # 오름 도우미(챗봇) 질문: 앱이 보낸 질문과 지시 옆에, 서버에 저장된 oreums.json 의 오름 정보를 붙여서 보관한다.
    # 하위 에이전트가 chat-res-<번호>.json 으로 답을 넣어 주면 앱에 돌려준다. (앱은 오름 정보를 보내지 않는다.)
    if ($path -eq '/api/chat') {
      if ($req.HttpMethod -ne 'POST') { SendText 405 '{"error":"POST only"}' 'application/json'; return }
      $sr = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8); $body = $sr.ReadToEnd()
      $obj = $body | ConvertFrom-Json
      $store = [IO.File]::ReadAllText((Join-Path $Root 'oreums.json'), [Text.Encoding]::UTF8) | ConvertFrom-Json
      $obj | Add-Member -NotePropertyName oreums -NotePropertyValue $store.oreums -Force
      $id = [guid]::NewGuid().ToString('N').Substring(0, 8)
      $reqFile = Join-Path $Queue "chat-req-$id.json"; $resFile = Join-Path $Queue "chat-res-$id.json"
      [IO.File]::WriteAllText($reqFile, ($obj | ConvertTo-Json -Depth 12), (New-Object Text.UTF8Encoding($false)))
      $deadline = (Get-Date).AddSeconds($WaitSeconds)
      while ((Get-Date) -lt $deadline -and -not (Test-Path $resFile)) { Start-Sleep -Milliseconds 400 }
      if (Test-Path $resFile) { Send 200 ([IO.File]::ReadAllBytes($resFile)) 'application/json; charset=utf-8' }
      else { Rename-Item $reqFile "chat-req-$id.expired" -ErrorAction SilentlyContinue; SendText 504 '{"error":"timeout"}' 'application/json' }
      return
    }
    if ($path -eq '/') { $path = '/index.html' }
    $rel = $path.TrimStart('/').Replace('/', '\')
    $full = [IO.Path]::GetFullPath((Join-Path $Root $rel))
    $ext = [IO.Path]::GetExtension($full).ToLower()
    # 폴더 밖, 점으로 시작하는 폴더·파일(.git, .ai-test 등), 목록에 없는 확장자는 보여 주지 않는다.
    if (-not $full.StartsWith($Root, [StringComparison]::OrdinalIgnoreCase) -or $rel -match '(^|\\)\.' -or -not $types.ContainsKey($ext) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
      SendText 404 'not found' 'text/plain; charset=utf-8'; return
    }
    Send 200 ([IO.File]::ReadAllBytes($full)) $types[$ext]
  } catch { try { SendText 500 ('error: ' + $_.Exception.Message) 'text/plain; charset=utf-8' } catch {} }
}

$pool = [runspacefactory]::CreateRunspacePool(1, 8); $pool.Open()
while ($listener.IsListening) {
  # 접속이 도중에 끊겨도 서버가 꺼지지 않게, 오류는 기록만 하고 계속한다.
  try {
    $ctx = $listener.GetContext()
    $ps = [powershell]::Create(); $ps.RunspacePool = $pool
    [void]$ps.AddScript($handler).AddArgument($ctx).AddArgument($Root).AddArgument($Queue).AddArgument($WaitSeconds)
    [void]$ps.BeginInvoke()
  } catch { Write-Host ('요청 처리 오류(계속 실행): ' + $_.Exception.Message) }
}
Write-Host ('서버 반복이 끝났어요. IsListening=' + $listener.IsListening)
