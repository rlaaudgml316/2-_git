// 빈 양식입니다. 이 파일을 config.js 로 복사해서 쓰세요. (config.js 는 .gitignore 때문에 GitHub 에 올라가지 않습니다.)
// 어떤 경우에도 API 키를 이 파일이나 config.js 에 적지 마세요. 키는 중계 서버에만 둡니다.
// 제주길잡이 설정 파일 — AI 연결 설정은 이 파일 한 곳에만 모아 둡니다.
// index.html 이 이 파일을 먼저 읽습니다. 이 파일이 없거나 enabled 가 false 이면 AI 없이 규칙 추천만 보여 줍니다.
window.JEJU_CONFIG = {
  ai: {
    // 지금은 '연결 안 함'입니다. true 로 바꾸고 아래 endpoint 를 채우면 결과 화면의 'AI 추천 받기' 버튼이 켜집니다.
    enabled: false,

    // AI 요청을 받아 줄 서버 주소 (예: 'https://내-서버.example.com/api/recommend').
    // 앱은 API 키를 갖지 않습니다. 키는 이 서버에만 두세요. 브라우저에 키를 넣으면 누구나 볼 수 있습니다.
    endpoint: '',

    // 이 시간(밀리초) 안에 답이 없으면 포기하고 규칙 추천을 보여 줍니다.
    timeoutMs: 15000,

    // 매번 똑같이 보낼 고정 지시(시스템 프롬프트) 파일. 요청의 system 항목으로 함께 보냅니다.
    systemPromptPath: 'prompts/system-prompt.md',

    // '오름 도우미' 대화창이 질문을 보낼 주소. 비워 두면 endpoint 끝의 recommend 를 chat 으로 바꾼 주소를 씁니다.
    // chatEndpoint: '',
    // 대화창에 매번 똑같이 보낼 고정 지시 파일.
    chatPromptPath: 'prompts/chat-prompt.md',

    // 서버가 요구하는 추가 머리글이 있으면 여기에 적습니다. 비밀 값은 넣지 마세요.
    headers: {}
  }
};
