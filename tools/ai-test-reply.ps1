# 하위 에이전트용: 작성한 답(JSON 파일)을 검사한 뒤, 테스트 서버가 가져가도록 res-<번호>.json 으로 넣는다.
# 검사: picks 가 정확히 3개, 요청의 oreums 에 있는 id, 중복 없음, reason 이 비어 있지 않음, fit 이 높음/보통/낮음.
param([Parameter(Mandatory = $true)][string]$Id, [Parameter(Mandatory = $true)][string]$Path)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Root  = Split-Path -Parent $PSScriptRoot
$Queue = Join-Path $Root '.ai-test'
$reqFile = Join-Path $Queue "req-$Id.json"
if (-not (Test-Path $reqFile)) { 'ERROR: 요청 파일이 없어요(이미 만료됐을 수 있어요): ' + $Id; exit 1 }
$request = [IO.File]::ReadAllText($reqFile, [Text.Encoding]::UTF8) | ConvertFrom-Json
$text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
try { $answer = $text | ConvertFrom-Json } catch { 'ERROR: JSON 이 아니에요'; exit 1 }
$errors = @()
$ids = @($request.oreums | ForEach-Object { [int]$_.id })
if (-not $answer.picks -or @($answer.picks).Count -ne 3) { $errors += 'picks 가 정확히 3개가 아니에요' }
else {
  $seen = @{}
  foreach ($p in $answer.picks) {
    if ($ids -notcontains [int]$p.id) { $errors += "목록에 없는 id: $($p.id)" }
    if ($seen.ContainsKey([int]$p.id)) { $errors += "id 중복: $($p.id)" }; $seen[[int]$p.id] = 1
    if (-not $p.reason -or -not "$($p.reason)".Trim()) { $errors += "reason 이 비어 있어요(id $($p.id))" }
    if (@('높음', '보통', '낮음') -notcontains $p.fit) { $errors += "fit 값이 잘못됐어요(id $($p.id))" }
  }
}
if ($errors.Count) { 'ERROR: ' + ($errors -join ' / '); exit 1 }
$tmp = Join-Path $Queue "res-$Id.tmp"; $final = Join-Path $Queue "res-$Id.json"
[IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))
Move-Item -LiteralPath $tmp -Destination $final -Force
'OK: res-' + $Id + '.json 을 넣었어요'
