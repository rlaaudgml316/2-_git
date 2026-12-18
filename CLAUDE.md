# RUN JEJU 프로젝트 안내 (Claude용)

먼저 `docs/개발기록.md`를 읽고 이어서 작업하세요. 앱은 `app/index.html` 한 파일이고, 작업 브랜치는 `run-jeju-survey`입니다.

- 코스·장소·쿠폰은 가상 시제품 데이터입니다. 실제인 것처럼 보이게 하지 마세요.
- 키·비밀번호를 코드나 문서에 넣지 마세요. Supabase는 공개 키(`app/supabase-config.js`)만 씁니다.
- 푸시·배포는 사용자가 요청할 때만, 강제 푸시 금지.
- 루트 `index.html`과 사용자가 직접 고친 문서(`docs/직접 수정.md` 등)는 건드리지 마세요.
