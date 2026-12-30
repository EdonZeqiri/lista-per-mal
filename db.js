// Lidhja me Supabase: lexon çdo 5 sekonda dhe menjëherë pas çdo ndryshimi.
window.listaDb = (({ url, key }) => {
  if (!url || !key) return null;
  const base = url.replace(/\/+$/, '') + '/rest/v1/lista_';
  const subs = [];
  let writes = 0;

  async function call(path, opt = {}) {
    const headers = { apikey: key, 'Content-Type': 'application/json', Prefer: opt.prefer || '' };
    if (key.startsWith('eyJ')) headers.Authorization = 'Bearer ' + key;
    const r = await fetch(base + path, { method: opt.method || 'GET', headers, body: opt.body && JSON.stringify(opt.body), cache: 'no-store' });
    if (!r.ok) throw new Error(r.status + ' ' + (await r.text()));
    const t = await r.text();
    return t ? JSON.parse(t) : null;
  }

  async function pull(s) {
    const w = writes;
    try {
      const rows = await call(s.table + '?select=*');
      if (w !== writes) return; // u nis para një ndryshimi, lexohet prapë pas tij
      const sig = JSON.stringify(rows);
      if (sig === s.sig) return;
      s.sig = sig;
      s.ok({ docs: rows.map(d => ({ id: d.id, data: () => d })) });
    } catch (e) { if (s.sig === undefined) s.bad(e); }
  }
  const pullAll = () => Promise.all(subs.map(pull));

  async function write(path, opt) {
    writes++;
    try { return await call(path, opt); } finally { writes++; await pullAll(); }
  }

  setInterval(() => { if (!document.hidden) pullAll(); }, 5000);
  document.addEventListener('visibilitychange', () => { if (!document.hidden) pullAll(); });

  return {
    collection: table => ({ onSnapshot(ok, bad) { const s = { table, ok, bad }; subs.push(s); pull(s); } }),
    doc(p) {
      const [table, id] = p.split('/'), row = table + '?id=eq.' + encodeURIComponent(id);
      return {
        set: d => write(table, { method: 'POST', prefer: 'resolution=merge-duplicates,return=minimal', body: { ...d, id } }),
        async update(d) {
          const r = await write(row, { method: 'PATCH', prefer: 'return=representation', body: d });
          if (!r?.length) throw new Error('Rreshti nuk ekziston më');
        },
        delete: () => write(row, { method: 'DELETE', prefer: 'return=minimal' }),
      };
    },
  };
})(window.LISTA || {});
