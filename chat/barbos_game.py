"""State of the newest game in BAR's infolog + its BarbOS chat lines, as one JSON object (~0.3 s). Read-only; used by barbos_post.ps1.
usage: barbos_game.py [--data <BAR data folder>] [--ratings <file>] ...   (several --ratings: the newest usable file wins)
"""
import argparse, datetime as dt, glob, json, os, re
ap = argparse.ArgumentParser()
ap.add_argument('--data', default=os.path.join(os.environ['LOCALAPPDATA'], 'Programs', 'Beyond-All-Reason', 'data'))
ap.add_argument('--ratings', action='append', default=[])
ap.add_argument('--skip', default=r'^(\[[^\]]*\])?barscrewl')       # the host's own accounts; barbos_post.ps1 passes the names in host_names.txt
a = ap.parse_args()
out = dict(found=False, map='', demo='', load_start_utc='', loaded=False, loaded_utc='', ended=False, ai=False,
           players=[], skipped=[], unrated=[], lines=[], ratings='')

def secs(line):
    m = re.match(r'\[t=(\d+):(\d+):(\d+(?:\.\d+)?)\]', line)
    return int(m[1]) * 3600 + int(m[2]) * 60 + float(m[3]) if m else None

def load_ratings(p):
    """-> (stamp, {lower name: record}); reads both layouts (varying: names = list; public: entity_type, name, names = text)."""
    d = json.load(open(p, encoding='utf-8-sig'))
    idx = {}
    for r in d['ratings']:
        if r.get('key', '').startswith('ai:') or r.get('entity_type', 'human') != 'human': continue
        ns = r['names'] if isinstance(r['names'], list) else [r.get('name', '')] + re.split(r'\s*[,;|]\s*', r['names'] or '')
        for n in ns:
            k = n.lower()
            if k and (k not in idx or r['games'] > idx[k]['games']): idx[k] = r
    if len(idx) < 100: raise ValueError('too few ratings')
    return os.path.getmtime(p), idx

with open(os.path.join(a.data, 'infolog.txt'), encoding='utf8', errors='replace') as f: L = f.read().splitlines()
start = max((i for i, l in enumerate(L) if '] using map "' in l), default=None)
if start is not None:
    sec = L[start:]
    out['found'] = True
    out['map'] = re.search(r'using map "([^"]+)"', sec[0])[1]
    t_rec = t_load = None
    ids, cur = {}, None
    ai = []
    for l in sec:
        m = re.search(r'recording demo to "demos/([^"]+)"', l)
        if m: out['demo'] = m[1]; t_rec = secs(l); continue
        if '[Game::~CGame][1]' in l or 'WriteDemoFile] writing client-demo' in l: out['ended'] = True; break
        m = re.search(r'\] Connection attempt from (.+)$', l)
        if m:
            cur = m[1].strip()
            if t_load is None: t_load = secs(l)     # the first network traffic is read only once our own loading is over
            continue
        m = re.search(r'-> Connection established \(given id (\d+)\)', l)
        if m and cur: ids.setdefault(cur, int(m[1])); cur = None; continue
        m = re.search(r'\] \[Game::ClientReadNet\].*took over control of team (\d+)', l) or re.search(r'\] .*skirmish AI .*took over control of team (\d+)', l, re.I)
        if m: ai.append(int(m[1]))
    m = re.match(r'(\d{4}-\d\d-\d\d_\d\d-\d\d-\d\d)', out['demo'])
    if m:
        t0 = dt.datetime.strptime(m[1], '%Y-%m-%d_%H-%M-%S')
        out['load_start_utc'] = t0.isoformat() + 'Z'
        if t_load is not None and t_rec is not None: out['loaded_utc'] = (t0 + dt.timedelta(seconds=round(t_load - t_rec))).isoformat() + 'Z'
    out['loaded'] = t_load is not None
    out['ai'] = bool(ai)
    first_ai = min(ai) if ai else 8                 # humans hold the ids below the first AI team, spectators the ids above
    out['players'] = [n for n, i in sorted(ids.items(), key=lambda x: x[1]) if i < first_ai]

best = None
for p in a.ratings:
    try:
        c = load_ratings(p)
        if best is None or c[0] > best[0]: best = (*c, p)
    except Exception: pass
if best:
    idx = best[1]
    out['ratings'] = f"{best[2]} ({dt.datetime.fromtimestamp(best[0]):%Y-%m-%d %H:%M})"
    untag = lambda s: re.sub(r'^\[[^\]]*\]', '', s.lower())
    def find(n):
        r = idx.get(n.lower())
        if r: return r
        h = {id(v): v for k, v in idx.items() if untag(k) == untag(n)}
        return next(iter(h.values())) if len(h) == 1 else None
    rows = []
    for n in out['players']:
        if re.search(a.skip, n, re.I): out['skipped'].append(n); continue
        r = find(n)
        if r and r['games'] > 0: rows.append((r['match_rating'], f"{n}: BarbOS {r['match_rating']:.1f} ({r['wins']}-{r['losses']})"))
        else: out['unrated'].append(n)
    out['lines'] = [t for _, t in sorted(rows, key=lambda x: -x[0])]
print(json.dumps(out))
