/* RUN JEJU 관광지 할인권 데이터 — 관리자는 이 파일만 고치면 됩니다.
 *
 * 항목 하나 = 코스 하나를 완주했을 때 받는 관광지 할인권 하나.
 *   id      겹치지 않는 이름
 *   course  이 코스(c1 등)를 완주하면 받습니다
 *   place   할인받는 관광지·체험 장소 이름
 *   perk    혜택 문구
 *   fake    1이면 "샘플"로 표시(실제 제휴 아님). 실제 제휴를 확인하면 지우고 ck를 넣으세요.
 *   ck      제휴를 확인한 날짜 'YYYY-MM-DD'
 *   until   쓸 수 있는 기간(선택, 확인한 것만)
 *   terms   사용 조건(선택, 확인한 것만. 예: '평일만, 1인 1회')
 * fake도 ck도 없는 항목은 화면에 나오지 않습니다.
 * 받는 조건은 앱이 판단합니다: 코스 거리를 다 채운 완주 기록이 있어야 합니다.
 */
window.TOUR_COUPONS=[
{id:'t1',course:'c1',place:'말등대 해녀 체험관',perk:'체험 프로그램 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t2',course:'c2',place:'바위 해안 전시관',perk:'입장료 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t3',course:'c3',place:'도두 전망 카페 전시실',perk:'전시 입장 1+1',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t4',course:'c4',place:'숲속 목공 체험방',perk:'체험비 15% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t5',course:'c5',place:'한담 바다 스튜디오',perk:'포토 촬영 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t6',course:'c6',place:'억새 언덕 승마 체험',perk:'체험비 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t7',course:'c7',place:'함덕 해변 서핑 클래스',perk:'수강료 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t8',course:'c8',place:'삼나무 숲 해설 투어',perk:'참가비 15% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t9',course:'c9',place:'절벽 유람선',perk:'승선권 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t10',course:'c10',place:'치유 숲 명상 프로그램',perk:'참가비 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t11',course:'c11',place:'칠십리 포구 낚시 체험',perk:'체험비 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t12',course:'c12',place:'돌담 마을 공방',perk:'만들기 체험 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t13',course:'c13',place:'밭담 농장 체험',perk:'수확 체험 10% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1},
{id:'t14',course:'c14',place:'바람언덕 패러글라이딩 체험',perk:'체험비 5% 할인',terms:'1인 1회, 현장에서 화면 제시',fake:1}
];
