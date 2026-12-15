(function () {
  'use strict';

  var TYPE_NAME = { radio: '객관식', checkbox: '체크박스', paragraph: '장문형' };
  var FORM_EDIT_URL = /^https:\/\/docs\.google\.com\/forms\/d\/[^/]+\/edit/;

  var fileInput = document.getElementById('file');
  var fileName = document.getElementById('fileName');
  var preview = document.getElementById('preview');
  var pvTitle = document.getElementById('pvTitle');
  var pvCount = document.getElementById('pvCount');
  var pvList = document.getElementById('pvList');
  var pvWarn = document.getElementById('pvWarn');
  var runBtn = document.getElementById('run');
  var statusEl = document.getElementById('status');
  var fillHeader = document.getElementById('fillHeader');
  var parsed = null;

  document.getElementById('version').textContent = 'v' + chrome.runtime.getManifest().version;

  function setStatus(text, kind) {
    statusEl.textContent = text;
    statusEl.className = kind || '';
  }

  function renderPreview() {
    pvList.textContent = '';
    pvWarn.textContent = '';
    pvTitle.textContent = parsed.title || '(제목 없음)';
    pvCount.textContent = '질문 ' + parsed.questions.length + '개';
    parsed.questions.forEach(function (q) {
      var li = document.createElement('li');
      li.textContent = q.title;
      var badge = document.createElement('span');
      badge.className = 'badge';
      badge.textContent = TYPE_NAME[q.type] + (q.type === 'paragraph' ? '' : ' ' + q.options.length + '개') + (q.required ? '' : ' · 선택');
      li.appendChild(badge);
      pvList.appendChild(li);
    });
    parsed.warnings.forEach(function (w) {
      var li = document.createElement('li');
      li.textContent = w;
      pvWarn.appendChild(li);
    });
    preview.hidden = false;
    runBtn.disabled = parsed.questions.length === 0;
  }

  fileInput.addEventListener('change', function () {
    var file = fileInput.files[0];
    if (!file) return;
    fileName.textContent = file.name;
    setStatus('');
    var isXlsx = /\.xlsx$/i.test(file.name);
    var load = isXlsx
      ? file.arrayBuffer().then(readXlsxRows).then(parseSurveyRows)
      : file.text().then(parseSurveyMarkdown);
    load.then(function (result) {
      parsed = result;
      renderPreview();
    }).catch(function (e) {
      parsed = null;
      preview.hidden = true;
      runBtn.disabled = true;
      setStatus('파일을 읽지 못했습니다: ' + e.message, 'error');
    });
  });

  async function sendToTab(tabId, message) {
    try {
      return await chrome.tabs.sendMessage(tabId, message);
    } catch (e) {
      // 확장프로그램을 설치하기 전에 열어 둔 탭에는 스크립트가 없으므로 직접 넣고 다시 보낸다.
      await chrome.scripting.executeScript({ target: { tabId: tabId }, files: ['content.js'] });
      return await chrome.tabs.sendMessage(tabId, message);
    }
  }

  runBtn.addEventListener('click', async function () {
    if (!parsed || !parsed.questions.length) return;
    runBtn.disabled = true;
    try {
      var tabs = await chrome.tabs.query({ active: true, currentWindow: true });
      var tab = tabs[0];
      if (!tab || !FORM_EDIT_URL.test(tab.url || '')) {
        setStatus('Google 폼 "편집" 화면을 연 탭에서 눌러 주세요. (주소가 docs.google.com/forms/d/…/edit)', 'error');
        return;
      }
      var ping = await sendToTab(tab.id, { type: 'JEJU_PING' });
      if (ping && ping.cards > 1) {
        var ok = confirm('이 폼에는 이미 질문이 ' + ping.cards + '개 있습니다.\n기존 질문 뒤에 ' + parsed.questions.length + '개를 추가할까요?');
        if (!ok) { setStatus('취소했습니다.'); return; }
      }
      await sendToTab(tab.id, {
        type: 'JEJU_FILL',
        payload: {
          title: parsed.title,
          description: parsed.description,
          questions: parsed.questions,
          fillHeader: fillHeader.checked
        }
      });
      setStatus('입력을 시작했습니다. 폼 화면 오른쪽 아래 진행 표시를 확인하세요. 이 창은 닫아도 됩니다.', 'ok');
    } catch (e) {
      setStatus('실행하지 못했습니다: ' + e.message, 'error');
    } finally {
      runBtn.disabled = false;
    }
  });
})();
