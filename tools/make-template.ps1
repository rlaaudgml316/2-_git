# 엑셀 양식(설문지_양식.xlsx)을 만든다. 실행: powershell -File tools\make-template.ps1
# 외부 프로그램 없이 xlsx(zip + XML)를 직접 만든다.
# -FromMd docs\설문지.md 를 주면 그 마크다운 설문지를 채운 엑셀을 만든다. (테스트용)
param(
  [string]$Out = (Join-Path $PSScriptRoot '..\chrome-extension\survey-template.xlsx'),
  [string]$FromMd = ''
)

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Esc([string]$s) { [System.Security.SecurityElement]::Escape($s) }
function ColName([int]$i) { [string][char](65 + $i) }   # 0 -> A ... 12 -> M

function Cell([int]$col, [int]$row, [string]$text, [int]$style = 0) {
  if ($text -eq '') { return '' }
  $s = if ($style) { " s=`"$style`"" } else { '' }
  return "<c r=`"$(ColName $col)$row`" t=`"inlineStr`"$s><is><t xml:space=`"preserve`">$(Esc $text)</t></is></c>"
}
function Row([int]$row, [string[]]$vals, [int]$style = 0) {
  $cells = ''
  for ($i = 0; $i -lt $vals.Count; $i++) { $cells += Cell $i $row $vals[$i] $style }
  return "<row r=`"$row`">$cells</row>"
}

$formTitle = '제주 여행자 불편 사항 설문지'
$formDesc = '제주 여행 중 겪는 불편을 알아보는 설문입니다. 약 3분이 걸립니다.'
$samples = @(
  @('Q1. 제주에는 어떤 방식으로 오셨나요?', '객관식', 'O', '국내 거주 / 혼자 여행', '국내 거주 / 가족 또는 친구와 여행', '해외 거주 / 외국인 여행자'),
  @('Q2. 여행 중 불편했던 영역을 골라 주세요. (최대 2개 선택)', '체크박스', 'O', '교통', '숙소', '음식', '관광지', '날씨', '언어와 소통'),
  @('Q3. 앱에 바라는 점을 자유롭게 적어 주세요. (선택)', '주관식', 'X')
)

if ($FromMd) {
  $lines = [IO.File]::ReadAllLines((Resolve-Path $FromMd), [Text.Encoding]::UTF8)
  $formTitle = ''; $descParts = @(); $samples = @(); $cur = $null; $seenBreak = $false
  foreach ($raw in $lines) {
    $ln = $raw.Trim()
    if ($ln -match '^# (.+)$') { $formTitle = $Matches[1]; continue }
    if ($ln -match '^\*\*(Q\d+\..+?)\*\*$') {
      $t = $Matches[1]
      if ($t -match '\(주관식\)') { $type = '주관식'; $t = $t -replace '\(주관식\)', '(선택)'; $req = 'X' }
      elseif ($t -match '\((최대 \d+개 선택|모두 선택)\)') { $type = '체크박스'; $req = 'O' }
      else { $type = '객관식'; $t = ($t -replace '\s*\(하나 선택\)', ''); $req = 'O' }
      $cur = New-Object System.Collections.ArrayList
      [void]$cur.AddRange(@($t, $type, $req))
      $samples += , $cur
      continue
    }
    if ($cur -and $ln -match '^- (\[ \] )?(.+)$') { [void]$cur.Add($Matches[2]); continue }
    if ($ln -eq '---') { $seenBreak = $true; continue }
    if (-not $seenBreak -and -not $cur -and $ln -ne '' -and $ln -notmatch '^#') { $descParts += $ln }
  }
  $formDesc = $descParts -join ' '
}

# ---- 시트1: 설문지 ----
$rows = ''
$rows += "<row r=`"1`">" + (Cell 0 1 '폼 제목' 2) + (Cell 1 1 $formTitle) + '</row>'
$rows += "<row r=`"2`">" + (Cell 0 2 '폼 설명' 2) + (Cell 1 2 $formDesc) + '</row>'
$header = @('질문', '유형', '필수') + (1..10 | ForEach-Object { "선택지$_" })
$rows += Row 4 $header 1
$r = 5
foreach ($s in $samples) { $rows += Row $r $s; $r++ }

$sheet1 = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<cols><col min="1" max="1" width="52" customWidth="1"/><col min="2" max="3" width="10" customWidth="1"/><col min="4" max="13" width="24" customWidth="1"/></cols>
<sheetData>$rows</sheetData>
<dataValidations count="2">
<dataValidation type="list" allowBlank="1" showErrorMessage="1" sqref="B5:B204"><formula1>"객관식,체크박스,주관식"</formula1></dataValidation>
<dataValidation type="list" allowBlank="1" showErrorMessage="1" sqref="C5:C204"><formula1>"O,X"</formula1></dataValidation>
</dataValidations>
</worksheet>
"@

# ---- 시트2: 작성 안내 ----
$guide = @(
  '작성 안내',
  '1. "설문지" 시트의 샘플 줄을 지우고 내 질문으로 바꿔 쓰세요. (4행의 머리글은 지우지 마세요)',
  '2. 폼 제목 / 폼 설명은 B1, B2 칸에 쓰세요.',
  '3. 유형: 객관식(하나 선택) / 체크박스(여러 개 선택) / 주관식(긴 글) 중 하나. 칸을 누르면 목록이 나옵니다.',
  '4. 필수: O = 필수 응답, X = 선택 응답. 비워 두면 객관식·체크박스는 O, 주관식은 X로 처리됩니다.',
  '5. 선택지: 객관식과 체크박스만 선택지1~10 칸에 한 칸에 하나씩 쓰세요. 주관식은 비워 두세요.',
  '6. 질문은 한 줄에 하나씩, 위에서 아래 순서대로 입력됩니다. 빈 줄은 무시합니다.',
  '7. 체크박스의 "최대 N개 선택" 제한은 자동 설정되지 않습니다. 필요하면 질문 글에 적어 두고 폼에서 직접 설정하세요.'
)
$grows = ''
for ($i = 0; $i -lt $guide.Count; $i++) { $grows += Row ($i + 1) @($guide[$i]) ($(if ($i -eq 0) { 2 } else { 0 })) }
$sheet2 = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<cols><col min="1" max="1" width="120" customWidth="1"/></cols>
<sheetData>$grows</sheetData>
</worksheet>
"@

$files = [ordered]@{
  '[Content_Types].xml' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/></Types>'
  '_rels/.rels' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
  'xl/workbook.xml' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="설문지" sheetId="1" r:id="rId1"/><sheet name="작성 안내" sheetId="2" r:id="rId2"/></sheets></workbook>'
  'xl/_rels/workbook.xml.rels' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/><Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'
  'xl/styles.xml' = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="3"><font><sz val="11"/><name val="맑은 고딕"/></font><font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="맑은 고딕"/></font><font><b/><sz val="11"/><name val="맑은 고딕"/></font></fonts><fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FF0A5C6B"/><bgColor indexed="64"/></patternFill></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="3"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/><xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs></styleSheet>'
  'xl/worksheets/sheet1.xml' = $sheet1
  'xl/worksheets/sheet2.xml' = $sheet2
}

if (Test-Path $Out) { Remove-Item $Out -Force }
$fs = [System.IO.File]::Open($Out, 'Create')
$zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
$utf8 = New-Object System.Text.UTF8Encoding($false)
foreach ($name in $files.Keys) {
  $entry = $zip.CreateEntry($name)
  $w = $entry.Open()
  $bytes = $utf8.GetBytes($files[$name])
  $w.Write($bytes, 0, $bytes.Length)
  $w.Dispose()
}
$zip.Dispose(); $fs.Dispose()
Write-Host "만들었습니다: $Out"
