/**
 * 설문지 마크다운 → 질문 목록 변환기 (docs/설문지.md 형식)
 *
 * 인식하는 형식
 *   # 제목                      → 폼 제목
 *   제목 아래 ~ 첫 '---' 사이     → 폼 설명
 *   **Q1. 질문 (하나 선택)**      → 객관식
 *   **Q4. 질문 (최대 2개 선택)**  → 체크박스 (제목에 안내 문구 유지)
 *   **Q7. 질문 (모두 선택)**      → 체크박스 (제목에 안내 문구 유지)
 *   **Q10. 질문 (주관식)**        → 장문형, 선택 사항 (안내 문구를 '(선택)'으로 바꿈)
 *   - [ ] 선택지                 → 직전 질문의 선택지 ('- 선택지'도 가능)
 *   ## 1부. ..., ---, > 인용      → 무시
 *
 * 안내 문구가 없으면 선택지가 있으면 객관식, 없으면 장문형으로 처리한다.
 */
function parseSurveyMarkdown(text) {
  var lines = String(text).replace(/^﻿/, '').split(/\r?\n/);
  var result = { title: '', description: '', questions: [], warnings: [] };
  var descLines = [];
  var phase = 'start'; // start → desc → body
  var current = null;

  function finishQuestion() {
    if (!current) return;
    var raw = current.raw.replace(/\s+/g, ' ').trim();
    var options = current.options;
    var q = { title: raw, type: 'radio', options: options, required: true, maxSelect: 0 };
    var m;

    if (/\(\s*주관식\s*\)\s*$/.test(raw)) {
      q.type = 'paragraph';
      q.required = false;
      q.title = raw.replace(/\(\s*주관식\s*\)\s*$/, '(선택)').trim();
    } else if (/\(\s*하나\s*선택\s*\)\s*$/.test(raw)) {
      q.type = 'radio';
      q.title = raw.replace(/\(\s*하나\s*선택\s*\)\s*$/, '').trim();
    } else if ((m = raw.match(/\(\s*최대\s*(\d+)\s*개\s*선택\s*\)\s*$/))) {
      q.type = 'checkbox';
      q.maxSelect = parseInt(m[1], 10);
    } else if (/\(\s*모두\s*선택\s*\)\s*$/.test(raw)) {
      q.type = 'checkbox';
    } else if (options.length === 0) {
      q.type = 'paragraph';
      q.required = false;
    }

    if (q.type !== 'paragraph' && options.length === 0) {
      result.warnings.push('"' + raw + '" 에 선택지가 없어 장문형으로 바꿨습니다.');
      q.type = 'paragraph';
      q.required = false;
    }
    if (q.type === 'paragraph') q.options = [];

    result.questions.push(q);
    current = null;
  }

  for (var i = 0; i < lines.length; i++) {
    var line = lines[i].trim();
    var qm = line.match(/^\*\*(.+)\*\*$/);
    var tm = line.match(/^#\s+(.+)$/);

    if (!result.title && tm) {
      result.title = tm[1].trim();
      phase = 'desc';
      continue;
    }

    if (phase === 'desc') {
      if (/^---+$/.test(line) || /^#{2,}\s/.test(line) || qm) {
        phase = 'body';
      } else {
        if (line && line.charAt(0) !== '>') descLines.push(line);
        continue;
      }
    }

    if (/^---+$/.test(line) || /^#{1,6}\s/.test(line)) continue;

    if (qm) {
      finishQuestion();
      current = { raw: qm[1], options: [] };
      continue;
    }

    var om = line.match(/^[-*+]\s+(?:\[[ xX]?\]\s*)?(.+)$/);
    if (om && current) {
      current.options.push(om[1].trim());
    }
  }
  finishQuestion();

  result.description = descLines.join(' ');
  if (!result.questions.length) result.warnings.push('질문을 찾지 못했습니다. **Q1. 질문** 형식인지 확인하세요.');
  return result;
}

if (typeof globalThis !== 'undefined') globalThis.parseSurveyMarkdown = parseSurveyMarkdown;
