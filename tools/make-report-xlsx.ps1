# docs\설문결과.xlsx 의 응답을 집계해 문항별 시트 + 연결된 차트가 있는 report.xlsx 를 만든다.
# 실행: powershell -File tools\make-report-xlsx.ps1
# 표의 숫자(노란 칸)를 고치면 비율(수식)과 차트가 함께 바뀐다.
param(
  [string]$In = (Join-Path $PSScriptRoot '..\docs\설문결과.xlsx'),
  [string]$Out = (Join-Path $PSScriptRoot '..\report.xlsx')
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# ---------- 1. 응답 읽기 ----------
$zin = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $In))
function Read-Entry([string]$n) { $s = New-Object IO.StreamReader($zin.GetEntry($n).Open()); $t = $s.ReadToEnd(); $s.Dispose(); $t }
$ss = @(); ([xml](Read-Entry 'xl/sharedStrings.xml')).sst.si | ForEach-Object { $ss += $_.InnerText }
$sheet = [xml](Read-Entry 'xl/worksheets/sheet1.xml'); $zin.Dispose()
$rows = @()
foreach ($r in $sheet.worksheet.sheetData.row) {
  $o = @{}
  foreach ($c in $r.c) {
    $col = $c.r -replace '\d', ''; $v = $c.v
    if ($c.t -eq 's') { $v = $ss[[int]$c.v] } elseif ($c.t -eq 'inlineStr') { $v = $c.is.InnerText }
    $o[$col] = $v
  }
  $rows += , $o
}
$data = $rows | Select-Object -Skip 1 | ForEach-Object { [pscustomobject]@{ q1 = $_['B']; q2 = $_['D']; q4 = [string]$_['E']; q10 = [string]$_['F'] } }
$RespCount = @($data).Count

# ---------- 2. 집계 ----------
$q1Def = @(@('국내 거주 / 가족 또는 친구와 여행', '가족·친구와 여행'), @('국내 거주 / 혼자 여행', '혼자 여행'), @('국내 거주 / 단체 여행(회사, 동호회 등)', '단체 여행'), @('해외 거주 / 외국인 여행자', '외국인 여행자'))
$q2Def = @(@('당일', '당일'), @('1박 2일 ~ 2박 3일', '1박 2일~2박 3일'), @('3박 4일 ~ 4박 5일', '3박 4일~4박 5일'), @('5박 이상 (한 달 살기 포함)', '5박 이상(한 달 살기 포함)'))
$q4Def = @(@('교통', '교통'), @('음식', '음식'), @('숙소', '숙소'), @('불편한 점이 없었다', '불편 없음'))
$themes = @(@('언어·결제', '(?i)english|taxi|translation|overseas card'), @('대중교통·버스', '버스|대중교통'), @('이동 시간·교통 할인', '이동 시간|정기권'), @('주차', '주차'), @('날씨·실내 장소 추천', '비 오는 날'), @('아이·가족 동반 정보', '아이와|유모차'), @('식당·영업·혼잡 정보', '(?i)식당|맛집|혼밥|open|crowded'), @('숙소·장기 체류', '숙소 구하기|숙박'), @('안전·야간', '불안'))

$q1 = $q1Def | ForEach-Object { $k = $_[0]; , @($_[1], @($data | Where-Object { $_.q1 -eq $k }).Count) }
$q2 = $q2Def | ForEach-Object { $k = $_[0]; , @($_[1], @($data | Where-Object { $_.q2 -eq $k }).Count) }
$q4 = $q4Def | ForEach-Object { $k = $_[0]; , @($_[1], @($data | Where-Object { $_.q4 -like "*$k*" }).Count) }
$tc = @{}; foreach ($t in $themes) { $tc[$t[0]] = 0 }; $tc['기타'] = 0
foreach ($a in ($data | Where-Object { $_.q10 } | ForEach-Object { $_.q10 })) {
  $hit = '기타'; foreach ($t in $themes) { if ($a -match $t[1]) { $hit = $t[0]; break } }; $tc[$hit]++
}
$order = @($themes | ForEach-Object { $_[0] }) + '기타'
$q10 = $order | Where-Object { $tc[$_] -gt 0 } | ForEach-Object -Begin { $i = 0 } -Process { $i++; [pscustomobject]@{ name = $_; n = $tc[$_]; i = $i } } | Sort-Object @{ e = 'n'; Descending = $true }, i | ForEach-Object { , @($_.name, $_.n) }

