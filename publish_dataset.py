"""Write the public copy data/matches.json.gz: the local data/matches.json with every
match's `chat` field removed, file paths cut to the file name and computer names replaced
by "pc" (the writer) or "laptop" (a feeder). Deterministic gzip (mtime 0), so unchanged data
gives the same bytes. Refuses to write if any chat or path survives."""
import gzip, json, pathlib, re
import barbos
ROOT = pathlib.Path(__file__).resolve().parent


def scrub(d):
    """Remove folder paths and computer names, in place. The local data keeps them."""
    d['metadata'].pop('source_directory', None)
    for x in d['metadata'].get('merges', []):
        if isinstance(x.get('files'), list): x['files'] = len(x['files'])
        if not x['label'].startswith('sync-'): x['label'] = 'manual-' + x['at'][:10]  # old hand merges were named after a computer
    for m in d['matches']:
        for s in m['sources']:
            for k in ('path', 'cache_path'):
                if s.get(k): s[k] = pathlib.PureWindowsPath(s[k]).name
            s['machine'] = 'pc' if s.get('machine', barbos.MACHINE) == barbos.MACHINE else 'laptop'


def main():
    d = json.loads((ROOT / 'data' / 'matches.json').read_text(encoding='utf8'))
    for m in d['matches']: m.pop('chat', None)
    scrub(d)
    d['metadata']['published_copy'] = 'chat field, folder paths and computer names removed for the public repository; full local copy keeps it'
    text = json.dumps(d, ensure_ascii=False, separators=(',', ':'))
    # review_signals keep their stop-vote lines (kind "chat"), as in every earlier public copy; only the chat field goes.
    assert '"chat":' not in text, 'chat field survived'
    assert not re.search(r'"[A-Za-z]:\\\\', text), 'a folder path survived'
    out = ROOT / 'data' / 'matches.json.gz'; tmp = out.with_name(out.name + '.tmp')
    with open(tmp, 'wb') as raw, gzip.GzipFile(fileobj=raw, mode='wb', mtime=0, filename='') as f: f.write(text.encode('utf8'))
    tmp.replace(out)
    print(f'published {len(d["matches"])} matches without chat -> {out.name} ({out.stat().st_size:,} bytes)')


if __name__ == '__main__': main()
