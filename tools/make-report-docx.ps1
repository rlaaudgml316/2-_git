# 설문 리포트(분석 결과, 인사이트, 대표 그룹)를 Word 파일(report.docx)로 만든다. 그래프 대신 표를 쓴다.
# 실행: powershell -File tools\make-report-docx.ps1
# 내용은 report.html에 표시되는 결과와 같다. 응답이 바뀌면 아래 데이터 블록을 함께 고친다.
param([string]$Out = (Join-Path $PSScriptRoot '..\report.docx'))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression

# ---------- 데이터 ----------
$notice = '시험용 가상 응답입니다. 이 리포트의 응답은 Apps Script로 만든 가짜 데이터라 실제 여행자의 의견이 아니에요. 기획서의 조사 결과로 쓰지 마세요.'
$tiles = @(@('응답 수', '50명'), @('교통을 불편 영역으로 꼽은 비율', '48%'), @('1박 2일~2박 3일 체류', '50%'), @('자유 의견을 남긴 응답', '32명'))
$qs = @(
  @{ title = 'Q1. 제주에는 어떤 방식으로 오셨나요?'; meta = '하나 선택 · 응답 50명'; head = @('보기', '응답 수', '비율'); w = @(5200, 2200, 2238)
     rows = @(@('가족·친구와 여행', '20명', '40%'), @('혼자 여행', '14명', '28%'), @('단체 여행', '8명', '16%'), @('외국인 여행자', '8명', '16%'))
     notes = @('가장 많은 응답은 가족·친구와 여행(40%, 20명)이에요.', '국내 거주자가 84%이고, 혼자 여행은 28%예요. 단체와 외국인은 각각 16%예요.', '응답자가 가족·친구 여행에 쏠려 있어서 아래 결과도 이들의 경험이 가장 크게 반영돼요.') },
  @{ title = 'Q2. 제주에서 머무는 기간은 어느 정도인가요?'; meta = '하나 선택 · 응답 50명'; head = @('보기', '응답 수', '비율'); w = @(5200, 2200, 2238)
     rows = @(@('당일', '4명', '8%'), @('1박 2일~2박 3일', '25명', '50%'), @('3박 4일~4박 5일', '17명', '34%'), @('5박 이상(한 달 살기 포함)', '4명', '8%'))
     notes = @('가장 많은 기간은 1박 2일~2박 3일로 50%(25명)이고, 3박 4일~4박 5일이 34%로 뒤를 이어요.', '1박 2일부터 4박 5일까지가 84%라서 짧은 일정에서 바로 쓸 수 있는 정보가 중요해요.', '5박 이상은 4명뿐인데 그중 3명이 혼자 여행자예요.') },
  @{ title = 'Q4. 여행 중 가장 불편했던 영역은 무엇인가요?'; meta = '최대 2개 선택 · 응답 50명 · 응답자 기준 비율이라 합이 100%를 넘어요'; head = @('보기', '응답 수', '비율'); w = @(5200, 2200, 2238)
     rows = @(@('교통 (대중교통 배차, 렌터카 이용, 주차)', '24명', '48%'), @('음식 (맛집 정보, 웨이팅, 가격)', '23명', '46%'), @('숙소 (예약, 위치, 정보 부족)', '14명', '28%'), @('불편한 점이 없었다', '9명', '18%'))
     notes = @('가장 많이 꼽힌 영역은 교통 48%, 음식 46%로 비슷하고, 숙소는 28%예요.', '여행 유형마다 달라요. 가족·친구 여행자의 70%가 교통을 꼽았고, 단체 여행자는 63%가 숙소를, 13%만 교통을 꼽았어요.', '"불편한 점이 없었다"는 18%뿐이라 대부분이 어딘가에서 불편을 겪었어요.') }
)
$q10 = @{ title = 'Q10. 불편이나 앱에 바라는 점 (자유 의견)'; meta = '주관식 · 32명 답변(64%) · 비슷한 내용끼리 묶어 많이 나온 순서'
  head = @('주제', '건수', '비율', '답변 예시'); w = @(2000, 900, 900, 5838)
  rows = @(
    @('대중교통·버스', '8건', '25%', "대중교통으로 갈 수 있는 곳만 따로 모아 보고 싶어요. (3건)`n버스 대절 정보를 한 곳에서 볼 수 있으면 좋겠어요. (3건)`n버스 환승이 복잡해서 길 찾기가 어려웠어요.`n버스 배차 간격이 너무 길어서 렌터카 없이 다니기 힘들었어요."),
    @('언어·결제', '5건', '16%', "Taxi drivers could not understand my destination. A map with Korean names would help. (2건)`nIt was hard to find bus information in English.`nPlease add menu and sign translation. It would help a lot.`nSome local restaurants did not accept my overseas card."),
    @('식당·영업·혼잡 정보', '4건', '13%', "단체 예약이 가능한 식당을 찾기 어려웠어요. (2건)`nI wanted to know which places are open and how crowded they are.`n혼밥 가능한 맛집과 게스트하우스 정보를 모아 주세요."),
    @('이동 시간·교통 할인', '3건', '9%', "숙소에서 관광지까지 이동 시간이 정확히 나오면 좋겠습니다. (2건)`n오래 머물 때 쓸 수 있는 교통 정기권이나 할인이 있으면 좋겠어요."),
    @('주차', '3건', '9%', "주차 자리를 찾느라 시간을 많이 썼어요. (2건)`n사진 찍기 좋은 곳과 주차장 정보를 같이 보여주는 앱이 있으면 좋겠어요."),
    @('날씨·실내 장소 추천', '3건', '9%', "비 오는 날 아이와 갈 만한 실내 장소 추천이 필요했어요. (2건)`n비 오는 날 갈 만한 실내 데이트 장소 추천이 필요했어요."),
    @('아이·가족 동반 정보', '3건', '9%', "아이와 함께 갈 수 있는 식당인지 한눈에 알 수 있으면 좋겠어요. (2건)`n유모차로 이동할 수 있는 곳인지 정보가 있으면 좋겠습니다."),
    @('숙소·장기 체류', '2건', '6%', "인원이 많을 때 숙소 구하기가 힘들었습니다.`n장기 숙박 정보와 근처 마트, 병원 정보가 필요했어요."),
    @('안전·야간', '1건', '3%', '밤에 늦게까지 다니기 불안했어요.'))
  notes = @('답변한 32명 중 대중교통·버스 이야기가 8건(25%)으로 가장 많아요. 객관식(Q4)에서 교통이 1위였던 흐름과 같아요.', '언어·결제 5건은 모두 영어로 쓴 답변이라 외국인 여행자의 불편이 뚜렷했어요.', '이동·주차·식당처럼 "가기 전에 미리 알고 싶은 정보"가 대부분이라 코스 정보 화면에 넣을 항목을 정하는 데 참고할 수 있어요.') }
