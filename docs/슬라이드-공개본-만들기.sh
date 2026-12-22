#!/bin/sh
# docs/run-jeju-slides.html 을 고친 뒤 실행하면 공개본(app/slides/)을 다시 만듭니다. 프로젝트 폴더에서: sh docs/슬라이드-공개본-만들기.sh
mkdir -p app/slides; n=1
for f in docs/시연캡처/0*.jpg; do cp "$f" "app/slides/demo-$n.jpg"; n=$((n+1)); done
cp docs/시연캡처/시연영상.mp4 app/slides/demo.mp4
cp docs/시연캡처/배경음악.mp3 app/slides/bgm.mp3
# 사진 경로를 바꾸고, 휴대폰에서도 넘길 수 있게 화면 누르기(오른쪽=다음, 왼쪽 1/3=이전)를 더함
perl -CSD -Mutf8 -0777 -pe '
s{시연캡처/시연영상\.mp4}{demo.mp4}g; s{시연캡처/배경음악\.mp3}{bgm.mp3}g; s{시연캡처/0(\d)-[^"<>\s]*?\.jpg}{demo-$1.jpg}g; s{\.\./app/images/}{../images/}g;
s{(<meta name="viewport"[^>]*>)}{$1\n<meta name="robots" content="noindex">\n<base href="/slides/">};
s{(<div id="hint">)[^<]*}{$1화면을 누르면 다음 · 왼쪽을 누르면 이전 · 키보드 ← →};
s{(addEventListener\(.resize.,fit\))}{addEventListener("click",e=>{if(e.clientX<innerWidth/3)prev();else next()});\n$1};
' docs/run-jeju-slides.html > app/slides/index.html
