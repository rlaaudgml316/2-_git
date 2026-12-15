/**
 * 제주 여행자 불편 사항 설문 - Google 설문지 자동 생성 스크립트
 *
 * 사용법
 * 1) https://script.google.com 에서 [새 프로젝트]를 만든다.
 * 2) 이 파일 내용을 Code.gs에 붙여 넣고 저장한다.
 * 3) 함수 선택 칸에서 createJejuSurvey 를 고르고 [실행]을 누른다.
 * 4) 처음 실행하면 권한 승인 창이 뜬다. 본인 계정으로 허용한다. (설문지 만들기 권한)
 * 5) 아래쪽 [실행 로그]에 나온 편집 주소로 들어가 확인한다.
 *
 * 문서(docs/설문지.md)와 같은 10문항이다.
 * - Q1~Q9 필수, Q10(주관식)만 선택
 * - 체크박스의 "최대 N개"는 응답 검증으로 실제 제한한다.
 */

var FORM_TITLE = '제주 여행자 불편 사항 설문';
var FORM_DESCRIPTION =
  '제주 여행자를 위한 앱을 만들기 위해 여행 중 겪는 불편을 알아보고 있습니다. ' +
  '응답은 앱 기획에만 사용하며, 약 3분이면 끝납니다.';

function createJejuSurvey() {
  var form = FormApp.create(FORM_TITLE);
  form.setDescription(FORM_DESCRIPTION);

  // 1부. 기본 정보
  addChoice_(form, 'Q1. 제주에는 어떤 방식으로 오셨나요?', [
    '국내 거주 / 혼자 여행',
    '국내 거주 / 가족 또는 친구와 여행',
    '국내 거주 / 단체 여행(회사, 동호회 등)',
    '해외 거주 / 외국인 여행자'
  ]);

  addChoice_(form, 'Q2. 제주에서 머무는 기간은 어느 정도인가요?', [
    '당일',
    '1박 2일 ~ 2박 3일',
    '3박 4일 ~ 4박 5일',
    '5박 이상 (한 달 살기 포함)'
  ]);

  // 2부. 여행 중 불편 사항
  addChoice_(form, 'Q3. 제주에서 주로 어떻게 이동하셨나요?', [
    '렌터카',
    '버스 등 대중교통',
    '택시',
    '자전거, 전동 킥보드 등',
    '투어 상품(버스, 택시 투어 등)'
  ]);

  addCheckbox_(form, 'Q4. 여행 중 가장 불편했던 영역은 무엇인가요? (최대 2개 선택)', [
    '교통(대중교통 배차, 렌터카 이용, 주차)',
    '숙소(예약, 위치, 정보 부족)',
    '음식(맛집 정보, 웨이팅, 가격)',
    '관광지(혼잡, 이용 정보, 운영 시간)',
    '날씨 변화(비, 바람, 안개 등)',
    '언어와 소통',
    '결제, 가격(바가지 우려 포함)',
    '불편한 점이 없었다'
  ], 2);

  addCheckbox_(form, 'Q5. 여행 정보를 주로 어디서 찾으셨나요? (최대 2개 선택)', [
    '지도 앱(네이버 지도, 카카오맵, 구글 지도 등)',
    '블로그, 후기 글',
    '인스타그램, 유튜브 등 SNS',
    '여행 앱, 예약 플랫폼',
    '지인 추천',
    '현지 안내소, 숙소 직원'
  ], 2);

  addChoice_(form, 'Q6. 정보를 찾을 때 가장 어려웠던 점은 무엇인가요?', [
    '정보가 너무 많아 믿을 만한 것을 고르기 어렵다',
    '정보가 오래되어 실제와 다르다(휴무, 폐업 등)',
    '여러 앱을 오가야 해서 번거롭다',
    '내 위치 주변의 실시간 정보를 알기 어렵다',
    '큰 어려움은 없었다'
  ]);

  addCheckbox_(form, 'Q7. 갑작스러운 상황에서 곤란했던 적이 있다면 무엇인가요? (모두 선택)', [
    '날씨 악화로 일정을 바꿔야 했다',
    '휴무, 마감으로 헛걸음을 했다',
    '주차 자리를 찾지 못했다',
    '막차, 배차 간격 때문에 이동이 막혔다',
    '사람이 너무 몰려 오래 기다렸다',
    '없었다'
  ], 0);

  // 3부. 앱에 대한 의견
  addCheckbox_(form, 'Q8. 제주 여행 앱에 꼭 있었으면 하는 기능은 무엇인가요? (최대 3개 선택)', [
    '실시간 날씨와 날씨에 맞는 코스 추천',
    '관광지, 식당의 실시간 혼잡도, 휴무 정보',
    '주차장 위치와 빈자리 정보',
    '대중교통, 택시 연계 길찾기',
    '일정 짜기와 동선 자동 정리',
    '외국어 번역, 통역 기능',
    '믿을 수 있는 가격, 후기 정보',
    '긴급 상황 안내(병원, 응급, 도움 요청)'
  ], 3);

  addChoice_(form, 'Q9. 이런 앱이 나온다면 사용해 보실 의향이 있나요?', [
    '꼭 사용해 보고 싶다',
    '사용해 볼 것 같다',
    '보통이다',
    '사용하지 않을 것 같다'
  ]);

  // 4부. 자유 의견 (선택)
  form.addParagraphTextItem()
    .setTitle('Q10. 제주 여행 중 겪은 불편이나 앱에 바라는 점을 자유롭게 적어 주세요. (선택)')
    .setRequired(false);

  Logger.log('편집 주소: ' + form.getEditUrl());
  Logger.log('응답자 주소: ' + form.getPublishedUrl());
}

/** 객관식(하나 선택), 필수 */
function addChoice_(form, title, choices) {
  form.addMultipleChoiceItem()
    .setTitle(title)
    .setChoiceValues(choices)
    .setRequired(true);
}

/** 체크박스(여러 개 선택), 필수. maxSelect가 0이면 개수 제한 없음 */
function addCheckbox_(form, title, choices, maxSelect) {
  var item = form.addCheckboxItem()
    .setTitle(title)
    .setChoiceValues(choices)
    .setRequired(true);

  if (maxSelect > 0) {
    var validation = FormApp.createCheckboxValidation()
      .setHelpText('최대 ' + maxSelect + '개까지 선택할 수 있어요.')
      .requireSelectAtMost(maxSelect)
      .build();
    item.setValidation(validation);
  }
}