$insights = @(
  @('교통이 가장 큰 불편이고, 그중에서도 대중교통이 핵심이에요', '교통을 꼽은 응답 24명(48%), 자유 의견 1위도 대중교통·버스 8건(25%)', '장소·코스마다 "대중교통으로 갈 수 있는지", 배차 간격, 주차 가능 여부를 첫 화면 필터로 보여 줘요.'),
  @('음식 정보도 교통만큼 중요한데, 필요한 건 "갈 수 있는지"예요', '음식을 꼽은 응답 23명(46%)으로 교통(48%)과 거의 같고, 식당 관련 자유 의견 4건은 예약·영업·혼잡 이야기', '식당 카드에 영업 여부, 붐비는 시간, 예약과 단체 이용 가능 여부를 함께 표시해요.'),
  @('여행 유형마다 불편한 영역이 달라요', '가족·친구 여행자는 14/20명(70%)이 교통, 단체 여행자는 5/8명(63%)이 숙소를 꼽고 교통은 13%뿐', '처음에 여행 유형(혼자·가족·단체·외국인)을 한 번 고르게 하고, 유형별로 첫 화면의 정보 순서를 바꿔요.'),
  @('대부분 짧게 머물러요. 1박 2일 기준이 기본이어야 해요', '1박 2일~2박 3일 25명(50%), 1~4박 합계 42명(84%), 5박 이상은 4명(8%)', '"1박 2일 모델 코스"를 기본 추천으로 두고, 일정 길이를 고르면 이동 시간까지 넣어 동선을 짜 줘요.'),
  @('외국인 여행자는 언어와 결제에서 막혀요', '외국인 응답 8명(16%), 언어·결제 자유 의견 5건은 모두 영어 답변(택시 행선지, 영어 버스 정보, 메뉴 번역, 해외 카드)', '영어 화면을 지원하고, 지명을 한글·영문으로 함께 보여 주며, 택시 기사에게 보여 줄 한글 목적지 카드와 해외 카드 결제 가능 표시를 넣어요.'))