# ---------- 3. XML 도우미 ----------
function X([string]$s) { [Security.SecurityElement]::Escape($s) }
function Cs([string]$ref, [string]$t, [int]$st = 0) { "<c r=`"$ref`" t=`"inlineStr`" s=`"$st`"><is><t xml:space=`"preserve`">$(X $t)</t></is></c>" }
function Cn([string]$ref, $v, [int]$st = 0) { "<c r=`"$ref`" s=`"$st`"><v>$v</v></c>" }
function Cf([string]$ref, [string]$f, $v, [int]$st = 0) { "<c r=`"$ref`" s=`"$st`"><f>$(X $f)</f><v>$v</v></c>" }
function Inv([double]$d) { $d.ToString([Globalization.CultureInfo]::InvariantCulture) }

# styles: 0 기본, 1 머리글, 2 제목, 3 비율(%), 4 굵게, 5 안내(회색), 6 입력 칸(노란 배경)
$styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="5"><font><sz val="11"/><name val="맑은 고딕"/></font><font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="맑은 고딕"/></font><font><b/><sz val="14"/><color rgb="FF0A3D4A"/><name val="맑은 고딕"/></font><font><b/><sz val="11"/><name val="맑은 고딕"/></font><font><i/><sz val="10"/><color rgb="FF5B6B70"/><name val="맑은 고딕"/></font></fonts><fills count="4"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FF0A5C6B"/><bgColor indexed="64"/></patternFill></fill><fill><patternFill patternType="solid"><fgColor rgb="FFFFF2CC"/><bgColor indexed="64"/></patternFill></fill></fills><borders count="2"><border><left/><right/><top/><bottom/><diagonal/></border><border><left style="thin"><color rgb="FFD5E6E9"/></left><right style="thin"><color rgb="FFD5E6E9"/></right><top style="thin"><color rgb="FFD5E6E9"/></top><bottom style="thin"><color rgb="FFD5E6E9"/></bottom><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="7"><xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1"/><xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/><xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/><xf numFmtId="9" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1"/><xf numFmtId="0" fontId="3" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1"/><xf numFmtId="0" fontId="4" fillId="0" borderId="0" xfId="0" applyFont="1"/><xf numFmtId="0" fontId="0" fillId="3" borderId="1" xfId="0" applyFill="1" applyBorder="1"/></cellXfs></styleSheet>'

# ---------- 4. 문항 시트 + 차트 ----------
$specs = @(
  @{ name = 'Q1 여행 방식'; title = 'Q1. 제주에는 어떤 방식으로 오셨나요?'; items = $q1; kind = 'pie'; total = 'sum'; first = '보기' },
  @{ name = 'Q2 체류 기간'; title = 'Q2. 제주에서 머무는 기간은 어느 정도인가요?'; items = $q2; kind = 'col'; total = 'sum'; first = '보기' },
  @{ name = 'Q4 불편 영역'; title = 'Q4. 여행 중 가장 불편했던 영역은 무엇인가요? (최대 2개 선택)'; items = $q4; kind = 'bar'; total = 'resp'; first = '보기' },
  @{ name = 'Q10 자유 의견'; title = 'Q10. 불편이나 앱에 바라는 점 (자유 의견, 주제별 묶음)'; items = $q10; kind = 'bar'; total = 'sum'; first = '주제' }
)
$palette = @('0A5C6B', 'F28C1B', '5BB6C4', 'E8B931')

function New-ChartXml($sp, [int]$n) {
  $q = "'" + $sp.name + "'"
  $last = 3 + $n
  $catRef = "$q!`$A`$4:`$A`$$last"; $valRef = "$q!`$B`$4:`$B`$$last"
  $catPts = ''; $valPts = ''
  for ($i = 0; $i -lt $n; $i++) {
    $catPts += "<c:pt idx=`"$i`"><c:v>$(X $sp.items[$i][0])</c:v></c:pt>"
    $valPts += "<c:pt idx=`"$i`"><c:v>$($sp.items[$i][1])</c:v></c:pt>"
  }
  $cat = "<c:cat><c:strRef><c:f>$(X $catRef)</c:f><c:strCache><c:ptCount val=`"$n`"/>$catPts</c:strCache></c:strRef></c:cat>"
  $val = "<c:val><c:numRef><c:f>$(X $valRef)</c:f><c:numCache><c:formatCode>General</c:formatCode><c:ptCount val=`"$n`"/>$valPts</c:numCache></c:numRef></c:val>"
  $tx = "<c:tx><c:strRef><c:f>$(X "$q!`$B`$3")</c:f><c:strCache><c:ptCount val=`"1`"/><c:pt idx=`"0`"><c:v>응답 수</c:v></c:pt></c:strCache></c:strRef></c:tx>"
  $txpr = '<c:txPr><a:bodyPr/><a:lstStyle/><a:p><a:pPr><a:defRPr sz="1000"><a:latin typeface="맑은 고딕"/><a:ea typeface="맑은 고딕"/></a:defRPr></a:pPr><a:endParaRPr lang="ko-KR"/></a:p></c:txPr>'
  $title = "<c:title><c:tx><c:rich><a:bodyPr/><a:lstStyle/><a:p><a:pPr><a:defRPr sz=`"1200`" b=`"1`"/></a:pPr><a:r><a:rPr lang=`"ko-KR`" sz=`"1200`" b=`"1`"><a:latin typeface=`"맑은 고딕`"/><a:ea typeface=`"맑은 고딕`"/></a:rPr><a:t>$(X $sp.title)</a:t></a:r></a:p></c:rich></c:tx><c:overlay val=`"0`"/></c:title>"
  if ($sp.kind -eq 'pie') {
    $dpts = ''
    for ($i = 0; $i -lt $n; $i++) { $dpts += "<c:dPt><c:idx val=`"$i`"/><c:bubble3D val=`"0`"/><c:spPr><a:solidFill><a:srgbClr val=`"$($palette[$i % 4])`"/></a:solidFill></c:spPr></c:dPt>" }
    $plot = "<c:pieChart><c:varyColors val=`"1`"/><c:ser><c:idx val=`"0`"/><c:order val=`"0`"/>$tx$dpts<c:dLbls><c:numFmt formatCode=`"0%`" sourceLinked=`"0`"/><c:spPr><a:noFill/></c:spPr>$txpr<c:dLblPos val=`"outEnd`"/><c:showLegendKey val=`"0`"/><c:showVal val=`"0`"/><c:showCatName val=`"0`"/><c:showSerName val=`"0`"/><c:showPercent val=`"1`"/><c:showBubbleSize val=`"0`"/><c:showLeaderLines val=`"1`"/></c:dLbls>$cat$val</c:ser><c:firstSliceAng val=`"0`"/></c:pieChart>"
    $legend = "<c:legend><c:legendPos val=`"r`"/><c:overlay val=`"0`"/>$txpr</c:legend>"
  } else {
    $horizontal = ($sp.kind -eq 'bar')
    $dir = if ($horizontal) { 'bar' } else { 'col' }
    $catPos = if ($horizontal) { 'l' } else { 'b' }; $valPos = if ($horizontal) { 'b' } else { 'l' }
    $catOrient = if ($horizontal) { 'maxMin' } else { 'minMax' }
    $valCross = if ($horizontal) { 'max' } else { 'autoZero' }
    $plot = "<c:barChart><c:barDir val=`"$dir`"/><c:grouping val=`"clustered`"/><c:varyColors val=`"0`"/><c:ser><c:idx val=`"0`"/><c:order val=`"0`"/>$tx<c:spPr><a:solidFill><a:srgbClr val=`"0E7C8F`"/></a:solidFill></c:spPr><c:invertIfNegative val=`"0`"/><c:dLbls><c:spPr><a:noFill/></c:spPr>$txpr<c:dLblPos val=`"outEnd`"/><c:showLegendKey val=`"0`"/><c:showVal val=`"1`"/><c:showCatName val=`"0`"/><c:showSerName val=`"0`"/><c:showPercent val=`"0`"/><c:showBubbleSize val=`"0`"/></c:dLbls>$cat$val</c:ser><c:gapWidth val=`"60`"/><c:axId val=`"50010`"/><c:axId val=`"50020`"/></c:barChart>" +
      "<c:catAx><c:axId val=`"50010`"/><c:scaling><c:orientation val=`"$catOrient`"/></c:scaling><c:delete val=`"0`"/><c:axPos val=`"$catPos`"/><c:numFmt formatCode=`"General`" sourceLinked=`"0`"/><c:majorTickMark val=`"none`"/><c:minorTickMark val=`"none`"/><c:tickLblPos val=`"nextTo`"/>$txpr<c:crossAx val=`"50020`"/><c:crosses val=`"autoZero`"/><c:auto val=`"1`"/><c:lblAlgn val=`"ctr`"/><c:lblOffset val=`"100`"/><c:noMultiLvlLbl val=`"0`"/></c:catAx>" +
      "<c:valAx><c:axId val=`"50020`"/><c:scaling><c:orientation val=`"minMax`"/><c:min val=`"0`"/></c:scaling><c:delete val=`"0`"/><c:axPos val=`"$valPos`"/><c:majorGridlines><c:spPr><a:ln w=`"6350`"><a:solidFill><a:srgbClr val=`"D5E6E9`"/></a:solidFill></a:ln></c:spPr></c:majorGridlines><c:numFmt formatCode=`"General`" sourceLinked=`"0`"/><c:majorTickMark val=`"none`"/><c:minorTickMark val=`"none`"/><c:tickLblPos val=`"nextTo`"/>$txpr<c:crossAx val=`"50010`"/><c:crosses val=`"$valCross`"/><c:crossBetween val=`"between`"/></c:valAx>"
    $legend = ''
  }
  return "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><c:chartSpace xmlns:c=`"http://schemas.openxmlformats.org/drawingml/2006/chart`" xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`" xmlns:r=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships`"><c:roundedCorners val=`"0`"/><c:chart>$title<c:autoTitleDeleted val=`"0`"/><c:plotArea><c:layout/>$plot</c:plotArea>$legend<c:plotVisOnly val=`"1`"/><c:dispBlanksAs val=`"gap`"/></c:chart></c:chartSpace>"
}

function New-SheetXml($sp, [int]$n) {
  $last = 3 + $n; $tot = $last + 1
  $b = ''
  $b += '<row r="1">' + (Cs 'A1' $sp.title 2) + '</row>'
  $b += '<row r="2">' + (Cs 'A2' '노란 칸(응답 수)을 고치면 비율과 오른쪽 차트가 함께 바뀌어요.' 5) + '</row>'
  $b += '<row r="3">' + (Cs 'A3' $sp.first 1) + (Cs 'B3' '응답 수' 1) + (Cs 'C3' '비율' 1) + '</row>'
  $sum = 0; foreach ($it in $sp.items) { $sum += $it[1] }
  $den = if ($sp.total -eq 'resp') { $RespCount } else { $sum }
  for ($i = 0; $i -lt $n; $i++) {
    $r = 4 + $i; $cnt = $sp.items[$i][1]
    $b += "<row r=`"$r`">" + (Cs "A$r" $sp.items[$i][0]) + (Cn "B$r" $cnt 6) + (Cf "C$r" "B$r/`$B`$$tot" (Inv ($cnt / $den)) 3) + '</row>'
  }
  if ($sp.total -eq 'sum') {
    $b += "<row r=`"$tot`">" + (Cs "A$tot" '합계' 4) + (Cf "B$tot" "SUM(B4:B$last)" $sum 4) + (Cf "C$tot" "SUM(C4:C$last)" 1 3) + '</row>'
  } else {
    $b += "<row r=`"$tot`">" + (Cs "A$tot" '응답자 수' 4) + (Cn "B$tot" $RespCount 6) + (Cs "C$tot" '' 0) + '</row>'
    $b += '<row r="' + ($tot + 2) + '">' + (Cs ('A' + ($tot + 2)) '복수 선택이라 비율의 합이 100%를 넘어요. (비율 = 응답 수 ÷ 응답자 수)' 5) + '</row>'
  }
  if ($sp.name -like 'Q10*') { $b += '<row r="' + ($tot + 2) + '">' + (Cs ('A' + ($tot + 2)) '자유 의견을 비슷한 내용끼리 묶은 건수예요. (비율 = 건수 ÷ 답변 수)' 5) + '</row>' }
  return "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><worksheet xmlns=`"http://schemas.openxmlformats.org/spreadsheetml/2006/main`" xmlns:r=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships`"><cols><col min=`"1`" max=`"1`" width=`"30`" customWidth=`"1`"/><col min=`"2`" max=`"3`" width=`"11`" customWidth=`"1`"/><col min=`"4`" max=`"4`" width=`"3`" customWidth=`"1`"/></cols><sheetData>$b</sheetData><drawing r:id=`"rId1`"/></worksheet>"
}

$drawing = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><xdr:wsDr xmlns:xdr="http://schemas.openxmlformats.org/drawingml/2006/spreadsheetDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><xdr:twoCellAnchor><xdr:from><xdr:col>4</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>2</xdr:row><xdr:rowOff>0</xdr:rowOff></xdr:from><xdr:to><xdr:col>14</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>22</xdr:row><xdr:rowOff>0</xdr:rowOff></xdr:to><xdr:graphicFrame macro=""><xdr:nvGraphicFramePr><xdr:cNvPr id="2" name="차트 1"/><xdr:cNvGraphicFramePr/></xdr:nvGraphicFramePr><xdr:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/></xdr:xfrm><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/chart"><c:chart xmlns:c="http://schemas.openxmlformats.org/drawingml/2006/chart" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" r:id="rId1"/></a:graphicData></a:graphic></xdr:graphicFrame><xdr:clientData/></xdr:twoCellAnchor></xdr:wsDr>'

# ---------- 5. 안내 시트 ----------
$guide = @(
  @('설문 리포트 집계', 2),
  @("docs/설문결과.xlsx의 응답 $RespCount개를 문항별로 집계했어요. 시트마다 표와 차트가 들어 있어요.", 0),
  @('이 응답은 Apps Script로 만든 시험용 가상 데이터라 실제 여행자의 의견이 아니에요.', 4),
  @('표의 노란 칸(응답 수)을 고치면 비율(수식)과 차트가 함께 바뀌어요. 차트는 표 칸을 직접 참조해요.', 0),
  @('Q1이 폼에 두 번 들어 있어 첫 번째 Q1 응답만 집계했어요.', 0),
  @('Q4는 최대 2개 선택이라 비율의 합이 100%를 넘고, Q10은 자유 의견을 주제별로 묶은 건수예요.', 0)
)
$gb = ''; for ($i = 0; $i -lt $guide.Count; $i++) { $r = $i + 1; $gb += "<row r=`"$r`">" + (Cs "A$r" $guide[$i][0] $guide[$i][1]) + '</row>' }
$guideSheet = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><worksheet xmlns=`"http://schemas.openxmlformats.org/spreadsheetml/2006/main`"><cols><col min=`"1`" max=`"1`" width=`"110`" customWidth=`"1`"/></cols><sheetData>$gb</sheetData></worksheet>"

# ---------- 6. 패키지 만들기 ----------
$files = [ordered]@{}
$ct = '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
$wbSheets = '<sheet name="안내" sheetId="1" r:id="rId1"/>'
$wbRels = '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
$files['xl/worksheets/sheet1.xml'] = $guideSheet
for ($k = 0; $k -lt $specs.Count; $k++) {
  $sp = $specs[$k]; $sn = $k + 2; $cn = $k + 1; $n = $sp.items.Count
  $files["xl/worksheets/sheet$sn.xml"] = New-SheetXml $sp $n
  $files["xl/worksheets/_rels/sheet$sn.xml.rels"] = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"><Relationship Id=`"rId1`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/drawing`" Target=`"../drawings/drawing$cn.xml`"/></Relationships>"
  $files["xl/drawings/drawing$cn.xml"] = $drawing
  $files["xl/drawings/_rels/drawing$cn.xml.rels"] = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"><Relationship Id=`"rId1`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart`" Target=`"../charts/chart$cn.xml`"/></Relationships>"
  $files["xl/charts/chart$cn.xml"] = New-ChartXml $sp $n
  $ct += "<Override PartName=`"/xl/worksheets/sheet$sn.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml`"/><Override PartName=`"/xl/drawings/drawing$cn.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.drawing+xml`"/><Override PartName=`"/xl/charts/chart$cn.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.drawingml.chart+xml`"/>"
  $wbSheets += "<sheet name=`"$(X $sp.name)`" sheetId=`"$sn`" r:id=`"rId$sn`"/>"
  $wbRels += "<Relationship Id=`"rId$sn`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet`" Target=`"worksheets/sheet$sn.xml`"/>"
}
$styleRid = $specs.Count + 2
$wbRels += "<Relationship Id=`"rId$styleRid`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles`" Target=`"styles.xml`"/>"
$files['[Content_Types].xml'] = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Types xmlns=`"http://schemas.openxmlformats.org/package/2006/content-types`">$ct</Types>"
$files['_rels/.rels'] = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
$files['xl/workbook.xml'] = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><workbook xmlns=`"http://schemas.openxmlformats.org/spreadsheetml/2006/main`" xmlns:r=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships`"><sheets>$wbSheets</sheets><calcPr calcId=`"191029`" fullCalcOnLoad=`"1`"/></workbook>"
$files['xl/_rels/workbook.xml.rels'] = "<?xml version=`"1.0`" encoding=`"UTF-8`" standalone=`"yes`"?><Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`">$wbRels</Relationships>"
$files['xl/styles.xml'] = $styles

if (Test-Path $Out) { Remove-Item $Out -Force }
$fs = [IO.File]::Open($Out, 'Create')
$zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
$utf8 = New-Object Text.UTF8Encoding($false)
# [Content_Types].xml 을 맨 앞에 쓴다.
$names = @('[Content_Types].xml') + @($files.Keys | Where-Object { $_ -ne '[Content_Types].xml' })
foreach ($name in $names) {
  $w = $zip.CreateEntry($name).Open(); $bytes = $utf8.GetBytes($files[$name]); $w.Write($bytes, 0, $bytes.Length); $w.Dispose()
}
$zip.Dispose(); $fs.Dispose()
Write-Host "만들었습니다: $Out (응답 $RespCount, 시트 $($specs.Count + 1)개)"
