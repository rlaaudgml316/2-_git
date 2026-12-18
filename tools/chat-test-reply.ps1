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
$errors = @()
$a = "$($answer.answer)".Trim()
if (-not $a) { $errors += 'answer 가 비어 있어요' }
if ($a.Length -gt 400) { $errors += 'answer 가 400자를 넘어요' }
if ($a -match '[?？]\s*$') { $errors += '되묻는 말로 끝나요(되묻지 않기로 했어요)' }
if ($errors.Count) { 'ERROR: ' + ($errors -join ' / '); exit 1 }
$tmp = Join-Path $Queue "chat-res-$Id.tmp"; $final = Join-Path $Queue "chat-res-$Id.json"
[IO.File]::WriteAllText($tmp, (@{ answer = $a } | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding($false)))
Move-Item -LiteralPath $tmp -Destination $final -Force
'OK: chat-res-' + $Id + '.json 을 넣었어요'