$groups = @(
  @('그룹 1', '함께 움직이는 가족·친구 여행자', '20명', '40%', @('가족 또는 친구와 여행 (국내 거주)', '1박 2일~2박 3일 13/20명 (65%)', '교통 70% (다음은 음식 55%, 불편 없음 10%)', "주차 위치와 주차 가능 정보 / 비 오는 날 갈 만한 실내 장소 추천 / 아이와 갈 수 있는 식당·유모차 이동 정보`n(자유 의견 12건 중 3건씩, 3가지 동률)")),
  @('그룹 2', '혼자 떠나는 자유 여행자', '14명', '28%', @('혼자 여행 (국내 거주)', '1박 2일~2박 3일과 3박 4일~4박 5일이 동률, 각 5/14명 (36%)', '음식 43% (다음은 숙소 36%, 불편 없음 29%)', "대중교통·버스 정보 모아 보기`n(자유 의견 8건 중 4건) 예: ""대중교통으로 갈 수 있는 곳만 따로 모아 보고 싶어요.""")),
  @('그룹 3', '한꺼번에 움직이는 단체 여행자', '8명', '16%', @('단체 여행(회사, 동호회 등) (국내 거주)', '1박 2일~2박 3일 5/8명 (63%)', '숙소 63% (다음은 음식 38%, 불편 없음 13%)', "대중교통·버스 정보 모아 보기`n(자유 의견 6건 중 3건) 예: ""버스 대절 정보를 한 곳에서 볼 수 있으면 좋겠어요.""")),
  @('그룹 4', '언어가 걸리는 외국인 여행자', '8명', '16%', @('외국인 여행자 (해외 거주)', '3박 4일~4박 5일 5/8명 (63%)', '교통 63% (다음은 음식 38%, 불편 없음 25%)', "영어 지원, 메뉴·표지 번역, 한글 목적지 안내`n(자유 의견 6건 중 5건)")))
$groupLabels = @('동행', '체류', '가장 큰 불편', '가장 원하는 기능')
$groupNotes = @('나눈 기준: 설문 항목이 네 개뿐이라 통계로 묶는 대신, 응답이 가장 뚜렷하게 갈린 "누구와 왔는가(Q1)"로 나눴어요.', '빠진 정보: 이 설문에는 연령과 이동 수단을 묻는 문항이 없어서 그룹의 연령·이동 수단은 알 수 없어요. 다음 설문에 "연령대"와 "주로 이용한 이동 수단(렌터카·버스·택시)"을 넣으면 그룹을 더 정확히 그릴 수 있어요.', '읽는 법: 그룹별 응답이 8~20명이라 비율은 대략적인 경향으로만 봐요. 자유 의견은 건수가 적어 "가장 원하는 기능"이 동률일 수 있어요.')
$footnote = '폼에 Q1이 두 번 들어 있어서 첫 번째 Q1 응답만 사용했어요. Q4는 최대 2개까지 고르는 문항이라 비율의 합이 100%를 넘어요. 이 응답은 시험용 가상 데이터라서 인사이트는 리포트 형식을 확인하는 예시예요.'

