# 하위 에이전트용: 아직 답하지 않은 AI 추천 요청이 올 때까지 기다렸다가, 요청 하나를 화면에 출력한다.
# 출력의 첫 줄은 ID=<번호>, 이어서 요청 JSON 전체. 시간 안에 요청이 없으면 NONE 만 출력한다.
param([int]$Seconds = 100)
$Root  = Split-Path -Parent $PSScriptRoot
$Queue = Join-Path $Root '.ai-test'
New-Item -ItemType Directory -Force $Queue | Out-Null
$deadline = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $deadline) {
  $next = Get-ChildItem $Queue -Filter 'req-*.json' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime |
    Where-Object { -not (Test-Path (Join-Path $Queue (($_.BaseName -replace '^req-', 'res-') + '.json'))) } | Select-Object -First 1
  if ($next) {
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    'ID=' + ($next.BaseName -replace '^req-', '')
    [IO.File]::ReadAllText($next.FullName, [Text.Encoding]::UTF8)
    return
  }
  Start-Sleep -Milliseconds 700
}
'NONE'
