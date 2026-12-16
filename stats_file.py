"""Write barbos_stats.txt: how many human players BarbOS ranks and how many games it holds.

Run by sync/barbos_sync.ps1 (writer) on every run, after the rerate. Reads data/ratings.json and
data/matches.json; writes barbos_stats.txt next to this file (local only, gitignored).
"""
import json
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "barbos_stats.txt"


def main() -> None:
    ratings = json.loads((DATA / "ratings.json").read_text(encoding="utf8"))
    meta = ratings["metadata"]
    humans = [r for r in ratings["ratings"] if str(r["key"]).startswith("human:") and int(r.get("games") or 0) >= 1]
    matches = json.loads((DATA / "matches.json").read_text(encoding="utf8"))["matches"]
    last = max((m.get("started_at_local") or "" for m in matches), default="")
    lines = [
        f"BarbOS stats - updated {datetime.now():%Y-%m-%d %H:%M} PT",
        "",
        f"Human players ranked (1+ rated game): {len(humans)}",
        f"Total games recorded:                 {len(matches)}",
        f"  rated:                              {meta.get('matches_rated')}",
        f"  excluded (unknown end, stop, etc.): {meta.get('matches_excluded')}",
        f"Latest game started:                  {last[:16].replace('T', ' ')} PT",
        f"Ratings generated:                    {str(meta.get('generated_at', ''))[:16].replace('T', ' ')} PT",
    ]
    tmp = OUT.with_suffix(".tmp")
    tmp.write_text("\n".join(lines) + "\n", encoding="utf8")
    tmp.replace(OUT)
    print(f"stats: {len(humans)} humans ranked, {len(matches)} games")


if __name__ == "__main__":
    main()
