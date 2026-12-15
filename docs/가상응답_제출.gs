/**
 * 테스트용 가상 응답 50개를 구글 폼에 제출한다. (실제 응답이 아닌 가짜 데이터)
 *
 * 사용: 구글 폼 편집 화면 ⋮ 메뉴 → Apps Script 에 붙여 넣고 submitFakeResponses 를 실행한다.
 * 지우기: 폼의 "응답" 탭 → ⋮ → "모든 응답 삭제". 실제 설문 폼에는 쓰지 마세요.
 *
 * 문항 번호(Q1, Q2, Q4, Q10)와 선택지 순서를 기준으로 고른다.
 * 선택지 순서: Q1 [혼자, 가족·친구, 단체, 외국인] / Q2 [당일, 1~2박, 3~4박, 5박+] / Q4 [교통, 숙소, 음식, 불편 없음]
 */
var COUNT = 50;
var FORM_ID = ''; // 시험에 쓴 폼: 1TrYbBzu2Kc4tNiEJhKu0x7cK6RkLe3y52VXJFWPg5sM // 폼에 연결된 스크립트가 아니면 폼 주소의 /d/ 와 /edit 사이 값을 넣는다.

// 여행자 유형별: Q1 선택지 번호, Q2 선택 확률, Q4 항목별 선택 확률(교통, 숙소, 음식), 자유 의견
var PROFILES = [
  { name: '20대 커플', n: 10, q1: 1, stay: [0.1, 0.6, 0.3, 0], pain: [0.5, 0.2, 0.6], text: [
    '버스 배차 간격이 너무 길어서 렌터카 없이 다니기 힘들었어요.',
    '인기 카페 웨이팅 시간을 미리 알 수 있으면 좋겠어요.',
    '사진 찍기 좋은 곳과 주차장 정보를 같이 보여주는 앱이 있으면 좋겠어요.',
    '숙소에서 관광지까지 이동 시간이 정확히 나오면 좋겠습니다.',
    '비 오는 날 갈 만한 실내 데이트 장소 추천이 필요했어요.'] },
  { name: '가족 여행', n: 10, q1: 1, stay: [0.05, 0.45, 0.45, 0.05], pain: [0.6, 0.3, 0.5], text: [
    '아이와 함께 갈 수 있는 식당인지 한눈에 알 수 있으면 좋겠어요.',
    '비 오는 날 아이와 갈 만한 실내 장소 추천이 필요했어요.',
    '주차 자리를 찾느라 시간을 많이 썼어요.',
    '유모차로 이동할 수 있는 곳인지 정보가 있으면 좋겠습니다.',
    '부모님 모시고 다니기 좋은 코스를 추천해 주면 좋겠어요.'] },
  { name: '혼자 여행', n: 10, q1: 0, stay: [0.05, 0.4, 0.45, 0.1], pain: [0.6, 0.3, 0.5], text: [
    '혼자 먹을 수 있는 식당 정보가 부족했어요.',
    '버스 환승이 복잡해서 길 찾기가 어려웠어요.',
    '혼밥 가능한 맛집과 게스트하우스 정보를 모아 주세요.',
    '밤에 늦게까지 다니기 불안했어요.',
    '대중교통으로 갈 수 있는 곳만 따로 모아 보고 싶어요.'] },
  { name: '친구·동호회 단체', n: 8, q1: 2, stay: [0.2, 0.6, 0.2, 0], pain: [0.5, 0.6, 0.4], text: [
    '단체 예약이 가능한 식당을 찾기 어려웠어요.',
    '인원이 많을 때 숙소 구하기가 힘들었습니다.',
    '버스 대절 정보를 한 곳에서 볼 수 있으면 좋겠어요.',
    '일정 중간에 날씨가 바뀌어서 계획을 다시 짜야 했어요.'] },
  { name: '외국인 여행자', n: 8, q1: 3, stay: [0, 0.2, 0.6, 0.2], pain: [0.6, 0.3, 0.4], text: [
    'It was hard to find bus information in English.',
    'Some local restaurants did not accept my overseas card.',
    'Please add menu and sign translation. It would help a lot.',
    'Taxi drivers could not understand my destination. A map with Korean names would help.',
    'I wanted to know which places are open and how crowded they are.'] },
  { name: '한 달 살기', n: 4, q1: 0, stay: [0, 0, 0.1, 0.9], pain: [0.5, 0.6, 0.3], text: [
    '장기 숙박 정보와 근처 마트, 병원 정보가 필요했어요.',
    '동네 맛집 정보가 관광지 위주라 현지 분들이 가는 곳을 알기 어려워요.',
    '오래 머물 때 쓸 수 있는 교통 정기권이나 할인이 있으면 좋겠어요.'] }
];

