# 슬라이드(slides.html)와 발표 대본으로 mp4 영상을 만든다.
#  1) Chrome 헤드리스로 단계별 그림 24장 저장 (slides.html?cap=장-순서)
#  2) 윈도 내장 한국어 음성(Heami)으로 문장별 소리 파일 만들기 (대본 문장이 컴퓨터 밖으로 나가지 않음)
#  3) FFmpeg 로 그림 + 소리를 단계별 조각 영상으로 만든 뒤 이어 붙이기
# 사용: 테스트 서버(tools\test-ai-server.ps1)가 켜져 있어야 한다. powershell -File tools\make-video.ps1
param([string]$Base = 'http://localhost:8787', [double]$Pad = 0.6)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Root = Split-Path -Parent $PSScriptRoot
$Work = Join-Path $env:TEMP 'jeju-video-work'      # 한글 없는 경로에서 작업
$OutDir = Join-Path $Root 'video'
New-Item -ItemType Directory -Force $Work, $OutDir | Out-Null

# --- 도구 찾기 ---
$ffmpeg = (Get-Command ffmpeg -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $ffmpeg) { $ffmpeg = (Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter ffmpeg.exe -ErrorAction SilentlyContinue | Select-Object -First 1).FullName }
if (-not $ffmpeg) { throw 'ffmpeg 를 찾지 못했어요.' }
$ffprobe = Join-Path (Split-Path $ffmpeg) 'ffprobe.exe'
$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) { throw 'Chrome 또는 Edge 를 찾지 못했어요.' }
try { Invoke-WebRequest "$Base/slides.html" -UseBasicParsing -TimeoutSec 5 | Out-Null } catch { throw "테스트 서버($Base)가 꺼져 있어요." }

# --- 대본: 번호 = 장-순서. text 가 비면 소리 없이 hold 초만 보여 줌 ---
$steps = @(
  @{ k='1-0'; text='';  hold=1.0 }
  @{ k='1-1'; text='제주에는 오름이 정말 많습니다.' }
  @{ k='1-2'; text='그래서 어디부터 가야 할지 고민입니다.' }
  @{ k='1-3'; text='정보는 여기저기 흩어져 있습니다. 고르기가 쉽지 않습니다.' }
  @{ k='2-0'; text='';  hold=0.8 }
  @{ k='2-1'; text='제주 여행 도우미를 소개합니다.' }
  @{ k='2-2'; text='여행 조건을 말하면 오름 코스를 짜 줍니다.' }
  @{ k='2-3'; text='제주를 처음 오는 여행객을 위한 앱입니다.' }
  @{ k='3-0'; text='';  hold=1.5 }
  @{ k='3-1'; text='직접 써 보겠습니다. 가입 없이 쓸 수 있어서 로그인 없이 쓰기를 누릅니다.' }
  @{ k='3-2'; text='오른쪽 아래 도우미를 엽니다. 내일 가족이랑 갈 코스를 짜 달라고 보냅니다.' }
  @{ k='3-3'; text='모르는 조건은 앱이 먼저 되묻습니다. 시간과 이동수단을 짧게 답합니다.' }
  @{ k='3-4'; text='조건이 모이면 순서와 이유가 담긴 코스가 나옵니다. 마음에 들면 이 코스로 정합니다.' }
  @{ k='4-0'; text='';  hold=1.0 }
  @{ k='4-1'; text='믿고 쓸 수 있게 만들었습니다. 첫째, 모르는 조건은 되묻습니다.' }
  @{ k='4-2'; text='둘째, 저장된 정보 안에서만 추천합니다.' }
  @{ k='4-3'; text='셋째, 없으면 없다고 솔직하게 말합니다.' }
  @{ k='5-0'; text='';  hold=1.0 }
  @{ k='5-1'; text='지금은 로그인과 기록 저장, 오름 도우미 챗봇까지 만들었습니다.' }
  @{ k='5-2'; text='다음에는 진짜 에이아이를 연결할 계획입니다. 그리고 인터넷에 배포할 계획입니다.' }
  @{ k='6-0'; text='';  hold=0.8 }
  @{ k='6-1'; text='이제 오름 코스는,' }
  @{ k='6-2'; text='말만 하세요.' }
  @{ k='6-3'; text='감사합니다.' }
)

