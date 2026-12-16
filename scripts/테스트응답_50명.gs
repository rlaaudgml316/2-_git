/**
 * RUN JEJU 달리는 여행자 설문 - 테스트 응답 50개 생성 (테스트 전용)
 * - 모든 응답의 Q13 앞에 "[TEST]"가 붙습니다. 테스트 후 deleteTestResponses()로 한 번에 지울 수 있습니다.
 * - 선택지는 폼에서 실제로 읽어 오므로 문항 순서(Q1~Q13)만 같으면 됩니다.
 * - 실행: submitTestResponses  /  삭제: deleteTestResponses
 */

// 선택지 가중치: 각 배열은 해당 문항 선택지 순서대로의 "선택 확률 비중"입니다.
const PROFILES = [
  { name: '20대 커플', n: 8,
    q12: [1,0,0,0], q1: [2,4,3,1], q2: [3,4,2,0], q3: [2,2,4,1],
    q4: [3,3,2,1,2,3,2,3,0], q5: [5,1,3,2,1,1], q6: [4,3,1,2], q7: [3,3,2,3,1,0],
    q8: [2,3,5,0,3,1], q9: [4,3,3,1], q10: [4,2,2,4,0], q11: [4,4,1,0],
    comments: ['커플 여행이라 같이 달릴 수 있는 쉬운 코스가 있으면 좋겠어요.', '달리고 나서 사진 찍기 좋은 포인트도 알려 주면 좋겠어요.', '', '숙소 근처 코스를 바로 알려 주면 좋겠어요.', '렌터카 없이도 갈 수 있는 코스인지 알고 싶어요.'] },
  { name: '가족 여행', n: 7,
    q12: [0,4,4,1], q1: [4,3,2,0], q2: [3,3,1,0], q3: [1,1,3,3],
    q4: [1,2,0,4,3,3,3,4,1], q5: [3,3,0,2,3,2], q6: [6,1,0,1], q7: [1,1,4,3,1,2],
    q8: [0,0,3,0,3,3], q9: [3,3,2,3], q10: [4,4,1,1,1], q11: [2,4,2,1],
    comments: ['아이와 함께라 차가 없는 안전한 길이 중요해요.', '', '유모차를 끌고 갈 수 있는 평지 코스가 있으면 좋겠어요.', '달리는 동안 짐을 맡길 곳이 있으면 좋겠어요.', ''] },
  { name: '혼자 여행', n: 9,
    q12: [3,4,3,1], q1: [0,2,4,3], q2: [1,3,4,2], q3: [3,3,2,0],
    q4: [4,3,2,1,2,1,1,2,1], q5: [4,2,3,1,0,1], q6: [1,3,2,3], q7: [1,1,3,3,1,2],
    q8: [2,5,4,1,2,1], q9: [4,3,2,1], q10: [1,2,1,4,1], q11: [5,3,1,0],
    comments: ['혼자 달릴 때 길이 어두운지, 사람이 있는지 미리 알고 싶어요.', '코스의 난이도와 오르막 정보가 꼭 있었으면 좋겠어요.', '', '달린 뒤 샤워할 수 있는 곳 정보가 필요해요.', '코스 끝에서 대중교통으로 돌아오는 방법도 알려 주면 좋겠어요.'] },
  { name: '외국인', n: 7,
    q12: [3,4,1,0], q1: [1,3,4,3], q2: [1,4,3,1], q3: [1,4,3,0],
    q4: [5,3,2,1,3,3,2,1,0], q5: [4,2,3,2,1,1], q6: [2,3,2,3], q7: [2,3,2,3,1,0],
    q8: [2,3,5,2,0,1], q9: [4,4,2,0], q10: [2,1,1,4,0], q11: [5,3,1,0],
    comments: ['영어로 된 코스 안내가 있으면 좋겠어요.', 'English signs and route info would help a lot.', '', '한국어 지도 앱은 어려워서 간단한 지도가 필요해요.', 'I would like to know where to get water on the route.'] },
  { name: '친구 여행(20대)', n: 5,
    q12: [1,0,0,0], q1: [2,3,3,1], q2: [3,3,2,0], q3: [3,2,3,1],
    q4: [3,3,3,3,2,3,1,3,0], q5: [4,1,2,2,0,2], q6: [3,2,1,2], q7: [3,3,2,3,1,0],
    q8: [2,3,3,0,3,1], q9: [3,3,3,1], q10: [4,4,1,2,0], q11: [4,3,2,0],
    comments: ['친구들이랑 같이 완주 인증하면 재밌을 것 같아요.', '', '달리고 나서 갈 만한 카페나 식당도 같이 추천해 주세요.', '러닝화를 안 가져와도 빌릴 수 있으면 좋겠어요.'] },
  { name: '50대 이상 부부', n: 5,
    q12: [0,0,2,5], q1: [2,3,3,1], q2: [2,3,2,0], q3: [3,2,2,2],
    q4: [2,3,3,2,3,1,1,1,3], q5: [5,3,1,2,2,2], q6: [5,2,0,2], q7: [1,0,3,3,2,2],
    q8: [0,0,4,1,4,3], q9: [2,3,2,4], q10: [3,3,1,2,2], q11: [2,4,3,2],
    comments: ['무리하지 않는 완만한 코스를 알려 주면 좋겠어요.', '', '글씨가 크고 사용법이 쉬운 사이트였으면 좋겠어요.', '쉬어 갈 벤치와 화장실 위치를 알고 싶어요.'] },
  { name: '워케이션·출장(30대)', n: 5,
    q12: [0,5,3,0], q1: [1,3,4,2], q2: [1,4,3,1], q3: [1,3,3,0],
    q4: [3,3,2,2,2,2,2,4,0], q5: [3,2,1,2,3,1], q6: [3,3,2,3],  q7: [2,2,2,4,2,0],
    q8: [3,3,4,1,2,0], q9: [3,3,3,1], q10: [2,3,2,3,1], q11: [4,4,2,0],
    comments: ['업무 시간 전후 30분~1시간 안에 끝나는 코스가 필요해요.', '', '숙소 위치만 넣으면 가까운 코스가 나오면 좋겠어요.', '아침 일찍 달릴 수 있는 안전한 길이면 좋겠어요.'] },
  { name: '러닝 크루', n: 4,
    q12: [1,3,3,1], q1: [0,0,2,6], q2: [0,1,3,5], q3: [5,1,1,0],
    q4: [2,1,5,3,3,1,1,1,1], q5: [4,2,5,1,0,1], q6: [0,2,6,2], q7: [1,1,2,3,5,0],
    q8: [3,6,2,5,1,0], q9: [5,3,2,0], q10: [1,1,3,5,0], q11: [4,4,1,0],
    comments: ['오름 능선이나 트레일 코스의 고도 정보가 자세했으면 좋겠어요.', '크루 단위로 인증하고 기록을 모을 수 있으면 좋겠어요.', '', '코스별 거리, 누적 고도, 노면 정보를 보고 싶어요.'] }
];

