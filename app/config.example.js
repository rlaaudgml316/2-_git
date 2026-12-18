// RUN JEJU AI 연결 설정 견본 — 이 파일을 app/config.js 로 복사해서 씁니다. (config.js 는 .gitignore 로 GitHub에 올라가지 않음)
// 자세한 구조는 docs/AI구조.md 를 보세요.
//
// ⚠ AI 회사의 API 키를 이 파일에 넣지 마세요.
//    이 파일은 앱과 함께 공개되어 누구나 열어 볼 수 있습니다.
//    키는 앱과 AI 사이의 "중간 서버"에만 둡니다.

window.RUNJEJU_AI = {
  // 연결 상태
  //  'off'    : 연결 안 함 (지금 상태). 항상 기본 문구를 보여 줍니다.
  //  'mock'   : 화면 확인용 가짜 답. AI 없이 자리가 어떻게 보이는지만 확인합니다.
  //  'server' : 아래 endpoint 의 중간 서버로 실제 요청을 보냅니다.
  mode: 'off',

  // mode 가 'server' 일 때 요청을 보낼 우리 중간 서버 주소 (아직 없음)
  // 예: 'https://example.com/api/runjeju-ai'
  endpoint: '',

  // 중간 서버가 읽어서 매번 AI에게 함께 보낼 고정 지시 파일 (앱이 직접 보내지는 않음)
  systemPromptFile: 'prompts/system-prompt.md',

  // 답을 기다리는 최대 시간(밀리초). 넘기면 기본 문구를 보여 줍니다.
  timeoutMs: 4000,

  // ① 달리는 중 응원: 출발할 때 한 번에 받을 문구 수, 문구를 바꾸는 간격(초)
  //    간격 15초는 시제품 시연용입니다. 실제 서비스 제안값은 180초(3분)입니다.
  cheerBatch: 8,
  cheerIntervalSec: 15,

  // 답 검사 기준 (넘으면 그 문장은 버리고 기본 문구를 씁니다)
  maxChars: { cheer: 30, summary: 60, memo: 60 },

  // 화면에 "기본 문구 / 조랑이 AI" 출처 표시를 보여 줄지
  showSourceLabel: true
};

// 내 컴퓨터의 AI 테스트 서버(test-server/server.ps1, 포트 8770)로 열었을 때만 자동으로 테스트 연결합니다.
// 다른 주소(파일로 열기, GitHub 링크)에서는 위의 mode 값이 그대로 쓰입니다. → docs/AI테스트서버.md
if (location.hostname === 'localhost' && location.port === '8770') {
  Object.assign(window.RUNJEJU_AI, {
    mode: 'server',
    endpoint: '/api/ai',
    timeoutMs: 120000,   // 하위 에이전트가 답을 쓰는 데 수십 초 걸릴 수 있어 넉넉히 기다림
    pollMs: 1500
  });
}