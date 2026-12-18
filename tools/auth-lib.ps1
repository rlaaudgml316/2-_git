# 테스트 서버(test-ai-server.ps1)가 불러 쓰는 가입·로그인·기록 저장 코드.
# - 가입자 정보는 .data/users.json, 로그인 표(세션)는 .data/sessions.json, 사용자 기록은 .data/records.json 에 저장한다.
#   .data 폴더는 .gitignore 에 들어 있어 GitHub 에 올라가지 않고, 서버는 점(.)으로 시작하는 폴더를 웹으로 보여 주지 않는다.
# - 비밀번호는 저장하지 않는다. 사용자마다 다른 무작위 소금(salt)과 함께 PBKDF2-SHA256 으로 12만 번 섞은 해시만 저장한다(되돌릴 수 없다).
# - 가입 때 받는 것은 아이디와 비밀번호뿐이다.
$script:Iter = 120000

function Get-DataDir($Root) { $d = Join-Path $Root '.data'; New-Item -ItemType Directory -Force $d | Out-Null; $d }
function Read-Store($Root, $name, $key) {
  $p = Join-Path (Get-DataDir $Root) $name
  if (-not (Test-Path $p)) { return @() }
  $o = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) | ConvertFrom-Json
  if ($o -and $o.$key) { return @($o.$key) } else { return @() }
}
function Write-Store($Root, $name, $key, $items) {
  $p = Join-Path (Get-DataDir $Root) $name; $tmp = "$p.tmp"
  $json = '{"' + $key + '":' + (ConvertTo-Json -InputObject @($items) -Depth 6) + '}'
  [IO.File]::WriteAllText($tmp, $json, (New-Object Text.UTF8Encoding($false)))
  Move-Item -LiteralPath $tmp -Destination $p -Force
}
function New-PwHash([string]$pw, [byte[]]$salt, [int]$iter) {
  $k = New-Object Security.Cryptography.Rfc2898DeriveBytes($pw, $salt, $iter, [Security.Cryptography.HashAlgorithmName]::SHA256)
  try { [Convert]::ToBase64String($k.GetBytes(32)) } finally { $k.Dispose() }
}
function Test-Same([string]$a, [string]$b) {      # 시간 차이로 짐작하지 못하게 끝까지 비교한다
  if ($a.Length -ne $b.Length) { return $false }
  $d = 0; for ($i = 0; $i -lt $a.Length; $i++) { $d = $d -bor ([int][char]$a[$i] -bxor [int][char]$b[$i]) }
  return ($d -eq 0)
}
function Get-Sha256([string]$s) { $h = [Security.Cryptography.SHA256]::Create(); try { ([BitConverter]::ToString($h.ComputeHash([Text.Encoding]::UTF8.GetBytes($s)))).Replace('-', '').ToLower() } finally { $h.Dispose() } }
function New-Session($Root, [string]$userId) {
  $b = New-Object byte[] 32; $r = [Security.Cryptography.RandomNumberGenerator]::Create(); $r.GetBytes($b); $r.Dispose()
  $token = [Convert]::ToBase64String($b).Replace('+', '-').Replace('/', '_').TrimEnd('=')
  $now = [DateTime]::UtcNow
  $keep = @(Read-Store $Root 'sessions.json' 'sessions' | Where-Object { [DateTime]::Parse($_.expires).ToUniversalTime() -gt $now })
  $keep += [ordered]@{ th = (Get-Sha256 $token); user = $userId; expires = $now.AddDays(7).ToString('o') }
  Write-Store $Root 'sessions.json' 'sessions' $keep
  return $token
}
function Get-SessionUser($Root, [string]$authz) {
  if (-not $authz -or $authz -notmatch '^Bearer\s+(\S{20,80})$') { return $null }
  $th = Get-Sha256 $Matches[1]; $now = [DateTime]::UtcNow
  $s = Read-Store $Root 'sessions.json' 'sessions' | Where-Object { $_.th -eq $th -and [DateTime]::Parse($_.expires).ToUniversalTime() -gt $now } | Select-Object -First 1
  if ($s) { return [string]$s.user } else { return $null }
}
function Resp($code, $obj) { @{ Code = $code; Json = (ConvertTo-Json -InputObject $obj -Depth 6 -Compress) } }

# 기록에는 이것만 저장한다(여행 유형, 가족 동반, 날씨 보기, 오늘 갈 곳, 취향 답). 그 밖의 값은 버린다.
function Get-CleanRecord($d) {
  $ans = [ordered]@{}
  if ($d -and $d.ans) { foreach ($p in $d.ans.PSObject.Properties) { if ($p.Name -match '^[1-4]$' -and "$($p.Value)".Length -le 20) { $ans[$p.Name] = "$($p.Value)" } } }
  $today = $null; if ($d -and $d.today -and "$($d.today)" -match '^\d{1,3}$') { $today = [int]$d.today }
  [ordered]@{
    type    = $(if ($d -and $d.type) { "$($d.type)".Substring(0, [Math]::Min(20, "$($d.type)".Length)) } else { $null })
    family  = [bool]($d -and $d.family)
    weather = $(if ($d -and $d.weather -eq 'sun') { 'sun' } else { 'rain' })
    today   = $today
    ans     = $ans
    saved   = [DateTime]::UtcNow.ToString('o')
  }
}

