// RUN JEJU AI 자리 — 요청을 만들고, 보내고, 답을 검사합니다.
// 설정: app/config.js  ·  고정 지시: prompts/system-prompt.md (중간 서버가 붙임)  ·  구조: docs/AI구조.md
// 어떤 경우든 실패하면 null 을 돌려주고, 화면(index.html)은 지금 쓰던 기본 문구를 그대로 보여 줍니다.
(function () {
  const cfg = () => window.RUNJEJU_AI || { mode: 'off' };

  // 답에 들어 있으면 그 문장을 버리는 말 (system-prompt.md 의 "쓰지 않는 말"과 같게 유지)
  const BANNED = ['실패', '미완주', '포기', '겨우', '아직도', '못 달렸', '느려요', '뒤처', '더 빨리', '페이스', '칼로리', '몸무게'];

  function clean(s, max) {
    if (typeof s !== 'string') return null;
    s = s.replace(/\s+/g, ' ').trim();
    if (!s || s.length > max) return null;
    if (BANNED.some(w => s.includes(w))) return null;
    return s;
  }

  function courseFacts(c) {
    return { id: c.id, name: c.name, area: c.area, scenery: c.sc, distance_km: c.km, level: c.lvn,
             expected_min: c.min, surface: c.surface, uphill: c.up, description: c.desc };
  }

  // ---------- 요청 만들기 ----------
  // ① 달리는 중 응원
  function buildCheerRequest(ctx) {
    return {
      feature: 'cheer', version: 1,
      input: {                                    // 사용자가 고르거나 누른 것
        course_id: ctx.course.id,
        weather_choice: ctx.weather,
        pressed_rest_or_change: !!ctx.pressedRestOrChange
      },
      materials: {                                // 앱이 모은 재료 (docs/AI참고자료.md 4·5번)
        course: courseFacts(ctx.course),
        elapsed_min: ctx.elapsedMin,
        weather: ctx.weather,                     // 시제품에서는 홈 배너로 고른 가상 값
        recent_lines: ctx.recent || [],
        fallback_examples: ctx.examples || []     // 지금 쓰는 기본 문구 (말투 참고용)
      },
      want: { count: cfg().cheerBatch || 8, max_chars: 25 }
    };
  }

  // ② 오늘의 기록 회고
  function buildRecapRequest(ctx) {
    const r = ctx.record;
    return {
      feature: 'recap', version: 1,
      input: {
        finished: !!r.full,                       // 그만하기 시트에서 고른 값
        memo: ctx.memo || ''                      // 사용자가 이미 쓴 메모
      },
      materials: {
        course: courseFacts(ctx.course),
        ran_sec: r.sec,
        ran_text: (r.sec >= 60 ? Math.floor(r.sec / 60) + '분 ' : '') + (r.sec % 60) + '초',
        weather: ctx.weather,
        first_stamp_in_area: !!ctx.firstStampInArea,
        stamps_total: ctx.stampsTotal,
        longer_than_before_sec: ctx.longerThanBeforeSec || null,   // 같은 코스에서 더 길게 달렸을 때만 값이 있음
        fallback_examples: ctx.examples || []
      },
      want: { summary_max_chars: 40, memo_max_chars: 40, memo_count: ctx.memo ? 0 : 2 }
    };
  }

  // ③ 러닝 도우미(챗봇): 질문과 지난 대화만 보냄. 답에 쓸 정보(코스)는 앱이 아니라 서버에 저장된 것을 서버가 붙임
  function buildChatRequest(ctx) {
    return {
      feature: 'chat', version: 1,
      input: { question: String(ctx.question || '').slice(0, 200) },
      history: (ctx.history || []).slice(-6).map(m => ({ role: m.role, text: String(m.text).slice(0, 200) })),
      want: { max_chars: 200 }
    };
  }

  // ---------- 보내기 ----------
  async function send(req) {
    const c = cfg();
    try {
      if (c.mode === 'mock') return mock(req);
      if (c.mode !== 'server' || !c.endpoint) return null;        // 'off' 또는 주소 없음 → 연결 안 함
      const ac = new AbortController();
      const t = setTimeout(() => ac.abort(), c.timeoutMs || 4000);
      const base = new URL(c.endpoint, location.href);
      const wait = ms => new Promise((ok, no) => {
        const w = setTimeout(ok, ms);
        ac.signal.addEventListener('abort', () => { clearTimeout(w); no(new Error('timeout')); }, { once: true });
      });
      try {
        const res = await fetch(base.href, { method: 'POST', headers: { 'Content-Type': 'application/json' },
                                             body: JSON.stringify(req), signal: ac.signal });
        if (!res.ok) return null;
        let data = await res.json();
        // 답을 쓰는 데 시간이 걸리는 서버(테스트 서버)는 {"type":"pending","poll":주소}를 먼저 돌려줌
        // → 답이 나오거나 timeoutMs 가 지날 때까지 poll 주소를 다시 물어봄
        const poll = data && data.type === 'pending' && data.poll ? new URL(data.poll, base).href : null;
        while (poll && data && data.type === 'pending') {
          await wait(c.pollMs || 1500);
          const pr = await fetch(poll, { signal: ac.signal, cache: 'no-store' });
          if (!pr.ok) return null;
          data = await pr.json();
        }
        return data;
      } finally { clearTimeout(t); }
    } catch (e) { return null; }                                   // 네트워크 오류, 시간 초과, JSON 아님
  }

  // ---------- 답 검사 ----------
  function checkCheer(res) {
    const max = (cfg().maxChars || {}).cheer || 30;
    if (!res || res.type !== 'cheer' || !Array.isArray(res.lines)) return null;
    const lines = [...new Set(res.lines.map(l => clean(l, max)).filter(Boolean))];
    return lines.length ? { lines } : null;
  }
  function checkRecap(res) {
    const m = cfg().maxChars || {};
    if (!res || res.type !== 'recap') return null;
    const summary = clean(res.summary, m.summary || 60);
    if (!summary) return null;
    const memo_drafts = (Array.isArray(res.memo_drafts) ? res.memo_drafts : [])
      .map(x => clean(x, m.memo || 60)).filter(Boolean).slice(0, 2);
    return { summary, memo_drafts };
  }

  function checkChat(res) {
    if (!res || res.type !== 'chat' || typeof res.answer !== 'string') return null;
    const a = res.answer.replace(/\s+/g, ' ').trim();
    return a && a.length <= 300 ? { answer: a } : null;
  }

  // ---------- 화면 확인용 가짜 답 (mode: 'mock') ----------
  // 실제 AI가 아니라 재료를 끼워 넣은 틀 문장입니다. 자리와 흐름을 확인하는 용도로만 씁니다.
  function mock(req) {
    const m = req.materials;
    if (req.feature === 'cheer') {
      const w = m.course.scenery, sc = w + ((w.charCodeAt(w.length - 1) - 0xAC00) % 28 ? '을' : '를'), wet = m.weather === '비' || req.input.pressed_rest_or_change;
      return { type: 'cheer', lines: [
        sc + ' 천천히 즐겨요.', '숨을 길게 내쉬어 봐요.', '어깨 힘을 툭 빼요.',
        wet ? '발밑만 조심해서 가요.' : '바람이 기분 좋을 거예요.', '물 한 모금도 좋아요.',
        '쉬어 가도 괜찮아요.', '저도 옆에서 달리고 있어요.', '지금 이 속도 그대로요.'] };
    }
    if (req.feature === 'recap') {
      const sum = m.course.area + '에서 ' + m.ran_text + (req.input.finished ? ' 달렸어요!' : ', 오늘의 기록이에요.');
      return { type: 'recap', summary: sum,
               memo_drafts: req.input.memo ? [] : [m.course.area + ' 길을 ' + m.ran_text + ' 달렸다.', '다음엔 다른 코스도 달려 보고 싶다.'] };
    }
    if (req.feature === 'chat') return { type: 'chat', answer: '화면 확인용 답이에요. 실제 답은 테스트 서버에 연결했을 때 나와요.' };
    return { type: 'none' };
  }

  window.AI = {
    enabled: () => ['mock', 'server'].includes(cfg().mode),
    isMock: () => cfg().mode === 'mock',
    cheer: async ctx => checkCheer(await send(buildCheerRequest(ctx))),
    recap: async ctx => checkRecap(await send(buildRecapRequest(ctx))),
    chat: async ctx => checkChat(await send(buildChatRequest(ctx))),
    buildCheerRequest, buildRecapRequest, buildChatRequest   // 요청 모양을 확인할 때 씀
  };
})();
