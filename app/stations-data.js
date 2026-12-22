/* RUN JEJU 러닝 스테이션 데이터 — 관리자는 이 파일만 고치면 됩니다.
 *
 * 항목 하나 = 스테이션 하나. 필드:
 *   id        'st1' 처럼 겹치지 않는 이름
 *   name      스테이션 이름
 *   area      지역 (제주시 / 애월 / 함덕·조천 / 서귀포)
 *   pos       [x,y] 지도에 찍을 자리 (0~360, 0~200, 시제품용 약식 지도 기준)
 *   courses   가까운 코스 id 목록 (예: ['c1','c2']) — 코스 상세에 이 스테이션이 나옵니다
 *   amen      편의시설: water(물 보충) toilet(화장실) rest(휴식 공간) parking(주차장) storage(짐 보관) shower(샤워·탈의) gear(러닝 장비 대여)
 *             값이 true면 제공, false면 없음. fake 항목은 가상 값을 샘플 표시와 함께 보여 줍니다
 *   amenNote  편의시설 설명(선택)
 *   hours     운영 시간(선택, 확인한 것만)
 *   addr      실제 주소(선택, 확인한 것만)
 *   tel       연락처, 숫자와 - 만(선택). 샘플은 없는 국번 064-000 만 쓰고 전화 연결을 하지 않습니다
 *   lat, lon  실제 위도·경도(선택). 둘 다 있고 ck가 있으면 '길 찾기' 버튼이 열립니다
 *   shops     주변 카페·식당 목록. 항목: {type:'cafe'|'food', name, pt, perk}
 *               pt: 'partner' 제휴 확인 / 'planned' 제휴 예정 / 'general' 일반 주변 시설
 *               perk: 러닝 인증 혜택 문구 (partner 일 때만 화면에 나옴)
 *   ck        확인한 날짜 'YYYY-MM-DD'. 실제로 확인한 스테이션·제휴에만 넣습니다.
 *   photo     사진 파일 이름(선택, app/images 안. 예: "jeju3-4.jpg"). 생략하면 예시 사진을 번갈아 씁니다
 *   fake      1이면 "샘플"로 표시. 실제 확인 후에는 지우고 ck를 넣으세요.
 *
 * 규칙: fake도 ck도 없는 항목은 화면에 나오지 않습니다.
 *       fake 항목의 제휴·혜택은 가상입니다. 실제 업체 이름을 fake로 넣지 마세요.
 */
window.STATIONS_DATA=[
{id:'st1',name:'해안 러닝 스테이션',area:'제주시',pos:[138,48],courses:['c1','c2','c3'],
 addr:'제주시 샘플해안로 11',hours:'07:00~20:00',tel:'064-000-0001',
 amen:{water:true,toilet:true,rest:true,parking:true,storage:true,shower:true,gear:true},amenNote:'정자 쉼터와 음수대',
 shops:[{type:'cafe',name:'바당쉼 카페',pt:'partner',perk:'러닝 인증 화면을 보여 주면 음료 10% 할인'},{type:'food',name:'돌담국수',pt:'general'}],fake:1},
{id:'st2',name:'숲길 러닝 스테이션',area:'제주시',pos:[198,76],courses:['c4','c8'],
 addr:'제주시 샘플숲길 24',hours:'08:00~18:00',tel:'064-000-0002',
 amen:{water:true,toilet:true,rest:true,parking:true,storage:true,shower:false,gear:false},amenNote:'숲 입구 안내소 옆',
 shops:[{type:'cafe',name:'숲속 찻집',pt:'partner',perk:'완주 화면을 보여 주면 따뜻한 차 10% 할인'}],fake:1},
{id:'st3',name:'한담 러닝 스테이션',area:'애월',pos:[78,74],courses:['c5','c14'],
 addr:'애월읍 샘플한담길 7',hours:'08:00~19:00',tel:'064-000-0003',
 amen:{water:true,toilet:false,rest:true,parking:true,storage:true,shower:true,gear:false},
 shops:[{type:'cafe',name:'한담 오션카페',pt:'partner',perk:'완주 화면을 보여 주면 음료 10% 할인'},{type:'food',name:'어촌 해물집',pt:'general'}],fake:1},
{id:'st4',name:'오름 러닝 스테이션',area:'애월',pos:[96,122],courses:['c6','c14'],
 addr:'애월읍 샘플오름길 32',hours:'08:00~18:00',tel:'064-000-0004',
 amen:{water:true,toilet:true,rest:false,parking:true,storage:false,shower:false,gear:true},amenNote:'오름 입구 주차장 옆',
 shops:[{type:'cafe',name:'억새 카페',pt:'general'}],fake:1},
{id:'st5',name:'해변 러닝 스테이션',area:'함덕·조천',pos:[270,66],courses:['c7','c12'],
 addr:'조천읍 샘플해변로 15',hours:'07:00~20:00',tel:'064-000-0005',
 amen:{water:true,toilet:true,rest:true,parking:true,storage:true,shower:true,gear:true},amenNote:'해변 공원 안',
 shops:[{type:'cafe',name:'함덕 모래 카페',pt:'partner',perk:'러닝 인증 시 디저트 1개 서비스'},{type:'food',name:'바다뷰 브런치',pt:'partner',perk:'러너 세트 5% 할인'}],fake:1},
{id:'st6',name:'포구 러닝 스테이션',area:'서귀포',pos:[128,160],courses:['c9','c13'],
 addr:'서귀포시 샘플포구로 9',hours:'07:00~19:00',tel:'064-000-0006',
 amen:{water:true,toilet:true,rest:true,parking:false,storage:true,shower:false,gear:false},
 shops:[{type:'food',name:'절벽 아래 식당',pt:'partner',perk:'완주 화면을 보여 주면 음료 1잔 서비스'},{type:'cafe',name:'다리 앞 카페',pt:'general'}],fake:1},
{id:'st7',name:'치유 숲 러닝 스테이션',area:'서귀포',pos:[214,138],courses:['c10'],
 addr:'서귀포시 샘플치유길 18',hours:'09:00~17:00',tel:'064-000-0007',
 amen:{water:true,toilet:true,rest:true,parking:true,storage:false,shower:false,gear:false},
 shops:[{type:'cafe',name:'치유 숲 찻집',pt:'general'}],fake:1},
{id:'st8',name:'칠십리 러닝 스테이션',area:'서귀포',pos:[246,152],courses:['c11','c10'],
 addr:'서귀포시 샘플칠십리로 70',hours:'07:00~20:00',tel:'064-000-0008',
 amen:{water:true,toilet:true,rest:true,parking:true,storage:true,shower:true,gear:true},amenNote:'구간 중간 쉼터',
 shops:[{type:'cafe',name:'칠십리 카페',pt:'partner',perk:'러닝 인증 시 아메리카노 1+1'},{type:'food',name:'포구 식당',pt:'general'}],fake:1}
];
