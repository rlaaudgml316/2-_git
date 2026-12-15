/**
 * Google 폼 편집 화면에 질문을 자동으로 입력하는 콘텐츠 스크립트.
 * 팝업에서 { type: 'JEJU_FILL', payload: { title, description, questions, fillHeader } } 메시지를 받으면 실행한다.
 *
 * Google 폼의 화면 구조(aria-label 등)에 의존하므로, Google이 화면을 바꾸면 동작하지 않을 수 있다.
 */
(function () {
  'use strict';
  if (window.__jejuFormFiller) return;

  var CARD_BOX = '[role="checkbox"][aria-label="필수"]';
  var TITLE_EDITABLE = 'div[role="textbox"][contenteditable="true"]';
  var TYPE_LISTBOX = '[role="listbox"][aria-label="질문 유형"]';
  var OPTION_INPUT = 'input[aria-label="옵션 값"]';
  var ADD_OPTION_INPUT = 'input[aria-label="옵션 추가"]';
  var TYPE_LABEL = { radio: '객관식 질문', checkbox: '체크박스', paragraph: '장문형' };

  var cancelled = false;
  var running = false;

  function sleep(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }

  async function waitFor(fn, timeout, what) {
    var t0 = Date.now();
    for (;;) {
      var v = fn();
      if (v) return v;
      if (Date.now() - t0 > (timeout || 5000)) throw new Error((what || '화면 요소') + '을(를) 찾지 못했습니다.');
      await sleep(80);
    }
  }

  function isVisible(el) {
    var r = el.getBoundingClientRect();
    return r.width > 0 && r.height > 0;
  }

  function realClick(el) {
    var r = el.getBoundingClientRect();
    var o = { bubbles: true, cancelable: true, view: window, clientX: r.left + r.width / 2, clientY: r.top + r.height / 2, button: 0, buttons: 1, pointerId: 1, pointerType: 'mouse', isPrimary: true };
    var up = Object.assign({}, o, { buttons: 0 });
    el.dispatchEvent(new PointerEvent('pointerdown', o));
    el.dispatchEvent(new MouseEvent('mousedown', o));
    el.dispatchEvent(new PointerEvent('pointerup', up));
    el.dispatchEvent(new MouseEvent('mouseup', up));
    el.dispatchEvent(new MouseEvent('click', up));
  }

  /** 질문 카드: '필수' 스위치에서 위로 올라가며 제목 입력칸과 유형 선택칸을 모두 포함하는 첫 요소 */
  function getCards() {
    return Array.from(document.querySelectorAll(CARD_BOX)).map(function (box) {
      var el = box.parentElement;
      while (el && !(el.querySelector(TITLE_EDITABLE) && el.querySelector(TYPE_LISTBOX))) el = el.parentElement;
      return el;
    }).filter(Boolean);
  }

  /** 질문 카드 밖에 있는 입력칸: [0] 폼 제목, [1] 폼 설명 */
  function headerEditables() {
    var cards = getCards();
    return Array.from(document.querySelectorAll(TITLE_EDITABLE))
      .filter(function (e) { return !cards.some(function (c) { return c.contains(e); }); });
  }

  function cardTitleEl(card) { return card.querySelector(TITLE_EDITABLE); }
  function optionInputs(card) { return Array.from(card.querySelectorAll(OPTION_INPUT)); }

  function insertInEditable(el, text) {
    el.focus();
    var sel = window.getSelection();
    var range = document.createRange();
    range.selectNodeContents(el);
    sel.removeAllRanges();
    sel.addRange(range);
    document.execCommand('insertText', false, text);
  }

  /**
   * 폼 제목·설명 칸은 먼저 클릭해서 편집 상태로 만든 뒤에야 글자가 들어간다.
   * 입력 중 화면이 다시 그려질 수 있어 칸을 getEl()로 매번 새로 찾는다.
   */
  async function insertInEditableActive(getEl, text) {
    realClick(getEl());
    await sleep(400);
    getEl().focus();
    await sleep(250);
    insertInEditable(getEl(), text);
    await sleep(300);
  }

  /** "옵션 추가" 칸에 글자를 넣으면 그 글자를 가진 새 선택지가 만들어진다. */
  function insertInInput(input, text) {
    input.focus();
    document.execCommand('insertText', false, text);
  }

  /** 아직 아무것도 입력하지 않은 질문 제목인지(빈 칸이거나 안내 문구만 보이는 상태) */
  function isBlankTitle(text) {
    var t = text.trim();
    return t === '' || t === '제목 없는 질문';
  }

  /* ---------- 진행 표시 ---------- */
  var overlay = null;
  function showOverlay(message, opts) {
    opts = opts || {};
    if (!overlay) {
      overlay = document.createElement('div');
      overlay.id = 'jeju-form-filler-overlay';
      overlay.setAttribute('role', 'status');
      overlay.style.cssText = 'position:fixed;right:16px;bottom:16px;z-index:2147483647;max-width:320px;padding:12px 14px;border-radius:12px;background:#0A5C6B;color:#fff;font:14px/1.5 system-ui,sans-serif;box-shadow:0 4px 16px rgba(0,0,0,.3)';
      document.body.appendChild(overlay);
    }
    overlay.style.background = opts.error ? '#B3261E' : (opts.done ? '#1E7B3A' : '#0A5C6B');
    overlay.textContent = '';
    var msg = document.createElement('div');
    msg.textContent = message;
    overlay.appendChild(msg);
    if (typeof opts.progress === 'number') {
      var bar = document.createElement('div');
      bar.style.cssText = 'margin-top:8px;height:6px;border-radius:3px;background:rgba(255,255,255,.3);overflow:hidden';
      var fill = document.createElement('div');
      fill.style.cssText = 'height:100%;background:#F6D54A;width:' + Math.round(opts.progress * 100) + '%';
      bar.appendChild(fill);
      overlay.appendChild(bar);
    }
    var btn = document.createElement('button');
    btn.type = 'button';
    btn.textContent = opts.running ? '중지' : '닫기';
    btn.style.cssText = 'margin-top:8px;padding:4px 12px;border:0;border-radius:8px;background:#fff;color:#0A5C6B;font-weight:700;cursor:pointer';
    btn.addEventListener('click', function () {
      if (opts.running) cancelled = true;
      else { overlay.remove(); overlay = null; }
    });
    overlay.appendChild(btn);
  }

  /* ---------- 질문 한 개 입력 ---------- */
  async function addQuestionAtEnd() {
    var before = new Set(getCards());
    var cards = Array.from(before);
    var last = cards[cards.length - 1];
    if (last) {
      var t = cardTitleEl(last);
      if (t) { t.focus(); realClick(t); await sleep(200); }
    }
    var btn = await waitFor(function () {
      return Array.from(document.querySelectorAll('[role="button"][aria-label="질문 추가"]')).find(isVisible);
    }, 4000, '"질문 추가" 버튼');
    realClick(btn);
    await waitFor(function () { return getCards().length === before.size + 1; }, 5000, '새 질문 카드');
    await sleep(300);
  }

  async function setType(index, type) {
    var card = getCards()[index];
    var listbox = card.querySelector(TYPE_LISTBOX);
    var label = TYPE_LABEL[type];
    realClick(listbox);
    var item = await waitFor(function () {
      return Array.from(document.querySelectorAll('[role="option"]')).filter(isVisible)
        .find(function (o) { return o.textContent.trim() === label; });
    }, 4000, '질문 유형 "' + label + '"');
    realClick(item);
    await sleep(600);
    card = getCards()[index];
    if (type === 'paragraph') {
      await waitFor(function () { return optionInputs(getCards()[index]).length === 0; }, 3000, '장문형 전환');
    } else {
      await waitFor(function () { return optionInputs(getCards()[index]).length >= 1; }, 3000, '선택지 입력칸');
    }
  }

  /**
   * 기본으로 들어 있는 "옵션 1"은 글자를 바꿔도 다른 칸으로 옮겨 가면 원래 값으로 돌아가 버린다.
   * 그래서 선택지를 모두 "옵션 추가" 칸으로 새로 만든 뒤, 처음부터 있던 기본 선택지를 삭제한다.
   */
  async function setOptions(index, options) {
    await waitFor(function () { return optionInputs(getCards()[index])[0]; }, 3000, '기본 선택지');
    var preexisting = optionInputs(getCards()[index]).length;

    for (var i = 0; i < options.length; i++) {
      if (cancelled) return;
      var add = await waitFor(function () { return getCards()[index].querySelector(ADD_OPTION_INPUT); }, 3000, '"옵션 추가" 칸');
      var count = optionInputs(getCards()[index]).length;
      insertInInput(add, options[i]);
      await waitFor(function () { return optionInputs(getCards()[index]).length === count + 1; }, 3000, '선택지 ' + (i + 1));
      await sleep(120);
    }

    for (var d = 0; d < preexisting; d++) {
      var total = optionInputs(getCards()[index]).length;
      var del = await waitFor(function () { return getCards()[index].querySelector('[aria-label="옵션 삭제"]'); }, 3000, '기본 선택지 삭제 버튼');
      realClick(del);
      await waitFor(function () { return optionInputs(getCards()[index]).length === total - 1; }, 3000, '기본 선택지 삭제');
      await sleep(150);
    }

    var values = optionInputs(getCards()[index]).map(function (el) { return el.value; });
    if (values.length !== options.length) throw new Error('선택지 개수가 다릅니다: ' + values.length + '/' + options.length);
    for (var k = 0; k < options.length; k++) {
      if (values[k] !== options[k]) throw new Error('선택지 ' + (k + 1) + ' 입력 확인 실패: "' + values[k] + '"');
    }
  }

  async function setRequired(index, wanted) {
    var box = getCards()[index].querySelector(CARD_BOX);
    var on = box.getAttribute('aria-checked') === 'true';
    if (on !== wanted) {
      realClick(box);
      // 화면에 반영되기까지 잠깐 걸리므로 최대 3초까지 기다리며 확인한다.
      await waitFor(function () {
        return (getCards()[index].querySelector(CARD_BOX).getAttribute('aria-checked') === 'true') === wanted;
      }, 3000, '필수 설정 변경');
    }
  }

  async function fillOneQuestion(index, q) {
    var card = getCards()[index];
    var titleEl = cardTitleEl(card);
    insertInEditable(titleEl, q.title);
    await sleep(300);
    // 제목 내용에 따라 Google 폼이 유형을 자동으로 바꿀 수 있어서, 제목 입력 뒤에 유형을 직접 지정한다.
    await setType(index, q.type);
    if (q.type !== 'paragraph') await setOptions(index, q.options);
    await setRequired(index, q.required);
    var written = cardTitleEl(getCards()[index]).textContent.trim();
    if (written !== q.title) throw new Error('질문 제목 입력 확인 실패: "' + written + '"');
  }

  /* ---------- 전체 실행 ---------- */
  async function fill(payload) {
    if (running) throw new Error('이미 입력 중입니다.');
    running = true;
    cancelled = false;
    var questions = payload.questions || [];
    var total = questions.length;
    var done = 0;
    try {
      showOverlay('입력을 시작합니다…', { progress: 0, running: true });

      var cards = getCards();

      if (payload.fillHeader) {
        // 제목을 입력하면 Google 폼이 위쪽 영역을 다시 그리므로, 칸을 매번 새로 찾는다.
        if (payload.title) {
          await insertInEditableActive(function () { return headerEditables()[0]; }, payload.title);
        }
        if (payload.description) {
          await insertInEditableActive(function () { return headerEditables()[1]; }, payload.description);
        }
        var hdr = headerEditables();
        if (payload.title && hdr[0].textContent.trim() !== payload.title) throw new Error('폼 제목 입력 확인 실패');
        if (payload.description && hdr[1].textContent.trim() !== payload.description) throw new Error('폼 설명 입력 확인 실패');
      }

      var reuseFirst = cards.length === 1 && isBlankTitle(cardTitleEl(cards[0]).textContent) && optionInputs(cards[0]).length <= 1;
      var base = reuseFirst ? 0 : cards.length;

      for (var i = 0; i < total; i++) {
        if (cancelled) { showOverlay('중지했습니다. ' + done + '/' + total + '개 입력됨.', { error: true }); return { done: done, total: total, cancelled: true }; }
        showOverlay('질문 입력 중 ' + (i + 1) + '/' + total, { progress: i / total, running: true });
        if (!(i === 0 && reuseFirst)) await addQuestionAtEnd();
        await fillOneQuestion(base + i, questions[i]);
        done++;
      }
      showOverlay('완료: 질문 ' + done + '개를 입력했습니다. 체크박스의 최대 선택 개수는 제목 안내 문구만 들어갔으니 필요하면 직접 설정하세요.', { done: true, progress: 1 });
      return { done: done, total: total };
    } catch (e) {
      showOverlay('오류(' + (done + 1) + '번째 질문): ' + e.message, { error: true });
      throw e;
    } finally {
      running = false;
    }
  }

  window.__jejuFormFiller = { fill: fill, getCards: getCards };

  if (typeof chrome !== 'undefined' && chrome.runtime && chrome.runtime.onMessage) {
    chrome.runtime.onMessage.addListener(function (message, sender, sendResponse) {
      if (!message) return;
      if (message.type === 'JEJU_PING') {
        sendResponse({ ok: true, cards: getCards().length });
        return;
      }
      if (message.type === 'JEJU_FILL') {
        fill(message.payload).catch(function () { /* 오류는 화면 알림에 표시됨 */ });
        sendResponse({ ok: true, started: true });
      }
    });
  }
})();
