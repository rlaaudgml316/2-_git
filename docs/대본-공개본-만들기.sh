#!/bin/sh
# docs/RUN-JEJU_발표대본.md 를 고친 뒤 실행하면 공개 대본(app/script/)을 다시 만듭니다. 프로젝트 폴더에서: sh docs/대본-공개본-만들기.sh
# 말할 내용(번호가 붙은 1~5장)만 담고, 안내 글(>)·예상 질문·발표 전 점검은 넣지 않음
mkdir -p app/script
perl -CSD -Mutf8 -e '
open F,"<:utf8",$ARGV[0] or die;my($b,$on)=("",0);
while(<F>){s/\r?\n//;if(/^#/){$on=/^## \d+\. /}next if !$on||/^>/||!/\S/||/^-+$/;
s/&/&amp;/g;s/</&lt;/g;s/\*\*(.+?)\*\*/<b>$1<\/b>/g;s/`(.+?)`/$1/g;s/▶/<i>▶<\/i>/g;
if(/^## (.*)/){$b.="<h2>$1</h2>\n"}else{$b.="<p>$_</p>\n"}}
print qq(<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex"><title>도르멍놀멍 발표 대본</title>
<style>body{margin:0 auto;max-width:760px;padding:24px 22px 80px;background:#f9f6ef;color:#22332f;font:500 21px/1.8 "Noto Sans KR","Malgun Gothic","Apple SD Gothic Neo",sans-serif;word-break:keep-all;overflow-wrap:anywhere}h1{font-size:28px;line-height:1.35;margin:0 0 10px}h2{font-size:24px;color:#1f5f57;border-top:2px solid #dbe7e1;padding-top:24px;margin:34px 0 0}p{margin:14px 0}.n{font-size:16px;line-height:1.6;color:#5b6a65}i{font-style:normal;color:#c4623a}b{color:#1f5f57}</style></head><body>
<h1>도르멍놀멍 발표 대본</h1>
<p class="n">약 2분 22초 · <i>▶</i>에서 오른쪽 화살표를 한 번 눌러요</p>
$b</body></html>
)' docs/RUN-JEJU_발표대본.md > app/script/index.html