# --- 1) 그림 저장 ---
$prof = Join-Path $Work 'chrome-profile'
foreach ($s in $steps) {
  $png = Join-Path $Work ("f-" + $s.k + ".png"); $s.png = $png
  if (Test-Path $png) { Remove-Item $png -Force }
  $url = "$Base/slides.html?cap=$($s.k)"
  $args = "--headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 --window-size=1920,1080 --user-data-dir=`"$prof`" --virtual-time-budget=4000 --screenshot=`"$png`" `"$url`""
  $p = Start-Process -FilePath $chrome -ArgumentList $args -PassThru -WindowStyle Hidden
  if (-not $p.WaitForExit(40000)) { $p.Kill() }
  if (-not (Test-Path $png)) { throw "그림 저장 실패: $($s.k)" }
}
"그림 $($steps.Count)장 저장"

# --- 2) 소리 만들기 (윈도 내장 한국어 음성) ---
Add-Type -AssemblyName System.Speech
$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$voice = $synth.GetInstalledVoices() | Where-Object { $_.VoiceInfo.Culture.Name -eq 'ko-KR' } | Select-Object -First 1
if (-not $voice) { throw '한국어 음성이 없어요.' }
$synth.SelectVoice($voice.VoiceInfo.Name); $synth.Rate = 0
foreach ($s in $steps) {
  if (-not $s.text) { continue }
  $wav = Join-Path $Work ("a-" + $s.k + ".wav"); $s.wav = $wav
  $synth.SetOutputToWaveFile($wav); $synth.Speak($s.text); $synth.SetOutputToNull()
}
$synth.Dispose()
"소리 만들기 끝 (목소리: $($voice.VoiceInfo.Name))"

# --- 3) 조각 영상 → 이어 붙이기 ---
$list = @(); $total = 0.0; $log = @()
foreach ($s in $steps) {
  $clip = Join-Path $Work ("c-" + $s.k + ".mp4")
  if ($s.text) {
    $d = [double](& $ffprobe -v error -show_entries format=duration -of csv=p=0 $s.wav) + $Pad
    & $ffmpeg -y -v error -loop 1 -framerate 30 -t $d -i $s.png -i $s.wav -af "aresample=44100,aformat=channel_layouts=stereo,apad=whole_dur=$d" -t $d -c:v libx264 -tune stillimage -pix_fmt yuv420p -r 30 -c:a aac -ar 44100 -b:a 160k $clip
  } else {
    $d = [double]$s.hold
    & $ffmpeg -y -v error -loop 1 -framerate 30 -t $d -i $s.png -f lavfi -i "anullsrc=r=44100:cl=stereo" -t $d -c:v libx264 -tune stillimage -pix_fmt yuv420p -r 30 -c:a aac -ar 44100 -b:a 160k $clip
  }
  if ($LASTEXITCODE -ne 0) { throw "조각 영상 실패: $($s.k)" }
  $list += "file '" + ($clip -replace '\\', '/') + "'"
  $log += ('{0}  {1,5:N1}초  {2}' -f $s.k, $d, $s.text); $total += $d
}
$listFile = Join-Path $Work 'list.txt'
[IO.File]::WriteAllLines($listFile, $list, (New-Object Text.UTF8Encoding($false)))
$tmpOut = Join-Path $Work 'out.mp4'
& $ffmpeg -y -v error -f concat -safe 0 -i $listFile -c copy -movflags +faststart $tmpOut
if ($LASTEXITCODE -ne 0) { throw '이어 붙이기 실패' }
$final = Join-Path $OutDir '제주여행도우미_발표영상.mp4'
Copy-Item $tmpOut $final -Force
[IO.File]::WriteAllLines((Join-Path $OutDir '타임라인.txt'), (@('번호  길이  읽은 문장') + $log + ('합계 {0:N1}초 ({1}분 {2:N0}초)' -f $total, [math]::Floor($total / 60), ($total % 60))), (New-Object Text.UTF8Encoding($true)))
"완성: $final  / 합계 $([math]::Round($total,1))초"