/** 같은 결과가 나오도록 하는 난수 생성기 (seed 고정) */
function makeRandom_(seed) {
  var a = seed;
  return function () {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    var t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function pickWeighted_(rand, weights) {
  var sum = weights.reduce(function (s, w) { return s + w; }, 0);
  var r = rand() * sum;
  for (var i = 0; i < weights.length; i++) { r -= weights[i]; if (r <= 0) return i; }
  return weights.length - 1;
}

/** 여행자 50명의 응답 값(선택지 번호, 글)을 만든다. */
function buildPersonas_() {
  var rand = makeRandom_(20261215);
  var list = [];
  PROFILES.forEach(function (p) {
    for (var i = 0; i < p.n; i++) {
      var pain = [];
      [0, 1, 2].forEach(function (k) { if (rand() < p.pain[k]) pain.push(k); });
      if (pain.length > 2) pain = pain.sort(function () { return rand() - 0.5; }).slice(0, 2);
      if (!pain.length) pain = [3]; // 불편한 점이 없었다
      list.push({
        type: p.name,
        q1: p.q1,
        q2: pickWeighted_(rand, p.stay),
        q4: pain.sort(),
        q10: rand() < 0.65 ? p.text[Math.floor(rand() * p.text.length)] : ''
      });
    }
  });
  // 유형 순서가 티 나지 않도록 섞는다.
  for (var j = list.length - 1; j > 0; j--) {
    var k = Math.floor(rand() * (j + 1));
    var tmp = list[j]; list[j] = list[k]; list[k] = tmp;
  }
  return list.slice(0, COUNT);
}

/** 폼에서 "Q숫자." 로 시작하는 문항을 찾는다. (같은 번호가 여러 개면 모두) */
function itemsByNumber_(form, number) {
  return form.getItems().filter(function (it) {
    return new RegExp('^Q' + number + '\\.').test(it.getTitle());
  });
}

function submitFakeResponses() {
  // 폼에 연결된 스크립트(폼의 ⋮ → Apps Script)면 지금 열린 폼을 쓰고, 따로 만든 프로젝트면 FORM_ID의 폼을 쓴다.
  var form = FORM_ID ? FormApp.openById(FORM_ID) : FormApp.getActiveForm();
  if (!form.isPublished()) form.setPublished(true); // 게시 안 된 폼은 응답을 받지 못한다 (끝나면 폼에서 게시 취소 가능)
  if (!form.isAcceptingResponses()) form.setAcceptingResponses(true);
  var q1 = itemsByNumber_(form, 1);
  var q2 = itemsByNumber_(form, 2);
  var q4 = itemsByNumber_(form, 4);
  var q10 = itemsByNumber_(form, 10);
  if (!q1.length || !q2.length || !q4.length) throw new Error('Q1, Q2, Q4 문항을 찾지 못했습니다. 제목이 "Q1." 형식인지 확인하세요.');

  var personas = buildPersonas_();
  var done = 0;
  personas.forEach(function (p) {
    var response = form.createResponse();
    q1.forEach(function (it) {
      var c = it.asMultipleChoiceItem().getChoices();
      response.withItemResponse(it.asMultipleChoiceItem().createResponse(c[p.q1].getValue()));
    });
    q2.forEach(function (it) {
      var c = it.asMultipleChoiceItem().getChoices();
      response.withItemResponse(it.asMultipleChoiceItem().createResponse(c[p.q2].getValue()));
    });
    q4.forEach(function (it) {
      var c = it.asCheckboxItem().getChoices();
      var values = p.q4.map(function (i) { return c[i].getValue(); });
      response.withItemResponse(it.asCheckboxItem().createResponse(values));
    });
    if (p.q10) {
      q10.forEach(function (it) {
        response.withItemResponse(it.asParagraphTextItem().createResponse(p.q10));
      });
    }
    response.submit();
    done++;
  });
  Logger.log('가상 응답 ' + done + '개를 제출했습니다. 확인 후 필요 없으면 폼의 응답 탭에서 삭제하세요.');
}
