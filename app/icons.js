/* RUN JEJU 선 아이콘 한 벌 (24x24, 선 굵기 1.8). 화면 글자 속 이모지를 같은 모양의 선 아이콘으로 바꿔 그립니다.
   새 이모지를 쓰면 아래 MAP에 한 줄 추가하세요. 사용자가 쓴 글(.raw)과 대화창(.cb)은 바꾸지 않습니다. */
(function(){
const P={
run:'<circle cx="15" cy="4.5" r="1.8"/><path d="M6 10l4-2.5 4 1.5-2.5 5 3.5 2.5V21M11.500 14L9 17.500H5M14 9l2 3h3"/>',
medal:'<circle cx="12" cy="15" r="5"/><path d="M8.500 11L6 3h4l2 5 2-5h4l-2.500 8M10.500 15l1 1 2-2"/>',
cup:'<path d="M5 9h11v5a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5zM16 10h1.500a2.500 2.500 0 0 1 0 5H16M8.500 3v3M12.500 3v3"/>',
gift:'<path d="M4 9h16v4H4zM5.500 13v8h13v-8M12 9v12M12 9C8 9 7 7.500 7 6s2-2.500 3.500-1S12 9 12 9zM12 9c4 0 5-1.500 5-3s-2-2.500-3.500-1S12 9 12 9z"/>',
passport:'<rect x="5" y="3" width="14" height="18" rx="2"/><circle cx="12" cy="10.500" r="3.500"/><path d="M8.500 10.500h7M12 7c-1.500 2-1.500 5 0 7 1.500-2 1.500-5 0-7M9 17.500h6"/>',
lock:'<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
bag:'<path d="M6 10a6 6 0 0 1 12 0v9a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2zM10 4V3h4v1M9 21v-6h6v6M10 10h4"/>',
leaf:'<path d="M5 19C4 10 9 4 20 4c0 11-6 16-13 14M5 21c1-5 4-8 9-10"/>',
pin:'<path d="M12 21s7-6.500 7-11.500a7 7 0 0 0-14 0C5 14.500 12 21 12 21z"/><circle cx="12" cy="9.500" r="2.500"/>',
view:'<path d="M3 19l6-9 4 6 2.500-3.500L21 19z"/><circle cx="17" cy="6.500" r="2"/>',
fork:'<path d="M7 3v7a2.500 2.500 0 0 0 0 0M4.500 3v5a2.500 2.500 0 0 0 5 0V3M7 10.500V21M17 21v-7M17 14c-2.500 0-3-2-3-5s1.500-6 3-6z"/>',
check:'<circle cx="12" cy="12" r="9"/><path d="M8 12.500l2.700 2.700L16 9.500"/>',
sun:'<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.600 5.600L7 7M17 17l1.400 1.400M5.600 18.400L7 17M17 7l1.400-1.400"/>',
sunset:'<path d="M3 17h18M6 21h12M7 17a5 5 0 0 1 10 0M12 5v3M4.500 9.500l2 1.500M19.500 9.500l-2 1.500"/>',
scarf:'<path d="M5 6c4 3 10 3 14 0v4c-4 3-10 3-14 0zM8 12l-1 8h4l1-7.500"/>',
flag:'<path d="M6 21V4M6 5h11l-2.500 3.500L17 12H6"/>',
finish:'<path d="M5 21V4h14v9H5M9.700 4v9M14.300 4v9M5 8.500h14"/>',
glass:'<circle cx="7" cy="13" r="3.500"/><circle cx="17" cy="13" r="3.500"/><path d="M10.500 13c1-1 2-1 3 0M3.500 12L5 7M20.500 12L19 7"/>',
drop:'<path d="M12 3s6.500 7 6.500 11.500a6.500 6.500 0 0 1-13 0C5.500 10 12 3 12 3z"/>',
ticket:'<path d="M3 7h18v3.500a1.500 1.500 0 0 0 0 3V17H3v-3.500a1.500 1.500 0 0 0 0-3zM14.500 7v2M14.500 11v2M14.500 15v2"/>',
tree:'<path d="M12 3l5 7h-2.500l4 6h-13l4-6H7zM12 16v5"/>',
wave:'<path d="M3 9c2-2 4-2 6 0s4 2 6 0 4-2 6 0M3 14c2-2 4-2 6 0s4 2 6 0 4-2 6 0M3 19c2-2 4-2 6 0s4 2 6 0 4-2 6 0"/>',
mount:'<path d="M2.500 19C6 14 8 7 10.500 7c1 0 1 1.500 2 1.500S14 7 15 7c2 0 3.500 7 6.500 12z"/>',
cap:'<path d="M4 15a7 7 0 0 1 14 0M3 15h15c2 0 3 1 3 2.500H11c-3 0-5-1-8-1z"/>',
wc:'<circle cx="7" cy="5" r="1.700"/><circle cx="17" cy="5" r="1.700"/><path d="M12 3v18M5 9h4v6H5zM7 15v6M17 9l-2.500 6h5zM17 15v6"/>',
map:'<path d="M3 6l6-2.500 6 2.500 6-2.500V18l-6 2.500L9 18l-6 2.500zM9 3.500V18M15 6v14.500"/>',
cam:'<path d="M3 8h4l1.500-3h7L17 8h4v11H3z"/><circle cx="12" cy="13" r="3.500"/>',
chat:'<path d="M4 5h16v11H11l-4 4v-4H4z"/>',
shoe:'<path d="M3 8v9h18v-2c0-2-2-2.500-4-3l-6-4-2 1.500C7 11 5 10 5 8zM3 14.500h18M11.500 10.500l1.500-1M14 12l1.500-1"/>',
home:'<path d="M3 11l9-7 9 7M5.500 9.500V20h13V9.500M10 20v-6h4v6"/>',
store:'<path d="M4 4h16l1 5a2.500 2.500 0 0 1-4.500 1 3 3 0 0 1-4.500 0 3 3 0 0 1-4.500 0A2.500 2.500 0 0 1 3 9zM5 12v8h14v-8M10 20v-5h4v5"/>',
flower:'<circle cx="12" cy="12" r="2"/><path d="M12 10c-3-3-2-6 0-7 2 1 3 4 0 7M14 12c3-3 6-2 7 0-1 2-4 3-7 0M12 14c3 3 2 6 0 7-2-1-3-4 0-7M10 12c-3 3-6 2-7 0 1-2 4-3 7 0"/>',
cloud:'<path d="M7 18a4 4 0 0 1 0-8 5.500 5.500 0 0 1 10.500 1.500A3.300 3.300 0 0 1 17 18z"/>',
rain:'<path d="M7 14a4 4 0 0 1 0-8 5.500 5.500 0 0 1 10.500 1.500A3.300 3.300 0 0 1 17 14zM8 17l-1 3M12.500 17l-1 3M17 17l-1 3"/>',
park:'<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M10 17V8h3a2.500 2.500 0 0 1 0 5.500h-3"/>',
spark:'<path d="M12 3l1.800 6.200L20 11l-6.200 1.800L12 19l-1.800-6.200L4 11l6.200-1.800zM19 17v4M17 19h4"/>',
ban:'<circle cx="12" cy="12" r="8.500"/><path d="M6 6l12 12"/>',
seat:'<path d="M4 11h16M4 7h16M6 11v9M18 11v9M4 15h16"/>',
band:'<rect x="2.500" y="8.500" width="19" height="7" rx="3.500" transform="rotate(-35 12 12)"/><path d="M11 11l2 2M13 10.500l-2.500 3"/>',
bottle:'<path d="M10 3h4v3l2 3v10a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V9l2-3zM8 13h8"/>',
suit:'<rect x="4" y="8" width="16" height="12" rx="2"/><path d="M9 8V4h6v4M8.500 8v12M15.500 8v12"/>',
sock:'<path d="M9 3h7v9c0 2-1 3-2.500 4L9 20c-2 1.500-5 0-4.500-2.500C5 15 9 14 9 11zM9 6.500h7"/>',
shirt:'<path d="M8 4L3 7.500 5 11l2-1v10h10V10l2 1 2-3.500L16 4c-1 2-7 2-8 0z"/>',
leg:'<path d="M8 3l1 8-2 9M16 3l-1 8v6l4 3h-7l-1-3M8.500 11h6.500"/>',
arm:'<path d="M4 18c0-6 2-12 5-13l3 1-1 3-2 .500c0 2 0 3 1 3 6-2 10 0 10 4 0 3-3 4-6 4H4z"/>',
shower:'<path d="M5 21V7a4 4 0 0 1 8 0M9 10a4 4 0 0 1 8 0zM10.500 13v1.500M13 13v1.500M15.500 13v1.500M10.500 17v1.500M13 17v1.500M15.500 17v1.500"/>',
hand:'<path d="M7 12V6.500a1.500 1.500 0 0 1 3 0V11M10 10V4.500a1.500 1.500 0 0 1 3 0V11M13 10.500V6a1.500 1.500 0 0 1 3 0v6M16 9.500a1.500 1.500 0 0 1 3 0V15a6 6 0 0 1-6 6c-4 0-5-2-8.500-7 1-1.500 2.500-1 3.500.500"/>',
cal:'<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8.500 3v4M15.500 3v4M8 14h3"/>',
torch:'<path d="M7 3h10v4l-2.500 3v10h-5V10L7 7zM7 7h10M12 13v2"/>',
fire:'<path d="M12 21a6.500 6.500 0 0 1-6.500-6.500C5.500 10 10 9 10 3c4 2 5 5 5 7 1-.500 1.500-1.500 1.500-2.500 1.500 2 2 4.500 2 7A6.500 6.500 0 0 1 12 21z"/>',
swap:'<path d="M20 11a8 8 0 0 0-14-4L4 9M4 4v5h5M4 13a8 8 0 0 0 14 4l2-2M20 20v-5h-5"/>',
phone:'<rect x="7" y="3" width="10" height="18" rx="2"/><path d="M11 18h2"/>',
user:'<circle cx="12" cy="8" r="4"/><path d="M4.500 20.500c1-4 4-5.500 7.500-5.500s6.500 1.500 7.500 5.500"/>',
crown:'<path d="M4 18L3 7l5 4 4-6 4 6 5-4-1 11zM4 21h16"/>',
sprout:'<path d="M12 21v-9M12 13C7 13 5 10 5 6c5 0 7 3 7 7zM12 11c0-4 2-6 7-6 0 4-2 6-7 6z"/>',
snow:'<path d="M12 3v18M4 7.500l16 9M4 16.500l16-9M9.500 4.500L12 7l2.500-2.500M9.500 19.500L12 17l2.500 2.500"/>',
warn:'<path d="M12 4l9 16H3zM12 10v5M12 17.500v.100"/>',
umb:'<path d="M3 12a9 9 0 0 1 18 0zM12 3v9M12 12v6.500a2 2 0 0 1-4 0"/>',
clock:'<circle cx="12" cy="12" r="8.500"/><path d="M12 7v5l3.500 2"/>',
tel:'<path d="M5 4h4l1.500 5-2.500 1.500a11 11 0 0 0 5.500 5.500L15 13.500l5 1.500v4c0 1-1 1.500-2 1.500C10 20 4 13 3.500 6c0-1 .500-2 1.500-2z"/>',
qr:'<path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h2.500v2.500H14zM18 18h2v2h-2zM18 14h2M14 19.500h1.500"/>'
};
const MAP={'🏃':'run','💨':'run','🏅':'medal','☕':'cup','🎁':'gift','🛂':'passport','🔒':'lock','🎒':'bag','🌿':'leaf','🍂':'leaf','📍':'pin','🏞':'view','🍽':'fork','✅':'check','☀':'sun','🌞':'sun','🌅':'sunset','🧣':'scarf','🚩':'flag','🏁':'finish','🕶':'glass','💖':'glass','💧':'drop','🎟':'ticket','🌲':'tree','🌊':'wave','⛰':'mount','🧢':'cap','🎽':'cap','🚻':'wc','🗺':'map','📸':'cam','📷':'cam','💬':'chat','👟':'shoe','🥾':'shoe','🏘':'home','🏝':'home','🏪':'store','🌸':'flower','🌺':'flower','🌧':'rain','⛅':'cloud','🅿':'park','✨':'spark','🎉':'spark','🎀':'spark','🚫':'ban','🪑':'seat','🩹':'band','🧴':'bottle','🥤':'bottle','🍯':'bottle','🧳':'suit','🛍':'suit','🧦':'sock','👕':'shirt','🧥':'shirt','🦺':'shirt','🧒':'shirt','🦵':'leg','🦿':'leg','🦾':'arm','🚿':'shower','🙌':'hand','👋':'hand','📅':'cal','🗓':'cal','🔦':'torch','🔥':'fire','🔄':'swap','📱':'phone','📲':'phone','👤':'user','👑':'crown','🐣':'sprout','❄':'snow','⚠':'warn','☔':'umb','☂':'umb'};
const RE=new RegExp('('+Object.keys(MAP).join('|')+')\uFE0F?','gu');
const svg=(n,a)=>'<svg '+(a||'class="ic"')+' viewBox="0 0 24 24" aria-hidden="true">'+(P[n]||'')+'</svg>';
window.IC=n=>svg(n);
function swap(t){const p=t.parentNode;if(!p||!p.closest||p.closest('.raw,.cb,textarea,script,style'))return;const s=t.nodeValue;RE.lastIndex=0;if(!RE.test(s))return;RE.lastIndex=0;
 if(p.namespaceURI==='http://www.w3.org/2000/svg'){const m=RE.exec(s);RE.lastIndex=0;const f=parseFloat(p.getAttribute('font-size'))||11,z=f*1.3,x=+p.getAttribute('x')-z/2,y=+p.getAttribute('y')-f*.36-z/2;
  const g=document.createElementNS('http://www.w3.org/2000/svg','g');g.innerHTML=svg(MAP[m[1]],`class="icm" x="${x}" y="${y}" width="${z}" height="${z}"`);p.replaceWith(g);return}
 const h=document.createElement('template');h.innerHTML=s.replace(/[&<>]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;'}[c])).replace(RE,(_,e)=>svg(MAP[e]));t.replaceWith(h.content)}
function scan(n){if(n.nodeType===3){swap(n);return}if(n.nodeType!==1)return;const w=document.createTreeWalker(n,4),l=[];while(w.nextNode())l.push(w.currentNode);l.forEach(swap)}
const fr=document.getElementById('frame');scan(fr);
new MutationObserver(ms=>ms.forEach(m=>m.addedNodes.forEach(scan))).observe(fr,{childList:true,subtree:true});
})();
