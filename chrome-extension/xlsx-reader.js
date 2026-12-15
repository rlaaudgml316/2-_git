/**
 * 외부 라이브러리 없이 .xlsx 첫 번째 시트를 읽는다. (xlsx = zip + XML)
 * readXlsxRows(arrayBuffer) -> Promise<string[][]>  (행 → 칸 문자열, 빈 칸은 '')
 * parseSurveyRows(rows)     -> parseSurveyMarkdown과 같은 모양의 { title, description, questions, warnings }
 */
(function (global) {
  'use strict';

  async function inflateRaw(bytes) {
    var stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream('deflate-raw'));
    return new Uint8Array(await new Response(stream).arrayBuffer());
  }

  async function unzip(buffer) {
    var view = new DataView(buffer);
    var u8 = new Uint8Array(buffer);
    var dec = new TextDecoder('utf-8');
    var eocd = -1;
    for (var i = u8.length - 22; i >= 0 && i >= u8.length - 65557; i--) {
      if (view.getUint32(i, true) === 0x06054b50) { eocd = i; break; }
    }
    if (eocd < 0) throw new Error('엑셀(.xlsx) 파일이 아닙니다.');
    var count = view.getUint16(eocd + 10, true);
    var pos = view.getUint32(eocd + 16, true);
    var entries = {};
    for (var n = 0; n < count; n++) {
      if (view.getUint32(pos, true) !== 0x02014b50) throw new Error('파일이 손상되었습니다.');
      var method = view.getUint16(pos + 10, true);
      var csize = view.getUint32(pos + 20, true);
      var nameLen = view.getUint16(pos + 28, true);
      var extraLen = view.getUint16(pos + 30, true);
      var commentLen = view.getUint16(pos + 32, true);
      var localPos = view.getUint32(pos + 42, true);
      var name = dec.decode(u8.subarray(pos + 46, pos + 46 + nameLen));
      entries[name] = { method: method, csize: csize, localPos: localPos };
      pos += 46 + nameLen + extraLen + commentLen;
    }
    return {
      has: function (name) { return !!entries[name]; },
      text: async function (name) {
        var e = entries[name];
        if (!e) return null;
        var lp = e.localPos;
        var start = lp + 30 + view.getUint16(lp + 26, true) + view.getUint16(lp + 28, true);
        var data = u8.subarray(start, start + e.csize);
        if (e.method === 8) data = await inflateRaw(data);
        else if (e.method !== 0) throw new Error('지원하지 않는 압축 방식입니다.');
        return dec.decode(data);
      }
    };
  }

  function xml(text) {
    var doc = new DOMParser().parseFromString(text, 'application/xml');
    if (doc.getElementsByTagName('parsererror').length) throw new Error('엑셀 내부 XML을 읽지 못했습니다.');
    return doc;
  }

  function allText(node) {
    var out = '';
    var ts = node.getElementsByTagName('t');
    for (var i = 0; i < ts.length; i++) {
      // 발음 표기(rPh) 안의 글자는 제외
      var p = ts[i].parentNode, skip = false;
      while (p && p !== node) { if (p.localName === 'rPh') { skip = true; break; } p = p.parentNode; }
      if (!skip) out += ts[i].textContent;
    }
    return out;
  }

  function colIndex(ref) {
    var letters = /^[A-Z]+/i.exec(ref)[0].toUpperCase();
    var n = 0;
    for (var i = 0; i < letters.length; i++) n = n * 26 + (letters.charCodeAt(i) - 64);
    return n - 1;
  }

  async function readXlsxRows(buffer) {
    var zip = await unzip(buffer);

    var shared = [];
    var sst = await zip.text('xl/sharedStrings.xml');
    if (sst) {
      var sis = xml(sst).getElementsByTagName('si');
      for (var i = 0; i < sis.length; i++) shared.push(allText(sis[i]));
    }

    // 첫 번째 시트 파일 찾기
    var sheetPath = 'xl/worksheets/sheet1.xml';
    var wb = await zip.text('xl/workbook.xml');
    var rels = await zip.text('xl/_rels/workbook.xml.rels');
    if (wb && rels) {
      var first = xml(wb).getElementsByTagName('sheet')[0];
      var rid = first && (first.getAttribute('r:id') || first.getAttributeNS('http://schemas.openxmlformats.org/officeDocument/2006/relationships', 'id'));
      var relEls = xml(rels).getElementsByTagName('Relationship');
      for (var k = 0; k < relEls.length; k++) {
        if (relEls[k].getAttribute('Id') === rid) {
          var target = relEls[k].getAttribute('Target').replace(/^\/?(xl\/)?/, '');
          sheetPath = 'xl/' + target;
        }
      }
    }
    var sheetXml = await zip.text(sheetPath);
    if (!sheetXml) throw new Error('시트를 찾지 못했습니다.');

    var rows = [];
    var rowEls = xml(sheetXml).getElementsByTagName('row');
    for (var r = 0; r < rowEls.length; r++) {
      var rowNum = parseInt(rowEls[r].getAttribute('r'), 10) - 1;
      var cells = [];
      var cEls = rowEls[r].getElementsByTagName('c');
      for (var c = 0; c < cEls.length; c++) {
        var cell = cEls[c];
        var type = cell.getAttribute('t');
        var value = '';
        if (type === 'inlineStr') {
          value = allText(cell);
        } else {
          var v = cell.getElementsByTagName('v')[0];
          if (v) value = type === 's' ? (shared[parseInt(v.textContent, 10)] || '') : v.textContent;
        }
        cells[colIndex(cell.getAttribute('r'))] = String(value).trim();
      }
      for (var f = 0; f < cells.length; f++) if (cells[f] === undefined) cells[f] = '';
      rows[isNaN(rowNum) ? rows.length : rowNum] = cells;
    }
    for (var g = 0; g < rows.length; g++) if (!rows[g]) rows[g] = [];
    return rows;
  }

  var TYPE_MAP = [
    [/^(객관식|단일|라디오|radio)/i, 'radio'],
    [/^(체크|복수|다중|checkbox)/i, 'checkbox'],
    [/^(주관식|장문|서술|단답|paragraph|text)/i, 'paragraph']
  ];

  function parseSurveyRows(rows) {
    var result = { title: '', description: '', questions: [], warnings: [] };
    var headerRow = -1;
    for (var i = 0; i < rows.length; i++) {
      var a = (rows[i][0] || '').trim();
      if (a === '질문') { headerRow = i; break; }
      if (a === '폼 제목') result.title = (rows[i][1] || '').trim();
      else if (a === '폼 설명') result.description = (rows[i][1] || '').trim();
    }
    if (headerRow < 0) {
      result.warnings.push('머리글 줄(질문 / 유형 / 필수 / 선택지…)을 찾지 못했습니다. 양식 파일을 그대로 사용해 주세요.');
      return result;
    }
    for (var r = headerRow + 1; r < rows.length; r++) {
      var row = rows[r];
      var title = (row[0] || '').trim();
      var typeText = (row[1] || '').trim();
      var reqText = (row[2] || '').trim();
      var options = row.slice(3).map(function (s) { return (s || '').trim(); }).filter(Boolean);
      if (!title && !typeText && !options.length) continue;
      var label = (r + 1) + '행';
      if (!title) { result.warnings.push(label + ': 질문이 비어 있어 건너뜁니다.'); continue; }

      var type = null;
      for (var m = 0; m < TYPE_MAP.length; m++) if (TYPE_MAP[m][0].test(typeText)) { type = TYPE_MAP[m][1]; break; }
      if (!type) {
        type = options.length ? 'radio' : 'paragraph';
        result.warnings.push(label + ': 유형 "' + typeText + '"을(를) 알 수 없어 ' + (type === 'radio' ? '객관식' : '주관식') + '으로 처리합니다.');
      }
      if (type !== 'paragraph' && options.length < 2) {
        result.warnings.push(label + ': 선택지가 ' + options.length + '개뿐입니다. (' + title.slice(0, 20) + ')');
        if (!options.length) { result.warnings.push(label + ': 선택지가 없어 건너뜁니다.'); continue; }
      }
      if (type === 'paragraph' && options.length) {
        result.warnings.push(label + ': 주관식에는 선택지를 쓰지 않아 무시합니다.');
        options = [];
      }
      var required;
      if (/^(o|ㅇ|y|yes|true|예|필수)$/i.test(reqText)) required = true;
      else if (/^(x|n|no|false|아니오|선택)$/i.test(reqText)) required = false;
      else required = type !== 'paragraph';
      result.questions.push({ title: title, type: type, options: options, required: required, maxSelect: null });
    }
    if (!result.questions.length) result.warnings.push('입력할 질문이 없습니다.');
    return result;
  }

  global.readXlsxRows = readXlsxRows;
  global.parseSurveyRows = parseSurveyRows;
})(globalThis);
