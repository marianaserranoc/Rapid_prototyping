// xlsx-lite: reads the first sheet of an .xlsx file, or a .csv file, into rows of objects — in the browser,
// with no third-party library (the common npm "xlsx" 0.18.5 has known vulnerabilities). Uses the browser's
// built-in DecompressionStream to unzip. Handles shared strings, inline strings, numbers, booleans, and
// Excel date/time serials. Column names may be French or English (see HEADERS). R13.
(function () {
  const HEADERS = {
    date: ['date', 'jour', 'day'], time: ['time', 'heure', 'hour', 'start', 'début', 'debut'],
    class_type: ['class', 'cours', 'class_type', 'nom du cours', 'class name', 'titre', 'title'],
    category: ['category', 'catégorie', 'categorie', 'type'], coach: ['coach', 'instructor', 'prof', 'professeur', 'instructeur'],
    price: ['price', 'prix', 'price (mad)', 'prix (mad)', 'mad'], seats: ['seats', 'places', 'spots', 'nombre de places'],
    duration: ['duration', 'durée', 'duree', 'durée (min)', 'duration (min)', 'min'],
    show_on_map: ['show_on_map', 'show on map', 'carte', 'sur la carte', 'map', 'visible']
  };
  const CAT_SYNONYMS = { reformer: 'reformer', 'reformer pilates': 'reformer', pilates: 'pilates', 'mat pilates': 'pilates',
    yoga: 'yoga', vinyasa: 'yoga', yin: 'yoga', barre: 'barre', boxing: 'boxing', boxe: 'boxing', kickboxing: 'boxing',
    hyrox: 'hyrox', functional: 'hyrox', fonctionnel: 'hyrox', crossfit: 'hyrox', dance: 'dance', danse: 'dance', other: 'other', autre: 'other' };

  const norm = s => String(s ?? '').trim().toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '');
  function headerKey(h) {
    const n = norm(h);
    for (const [k, alts] of Object.entries(HEADERS)) if (alts.some(a => norm(a) === n)) return k;
    return null;
  }
  const pad = n => String(n).padStart(2, '0');
  // Excel serial (1900 system): day 25569 = 1970-01-01
  function serialToDate(v) { const d = new Date(Math.round((v - 25569) * 864e5)); return `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`; }
  function serialToTime(v) { const m = Math.round((v % 1) * 1440); return `${pad(Math.floor(m / 60) % 24)}:${pad(m % 60)}`; }
  function cleanDate(v) {
    if (typeof v === 'number') return serialToDate(v);
    const s = String(v ?? '').trim(); let m;
    if ((m = s.match(/^(\d{4})-(\d{1,2})-(\d{1,2})/))) return `${m[1]}-${pad(m[2])}-${pad(m[3])}`;
    if ((m = s.match(/^(\d{1,2})[\/.\-](\d{1,2})[\/.\-](\d{2,4})$/))) {          // dd/mm/yyyy (Morocco, France)
      const y = m[3].length === 2 ? '20' + m[3] : m[3]; return `${y}-${pad(m[2])}-${pad(m[1])}`;
    }
    return s;
  }
  function cleanTime(v) {
    if (typeof v === 'number') return serialToTime(v);
    const s = String(v ?? '').trim().toLowerCase().replace('h', ':'); const m = s.match(/^(\d{1,2})(?::(\d{2}))?$/);
    return m ? `${pad(m[1])}:${m[2] ?? '00'}` : s;
  }
  function cleanRow(raw) {
    const r = {};
    for (const [k, v] of Object.entries(raw)) { const key = headerKey(k); if (key) r[key] = v; }
    const cat = norm(r.category);
    return {
      date: cleanDate(r.date), time: cleanTime(r.time), class_type: String(r.class_type ?? '').trim(),
      category: CAT_SYNONYMS[cat] ?? (cat || 'other'), coach: String(r.coach ?? '').trim(),
      price: String(r.price ?? '').replace(/[^\d.,]/g, '').replace(',', '.'), seats: String(r.seats ?? '').trim(),
      duration: String(r.duration ?? '').replace(/[^\d]/g, ''), show_on_map: String(r.show_on_map ?? 'yes').trim()
    };
  }

  // ---- zip reading (central directory) ----
  async function unzip(buf) {
    const dv = new DataView(buf), u8 = new Uint8Array(buf), files = {};
    let eocd = -1;
    for (let i = buf.byteLength - 22; i >= Math.max(0, buf.byteLength - 66000); i--) if (dv.getUint32(i, true) === 0x06054b50) { eocd = i; break; }
    if (eocd < 0) throw new Error('not_xlsx');
    let p = dv.getUint32(eocd + 16, true); const n = dv.getUint16(eocd + 10, true);
    for (let k = 0; k < n; k++) {
      const method = dv.getUint16(p + 10, true), csize = dv.getUint32(p + 20, true);
      const nlen = dv.getUint16(p + 28, true), xlen = dv.getUint16(p + 30, true), clen = dv.getUint16(p + 32, true);
      const lho = dv.getUint32(p + 42, true), name = new TextDecoder().decode(u8.subarray(p + 46, p + 46 + nlen));
      const start = lho + 30 + dv.getUint16(lho + 26, true) + dv.getUint16(lho + 28, true);
      files[name] = { method, data: u8.subarray(start, start + csize) };
      p += 46 + nlen + xlen + clen;
    }
    return files;
  }
  async function readEntry(f) {
    if (!f) return null;
    if (f.method === 0) return new TextDecoder().decode(f.data);
    const stream = new Blob([f.data]).stream().pipeThrough(new DecompressionStream('deflate-raw'));
    return await new Response(stream).text();
  }
  const colIndex = ref => { let n = 0; for (const ch of ref.replace(/\d+/g, '')) n = n * 26 + ch.charCodeAt(0) - 64; return n - 1; };

  async function readXlsx(buf) {
    const files = await unzip(buf), parser = new DOMParser();
    const shared = [];
    const ss = await readEntry(files['xl/sharedStrings.xml']);
    if (ss) parser.parseFromString(ss, 'application/xml').querySelectorAll('si').forEach(si =>
      shared.push([...si.getElementsByTagName('t')].map(x => x.textContent).join('')));
    const sheetName = Object.keys(files).filter(k => /^xl\/worksheets\/sheet\d+\.xml$/.test(k)).sort()[0];
    const xml = parser.parseFromString(await readEntry(files[sheetName]), 'application/xml');
    const grid = [];
    xml.querySelectorAll('sheetData > row').forEach(row => {
      const cells = [];
      row.querySelectorAll('c').forEach(c => {
        const type = c.getAttribute('t'), v = c.querySelector('v')?.textContent;
        let val;
        if (type === 's') val = shared[+v];
        else if (type === 'inlineStr') val = [...c.getElementsByTagName('t')].map(x => x.textContent).join('');
        else if (type === 'b') val = v === '1' ? 'yes' : 'no';
        else if (type === 'str') val = v;
        else val = v === undefined ? '' : Number(v);
        cells[colIndex(c.getAttribute('r'))] = val;
      });
      grid.push(cells);
    });
    return grid;
  }
  function readCsv(text) {
    const sep = (text.split('\n')[0].match(/;/g) || []).length > (text.split('\n')[0].match(/,/g) || []).length ? ';' : ',';
    const rows = []; let row = [], cur = '', q = false;
    for (let i = 0; i < text.length; i++) {
      const ch = text[i];
      if (q) { if (ch === '"' && text[i + 1] === '"') { cur += '"'; i++; } else if (ch === '"') q = false; else cur += ch; }
      else if (ch === '"') q = true; else if (ch === sep) { row.push(cur); cur = ''; }
      else if (ch === '\n' || ch === '\r') { if (ch === '\r' && text[i + 1] === '\n') i++; row.push(cur); rows.push(row); row = []; cur = ''; }
      else cur += ch;
    }
    if (cur || row.length) { row.push(cur); rows.push(row); }
    return rows;
  }

  // Public: File → { rows: [cleaned row objects], unknownColumns: [...] }
  window.readSchedule = async function (file) {
    const isCsv = /\.csv$/i.test(file.name) || file.type === 'text/csv';
    const grid = isCsv ? readCsv(await file.text()) : await readXlsx(await file.arrayBuffer());
    const nonEmpty = grid.filter(r => r && r.some(v => String(v ?? '').trim() !== ''));
    const hi = nonEmpty.findIndex(r => r.filter(h => headerKey(h)).length >= 3);   // first row that looks like headers
    if (hi < 0) throw new Error('no_headers');
    const headers = nonEmpty[hi];
    const rows = nonEmpty.slice(hi + 1).map(r => { const o = {}; headers.forEach((h, i) => { if (h !== undefined) o[h] = r[i]; }); return cleanRow(o); });
    return { rows, unknownColumns: headers.filter(h => h && !headerKey(h)) };
  };
})();
