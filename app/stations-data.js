/* RUN JEJU 러닝 스테이션 데이터 — 관리자는 이 파일만 고치면 됩니다.
 *
 * 항목 하나 = 스테이션 하나. 필드:
 *   id        'st1' 처럼 겹치지 않는 이름
 *   name      스테이션 이름
 *   area      지역 (제주시 / 애월 / 함덕·조천 / 서귀포)
 *   pos       [x,y] 지도에 찍을 자리 (0~360, 0~200, 시제품용 약식 지도 기준)
 *   courses   가까운 코스 id 목록 (예: ['c1','c2']) — 코스 상세에 이 스테이션이 나옵니다
 *   amen      편의시설: water(물 보충) toilet(화장실) rest(휴식 공간) parking(주차장)
 *             값이 true면 있음, false면 없음, 생략하면 "미등록"
 *   amenNote  편의시설 설명(선택)
 *   hours     운영 시간(선택, 확인한 것만)
 *   shops     주변 카페·식당 목록. 항목: {type:'cafe'|'food', name, pt, perk}
 *               pt: 'partner' 제휴 확인 / 'planned' 제휴 예정 / 'general' 일반 주변 시설
 *               perk: 러닝 인증 혜택 문구 (partner 일 때만 화면에 나옴)
 *   ck        확인한 날짜 'YYYY-MM-DD'. 실제로 확인한 스테이션·제휴에만 넣습니다.
 *   photo     사진 파일 이름(선택, app/images 안. 예: "jeju3-4.jpg"). 생략하면 예시 사진을 번갈아 씁니다
 *   fake      1이면 "가상 예시"로 표시. 실제 확인 후에는 지우고 ck를 넣으세요.
 *
 * 규칙: fake도 ck도 없는 항목은 화면에 나오지 않습니다.
 *       ck 없이 pt:'partner'는 인정하지 않고 "제휴 예정"으로 보여 줍니다(가상 예시 제외).
 */
window.STATIONS_DATA=[
{id:'st1',name:'해안 러닝 스테이션',area:'제주시',pos:[138,48],courses:['c1','c2','c3'],
 amen:{water:true,toilet:true,rest:true,parking:true},amenNote:'정자 쉼터와 음수대(가상)',
 shops:[{type:'cafe',name:'바당쉼 카페',pt:'partner',perk:'러닝 인증 화면을 보여 주면 음료 10% 할인(가상)'},{type:'food',name:'돌담국수',pt:'general'}],fake:1},
{id:'st2',name:'숲길 러닝 스테이션',area:'제주시',pos:[198,76],courses:['c4','c8'],
 amen:{water:true,toilet:true,rest:true,parking:true},amenNote:'숲 입구 안내소 옆(가상)',
 shops:[{type:'cafe',name:'숲속 찻집',pt:'planned'}],fake:1},
{id:'st3',name:'한담 러닝 스테이션',area:'애월',pos:[78,74],courses:['c5','c14'],
 amen:{water:true,toilet:false,rest:true,parking:true},
 shops:[{type:'cafe',name:'한담 오션카페',pt:'planned'},{type:'food',name:'어촌 해물집',pt:'general'}],fake:1},
{id:'st4',name:'오름 러닝 스테이션',area:'애월',pos:[96,122],courses:['c6','c14'],
 amen:{water:true,toilet:true,rest:false,parking:true},amenNote:'오름 입구 주차장 옆(가상)',
 shops:[{type:'cafe',name:'억새 카페',pt:'general'}],fake:1},
{id:'st5',name:'해변 러닝 스테이션',area:'함덕·조천',pos:[270,66],courses:['c7','c12'],
 amen:{water:true,toilet:true,rest:true,parking:true},amenNote:'해변 공원 안(가상)',
 shops:[{type:'cafe',name:'함덕 모래 카페',pt:'partner',perk:'러닝 인증 시 디저트 1개 서비스(가상)'},{type:'food',name:'바다뷰 브런치',pt:'planned'}],fake:1},
{id:'st6',name:'포구 러닝 스테이션',area:'서귀포',pos:[128,160],courses:['c9','c13'],
 amen:{water:true,toilet:true,rest:true,parking:false},
 shops:[{type:'food',name:'절벽 아래 식당',pt:'planned'},{type:'cafe',name:'다리 앞 카페',pt:'general'}],fake:1},
{id:'st7',name:'치유 숲 러닝 스테이션',area:'서귀포',pos:[214,138],courses:['c10'],
 amen:{water:true,toilet:true,rest:true,parking:true},
 shops:[{type:'cafe',name:'치유 숲 찻집',pt:'general'}],fake:1},
{id:'st8',name:'칠십리 러닝 스테이션',area:'서귀포',pos:[246,152],courses:['c11','c10'],
 amen:{water:true,toilet:true,rest:true,parking:true},amenNote:'구간 중간 쉼터(가상)',
 shops:[{type:'cafe',name:'칠십리 카페',pt:'partner',perk:'러닝 인증 시 아메리카노 1+1(가상)'},{type:'food',name:'포구 식당',pt:'general'}],fake:1}
];
