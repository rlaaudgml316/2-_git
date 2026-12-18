# 하위 에이전트(오름 도우미 역할)용: 작성한 답(JSON 파일)을 검사한 뒤, 테스트 서버가 가져가도록 chat-res-<번호>.json 으로 넣는다.
# 검사: {"answer":"..."} 모양, answer 가 비어 있지 않고 400자 이하, 물음표(되묻기)로 끝나지 않음.
param([Parameter(Mandatory = $true)][string]$Id, [Parameter(Mandatory = $true)][string]$Path)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Root  = Split-Path -Parent $PSScriptRoot
$Queue = Join-Path $Root '.ai-test'
$reqFile = Join-Path $Queue "chat-req-$Id.json"
if (-not (Test-Path $reqFile)) { 'ERROR: 질문 파일이 없어요(이미 만료됐을 수 있어요): ' + $Id; exit 1 }
$text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
try { $answer = $text | ConvertFrom-Json } catch { 'ERROR: JSON 이 아니에요'; exit 1 }
$request = [IO.File]::ReadAllText($reqFile, [Text.Encoding]::UTF8) | ConvertFrom-Json
$ids = @($request.oreums | ForEach-Object { [int]$_.id })
$errors = @()
$a = "$($answer.answer)".Trim()
$type = "$($answer.type)"
if (-not $a) { $errors += 'answer 가 비어 있어요' }
if ($a.Length -gt 400) { $errors += 'answer 가 400자를 넘어요' }
if (-not $type -and $a -match '[?？]\s*$') { $errors += 'type 이 없는 답은 되묻는 말로 끝나면 안 돼요' }
$stops = @($answer.stops)
if ($type) {
  if (@('ask', 'course', 'none') -notcontains $type) { $errors += 'type 은 ask, course, none 중 하나예요' }
  if ($type -eq 'ask' -and $stops.Count) { $errors += 'ask 는 stops 가 비어 있어야 해요' }
  if ($type -eq 'course' -and -not $stops.Count) { $errors += 'course 는 stops 가 1개 이상이어야 해요' }
  $seen = @{}
  foreach ($s in $stops) {
    if ($ids -notcontains [int]$s.id) { $errors += "목록에 없는 id: $($s.id)" }
    if ($seen.ContainsKey([int]$s.id)) { $errors += "id 중복: $($s.id)" }; $seen[[int]$s.id] = 1
    if (-not "$($s.reason)".Trim()) { $errors += "reason 이 비어 있어요(id $($s.id))" }
  }
  if ($type -ne 'ask' -and $type -eq 'course' -and -not $answer.conditions) { $errors += 'course 는 conditions 가 있어야 해요' }
}
if ($errors.Count) { 'ERROR: ' + ($errors -join ' / '); exit 1 }
$out = if ($type) { $answer | Add-Member -NotePropertyName answer -NotePropertyValue $a -Force -PassThru } else { @{ answer = $a } }
$tmp = Join-Path $Queue "chat-res-$Id.tmp"; $final = Join-Path $Queue "chat-res-$Id.json"
[IO.File]::WriteAllText($tmp, ($out | ConvertTo-Json -Compress -Depth 6), (New-Object Text.UTF8Encoding($false)))
Move-Item -LiteralPath $tmp -Destination $final -Force
'OK: chat-res-' + $Id + '.json 을 넣었어요'