// 단독으로만 선택되어야 하는 선택지(위치는 0부터): Q4 "어려운 점이 없다", Q5 "상관없다", Q7 "필요한 것이 없다", Q8 "쓰는 앱이 없다"
const EXCLUSIVE = { q4: 8, q5: 5, q7: 5, q8: 5 };

function mulberry32(a) {
  return function () {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function pickIndex(weights, rnd) {
  const w = weights.map(x => Math.max(x, 0) + 0.25); // 어떤 선택지도 0%가 되지 않게
  const total = w.reduce((s, x) => s + x, 0);
  let r = rnd() * total;
  for (let i = 0; i < w.length; i++) { r -= w[i]; if (r <= 0) return i; }
  return w.length - 1;
}

function pickMany(weights, count, exclusiveIdx, rnd) {
  const first = pickIndex(weights, rnd);
  if (first === exclusiveIdx) return [first];
  const chosen = [first];
  const w = weights.slice();
  while (chosen.length < count) {
    const cand = w.map((x, i) => i).filter(i => chosen.indexOf(i) === -1 && i !== exclusiveIdx); // 단독 선택지는 섞지 않음
    if (!cand.length) break;
    chosen.push(cand[pickIndex(cand.map(i => w[i]), rnd)]);
  }
  return chosen;
}

function findItem(form, prefix) {
  const item = form.getItems().filter(i => i.getTitle().indexOf(prefix + '.') === 0)[0];
  if (!item) throw new Error(prefix + ' 문항을 찾지 못했습니다.');
  return item;
}

function submitTestResponses() {
  const form = FormApp.getActiveForm();
  if (!form.isAcceptingResponses()) {
    throw new Error('폼이 응답을 받지 않는 상태입니다. 폼의 [응답] 탭에서 "응답 수락"을 켜 주세요.');
  }
  const rnd = mulberry32(20261216);
  const items = {};
  for (let q = 1; q <= 13; q++) items['q' + q] = findItem(form, 'Q' + q);

  const people = [];
  PROFILES.forEach(p => { for (let i = 0; i < p.n; i++) people.push(p); });
  // 유형이 섞여 들어가도록 순서를 섞음
  for (let i = people.length - 1; i > 0; i--) {
    const j = Math.floor(rnd() * (i + 1));
    const t = people[i]; people[i] = people[j]; people[j] = t;
  }

  let ok = 0;
  people.forEach((p, k) => {
    const resp = form.createResponse();
    const single = function (key) {
      const item = items[key].asMultipleChoiceItem();
      const choices = item.getChoices();
      const idx = pickIndex(p[key], rnd);
      resp.withItemResponse(item.createResponse(choices[idx].getValue()));
    };
    const multi = function (key, count) {
      const item = items[key].asCheckboxItem();
      const choices = item.getChoices();
      const idxs = pickMany(p[key], count, EXCLUSIVE[key], rnd);
      resp.withItemResponse(item.createResponse(idxs.map(i => choices[i].getValue())));
    };

    single('q1'); single('q2'); single('q3');
    multi('q4', rnd() < 0.55 ? 2 : 1);
    multi('q5', rnd() < 0.5 ? 2 : 1);
    single('q6');
    multi('q7', rnd() < 0.5 ? 2 : 1);
    multi('q8', rnd() < 0.5 ? 2 : (rnd() < 0.5 ? 1 : 3));
    single('q9'); single('q10'); single('q11');

    // Q12 연령대 (유형별 가중치)
    const ageItem = items.q12.asMultipleChoiceItem();
    resp.withItemResponse(ageItem.createResponse(ageItem.getChoices()[pickIndex(p.q12, rnd)].getValue()));

    // Q13 자유 의견: 테스트 응답 표시를 항상 붙임
    const c = p.comments[Math.floor(rnd() * p.comments.length)];
    resp.withItemResponse(items.q13.asParagraphTextItem().createResponse('[TEST] ' + c));

    resp.submit();
    ok++;
    Utilities.sleep(300);
  });
  Logger.log('제출 완료: ' + ok + '개 (Q13이 [TEST]로 시작하는 응답)');
}

// 테스트 응답만 삭제 (Q13이 "[TEST]"로 시작하는 응답)
function deleteTestResponses() {
  const form = FormApp.getActiveForm();
  let n = 0;
  form.getResponses().forEach(r => {
    const hit = r.getItemResponses().some(ir =>
      ir.getItem().getTitle().indexOf('Q13.') === 0 && String(ir.getResponse()).indexOf('[TEST]') === 0);
    if (hit) { form.deleteResponse(r.getId()); n++; }
  });
  Logger.log('삭제한 테스트 응답: ' + n + '개');
}
