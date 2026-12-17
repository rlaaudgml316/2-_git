# 내 컴퓨터에서 AI 테스트하기

> 실제 AI 서버 없이, **Claude Code의 하위 에이전트가 AI 역할**을 맡아 앱의 AI 자리(응원 문구, 기록 회고)를 시험하는 방법입니다.
> 테스트 주소: **http://localhost:8765/app/index.html** (이 컴퓨터에서만 열림)

## 그림

```
 브라우저 (localhost:8765/app/index.html)
   │  config.js: 주소가 localhost:8765 이면 자동으로 mode 'server', endpoint '/api/ai'
   │
   │ ① POST /api/ai  (요청 JSON: feature + input + materials)
   ▼
 test-server/server.ps1  ── 요청을 파일로 저장 ──▶ test-server/queue/req-<id>.json
   │  ② 바로 {"type":"pending","poll":"/api/ai/result?id=<id>"} 돌려줌         │
   │                                                                          ▼
   │                                       하위 에이전트 (Claude Code 안, 조랑이 AI 역할)
   │                                         · prompts/system-prompt.md 를 지시로 읽음
   │                                         · req 파일을 가져가(.taken) 재료 안에서만 답을 씀
   │                                         · test-server/queue/res-<id>.json 저장
   │  ③ 앱이 1.5초마다 GET /api/ai/result?id=<id>                              │
   │     답 파일이 생기면 그 JSON을 돌려줌 ◀──────────────────────────────────┘
   ▼
 app/ai.js: 답 검사 (형식·글자 수·금지어) → 화면에 "조랑이 AI가 만든 문구"
   답을 기다리는 동안: "조랑이가 응원을 쓰는 중이에요…" 로딩 표시 + 기본 문구 유지
   2분 안에 답이 없거나 검사에서 걸리면: 기본 문구
```

## 파일

| 파일 | 역할 |
|---|---|
| `test-server/server.ps1` | 테스트 서버. 앱 파일을 보여 주고, AI 요청을 `queue` 폴더에 넣고, 답 파일이 생기면 돌려줌. `localhost`에서만 열림 |
| `test-server/queue/` | 요청(`req-…json`)과 답(`res-…json`) 파일. 처리된 것은 `done/`으로 옮김. **GitHub에 올라가지 않음** (`.gitignore`) |
| `app/config.js` | 주소가 `localhost:8765`일 때만 테스트 연결을 켬. 기다리는 시간 2분 |
| `app/ai.js` | `pending` 답을 받으면 답이 나올 때까지 다시 물어봄 |
| `app/index.html` | 로딩 표시("…쓰는 중이에요", 메모 초안 자리) |
| `prompts/system-prompt.md` | 하위 에이전트가 따르는 지시 |

`GET /api/ai/status`를 열면 하위 에이전트가 기다리는 중인지(`agent_alive`), 쌓인 요청 수를 볼 수 있습니다.

## 켜고 끄기

1. **서버 켜기** (PowerShell, 프로젝트 폴더에서):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File test-server\server.ps1
   ```
2. **하위 에이전트 켜기:** Claude Code에 "AI 테스트 에이전트 다시 띄워 줘"라고 요청합니다. 에이전트는 요청이 약 54분 동안 없으면 스스로 끝납니다.
3. **끄기:** `test-server/queue/STOP` 파일을 만들면 에이전트가 끝나고, 서버는 그 PowerShell 창을 닫거나 Claude Code에 멈춰 달라고 하면 됩니다.

## 알아 둘 점

- **진짜 AI 서비스 연결이 아닙니다.** Claude Code 세션 안의 하위 에이전트가 답을 쓰는 시험용입니다. 세션이 끝나면 답할 쪽이 없어서 앱은 2분 뒤 기본 문구로 돌아갑니다.
- 답 시간은 요청마다 몇 초에서 수십 초입니다. 실제 서비스에서는 훨씬 빨라야 합니다.
- 다른 휴대폰에서는 열리지 않습니다 (`localhost` 전용).
- 사용자가 쓴 메모가 요청 파일에 남습니다. `queue` 폴더는 GitHub에 올라가지 않지만, 테스트가 끝나면 지워도 됩니다.