function Invoke-Auth($Root, [string]$path, [string]$method, [string]$body, [string]$authz) {
  $mutex = New-Object Threading.Mutex($false, 'jejugilzabi-auth-data')
  if (-not $mutex.WaitOne(8000)) { return (Resp 503 @{ error = '잠시 뒤에 다시 해 주세요' }) }
  try {
    $in = $null; if ($body) { try { $in = $body | ConvertFrom-Json } catch { return (Resp 400 @{ error = '요청을 읽지 못했어요' }) } }
    if ($path -eq '/api/signup' -or $path -eq '/api/login') {
      if ($method -ne 'POST') { return (Resp 405 @{ error = 'POST only' }) }
      $id = "$($in.id)".Trim().ToLowerInvariant(); $pw = "$($in.password)"
      if ($id -notmatch '^[a-z0-9_]{4,20}$') { return (Resp 400 @{ error = '아이디는 영문 소문자·숫자·밑줄 4~20자로 써 주세요' }) }
      if ($pw.Length -lt 8 -or $pw.Length -gt 64) { return (Resp 400 @{ error = '비밀번호는 8~64자로 써 주세요' }) }
      $users = @(Read-Store $Root 'users.json' 'users'); $u = $users | Where-Object { $_.id -eq $id } | Select-Object -First 1
      if ($path -eq '/api/signup') {
        if ($u) { return (Resp 409 @{ error = '이미 있는 아이디예요' }) }
        $salt = New-Object byte[] 16; $r = [Security.Cryptography.RandomNumberGenerator]::Create(); $r.GetBytes($salt); $r.Dispose()
        $users += [ordered]@{ id = $id; algo = 'PBKDF2-SHA256'; iter = $script:Iter; salt = [Convert]::ToBase64String($salt); hash = (New-PwHash $pw $salt $script:Iter); created = [DateTime]::UtcNow.ToString('o'); fails = 0; lockUntil = $null }
        Write-Store $Root 'users.json' 'users' $users
        return (Resp 200 @{ token = (New-Session $Root $id); user = $id })
      }
      # 로그인: 없는 아이디도 같은 시간을 들여 계산하고, 같은 말로 거절한다.
      $bad = Resp 401 @{ error = '아이디나 비밀번호가 맞지 않아요' }
      if (-not $u) { [void](New-PwHash $pw (New-Object byte[] 16) $script:Iter); return $bad }
      if ($u.lockUntil -and [DateTime]::Parse($u.lockUntil).ToUniversalTime() -gt [DateTime]::UtcNow) { return (Resp 429 @{ error = '여러 번 틀려서 잠시 막았어요. 10분 뒤에 다시 해 주세요' }) }
      $ok = Test-Same (New-PwHash $pw ([Convert]::FromBase64String($u.salt)) ([int]$u.iter)) ([string]$u.hash)
      $users = @($users | ForEach-Object {
        if ($_.id -eq $id) {
          if ($ok) { $_.fails = 0; $_.lockUntil = $null }
          else { $_.fails = [int]$_.fails + 1; if ($_.fails -ge 5) { $_.fails = 0; $_.lockUntil = [DateTime]::UtcNow.AddMinutes(10).ToString('o') } }
        }
        $_ })
      Write-Store $Root 'users.json' 'users' $users
      if (-not $ok) { return $bad }
      return (Resp 200 @{ token = (New-Session $Root $id); user = $id })
    }
    $user = Get-SessionUser $Root $authz
    if ($path -eq '/api/logout') {
      if ($authz -match '^Bearer\s+(\S+)$') { $th = Get-Sha256 $Matches[1]; Write-Store $Root 'sessions.json' 'sessions' @(Read-Store $Root 'sessions.json' 'sessions' | Where-Object { $_.th -ne $th }) }
      return (Resp 200 @{ ok = $true })
    }
    if ($path -eq '/api/records') {
      if (-not $user) { return (Resp 401 @{ error = '로그인이 필요해요' }) }
      $recs = @(Read-Store $Root 'records.json' 'records')
      if ($method -eq 'GET') { $r = $recs | Where-Object { $_.user -eq $user } | Select-Object -First 1; return (Resp 200 @{ user = $user; record = $(if ($r) { $r.data } else { $null }) }) }
      if ($method -eq 'PUT') {
        $recs = @($recs | Where-Object { $_.user -ne $user }); $recs += [ordered]@{ user = $user; data = (Get-CleanRecord $in) }
        Write-Store $Root 'records.json' 'records' $recs; return (Resp 200 @{ ok = $true })
      }
      return (Resp 405 @{ error = 'GET 또는 PUT' })
    }
    return (Resp 404 @{ error = 'not found' })
  } catch { return (Resp 500 @{ error = '서버 오류' }) }
  finally { $mutex.ReleaseMutex(); $mutex.Dispose() }
}