# ---------- XML 도우미 ----------
function X([string]$s) { [Security.SecurityElement]::Escape($s) }
$F = '<w:rFonts w:ascii="맑은 고딕" w:hAnsi="맑은 고딕" w:eastAsia="맑은 고딕" w:cs="맑은 고딕"/>'
function Run([string]$t, [bool]$b = $false, [int]$sz = 0, [string]$color = '') {
  $pr = $F; if ($b) { $pr += '<w:b/>' }; if ($color) { $pr += "<w:color w:val=`"$color`"/>" }; if ($sz) { $pr += "<w:sz w:val=`"$sz`"/><w:szCs w:val=`"$sz`"/>" }
  $parts = $t -split "`n"; $inner = ''
  for ($i = 0; $i -lt $parts.Count; $i++) { if ($i -gt 0) { $inner += '<w:br/>' }; $inner += "<w:t xml:space=`"preserve`">$(X $parts[$i])</w:t>" }
  "<w:r><w:rPr>$pr</w:rPr>$inner</w:r>"
}
function Para([string]$t, [string]$style = '', [bool]$b = $false, [int]$sz = 0, [string]$color = '', [int]$after = -1, [int]$ind = 0) {
  $pp = ''; if ($style) { $pp += "<w:pStyle w:val=`"$style`"/>" }
  if ($after -ge 0) { $pp += "<w:spacing w:after=`"$after`"/>" }
  if ($ind) { $pp += "<w:ind w:left=`"$ind`" w:hanging=`"$ind`"/>" }
  "<w:p><w:pPr>$pp</w:pPr>$(Run $t $b $sz $color)</w:p>"
}
function Bullets($items) { ($items | ForEach-Object { Para ('• ' + $_) '' $false 0 '' 60 260 }) -join '' }
function Cell([string]$t, [int]$w, [bool]$head = $false, [bool]$bold = $false, [string]$fill = '') {
  $tc = "<w:tcW w:w=`"$w`" w:type=`"dxa`"/>"
  if ($head) { $fill = '0A5C6B' }
  if ($fill) { $tc += "<w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"$fill`"/>" }
  $color = if ($head) { 'FFFFFF' } else { '' }
  "<w:tc><w:tcPr>$tc</w:tcPr><w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"40`"/></w:pPr>$(Run $t ($head -or $bold) 20 $color)</w:p></w:tc>"
}
function Table($head, $rows, $w, [bool]$firstColLabel = $false) {
  $grid = ($w | ForEach-Object { "<w:gridCol w:w=`"$_`"/>" }) -join ''
  $b = '<w:tbl><w:tblPr><w:tblW w:w="0" w:type="auto"/><w:tblBorders>'
  foreach ($e in 'top', 'left', 'bottom', 'right', 'insideH', 'insideV') { $b += "<w:$e w:val=`"single`" w:sz=`"4`" w:space=`"0`" w:color=`"B7D3D8`"/>" }
  $b += '</w:tblBorders><w:tblLayout w:type="fixed"/><w:tblCellMar><w:left w:w="100" w:type="dxa"/><w:right w:w="100" w:type="dxa"/></w:tblCellMar></w:tblPr>' + "<w:tblGrid>$grid</w:tblGrid>"
  if ($head) { $b += '<w:tr><w:trPr><w:cantSplit/><w:tblHeader/></w:trPr>'; for ($i = 0; $i -lt $head.Count; $i++) { $b += Cell $head[$i] $w[$i] $true }; $b += '</w:tr>' }
  foreach ($r in $rows) {
    $b += '<w:tr><w:trPr><w:cantSplit/></w:trPr>'
    for ($i = 0; $i -lt $r.Count; $i++) { if ($firstColLabel -and $i -eq 0) { $b += Cell $r[$i] $w[$i] $false $true 'E3F4F6' } else { $b += Cell $r[$i] $w[$i] } }
    $b += '</w:tr>'
  }
  $b + '</w:tbl>' + (Para '' '' $false 0 '' 120)
}

# ---------- 본문 ----------
$body = ''
$body += Para '제주 여행자 불편 사항 설문 리포트' 'Title'
$body += Para '분석 결과 · 인사이트 · 대표 그룹(페르소나)   |   응답 50개 (docs/설문결과.xlsx)' '' $false 20 '5B6B70' 160
$body += Table $null @(, @($notice)) @(9638) $false
$body += Para '1. 한눈에 보기' 'Heading1'
$body += Table @('항목', '결과') ($tiles) @(6200, 3438) $true
$no = 2
foreach ($q in $qs) {
  $body += Para "$no. $($q.title)" 'Heading1'; $no++
  $body += Para $q.meta '' $false 18 '5B6B70' 80
  $body += Table $q.head $q.rows $q.w $false
  $body += Para '분석' '' $true 20 '0A5C6B' 40
  $body += Bullets $q.notes
}
$body += Para "$no. $($q10.title)" 'Heading1'; $no++
$body += Para $q10.meta '' $false 18 '5B6B70' 80
$body += Table $q10.head $q10.rows $q10.w $true
$body += Para '분석' '' $true 20 '0A5C6B' 40
$body += Bullets $q10.notes
$body += Para "$no. 인사이트 5가지" 'Heading1'; $no++
$irows = @(); for ($i = 0; $i -lt $insights.Count; $i++) { $irows += , @([string]($i + 1), $insights[$i][0], $insights[$i][1], $insights[$i][2]) }
$body += Table @('번호', '인사이트', '근거 숫자', '앱에 반영하면') $irows @(600, 2400, 3200, 3438) $false
$body += Para "$no. 대표 그룹(페르소나) 4개" 'Heading1'
$body += Para '동행 유형(Q1)으로 나눈 뒤 체류 기간, 불편 영역, 자유 의견을 비교했어요.' '' $false 18 '5B6B70' 80
$grows = $groups | ForEach-Object { , @($_[0], $_[1], $_[2], $_[3]) }
$body += Table @('그룹', '이름', '인원', '비율') $grows @(1200, 5238, 1600, 1600) $false
foreach ($g in $groups) {
  $body += Para "$($g[0]). $($g[1])  ($($g[2]) · $($g[3]))" 'Heading2'
  $drows = @(); for ($i = 0; $i -lt 4; $i++) { $drows += , @($groupLabels[$i], $g[4][$i]) }
  $drows = @($drows[0], $drows[1], @('연령·이동 수단', '설문에 묻지 않아 알 수 없어요'), $drows[2], $drows[3])
  $body += Table $null $drows @(2200, 7438) $true
}
$body += Para '그룹 분석 메모' '' $true 20 '0A5C6B' 40
$body += Bullets $groupNotes
$body += Para $footnote '' $false 18 '5B6B70' 0

$sect = '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="567" w:footer="567" w:gutter="0"/></w:sectPr>'
$ns = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"'
$doc = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><w:document $ns><w:body>$body$sect</w:body></w:document>"
$styles = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><w:styles xmlns:w=`"http://schemas.openxmlformats.org/wordprocessingml/2006/main`"><w:docDefaults><w:rPrDefault><w:rPr>$F<w:sz w:val=`"21`"/><w:szCs w:val=`"21`"/><w:lang w:val=`"ko-KR`" w:eastAsia=`"ko-KR`"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after=`"80`" w:line=`"276`" w:lineRule=`"auto`"/></w:pPr></w:pPrDefault></w:docDefaults>" +
  '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>' +
  '<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:qFormat/><w:pPr><w:spacing w:before="0" w:after="60"/></w:pPr><w:rPr><w:b/><w:color w:val="0A3D4A"/><w:sz w:val="44"/><w:szCs w:val="44"/></w:rPr></w:style>' +
  '<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="320" w:after="100"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:color w:val="0A5C6B"/><w:sz w:val="28"/><w:szCs w:val="28"/></w:rPr></w:style>' +
  '<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="200" w:after="80"/><w:outlineLvl w:val="1"/></w:pPr><w:rPr><w:b/><w:color w:val="0E7C8F"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr></w:style></w:styles>'

$files = [ordered]@{
  '[Content_Types].xml' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/></Types>'
  '_rels/.rels' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
  'word/_rels/document.xml.rels' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'
  'word/document.xml' = $doc
  'word/styles.xml' = $styles
}
if (Test-Path $Out) { Remove-Item $Out -Force }
$fs = [IO.File]::Open($Out, 'Create'); $zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
$utf8 = New-Object Text.UTF8Encoding($false)
foreach ($n in $files.Keys) { $w = $zip.CreateEntry($n).Open(); $by = $utf8.GetBytes($files[$n]); $w.Write($by, 0, $by.Length); $w.Dispose() }
$zip.Dispose(); $fs.Dispose()
Write-Host "만들었습니다: $Out"
