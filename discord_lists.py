"""Write two Discord-ready lists, rewritten on every sync by sync/barbos_sync.ps1 (writer), after the rerate:

  barbos_map_winrates.txt - every map with a rated game, ranked by SMRTBARb winrate high to low,
                            with the barbs' W-L and total rated games.
  barbos_top35.txt        - top 35 humans by BarbOS OS (match rating mu - sigma) who have at least
                            MIN_GAMES rated games and a rated game in the last ACTIVE_DAYS days, with
                            the barb bonuses that have MIN_BARB_GAMES+ rated games placed by OS
                            (they take no human spot).

Only rated games count: data/rating_history.json holds exactly the games the rerate used, so the
build range, nukes-disabled, admin and other exclusions are already applied. Each file is split into
parts of under DISCORD_LIMIT characters, each part a ``` code block. Both files are local only (gitignored).
"""
import csv
import json
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
MIN_GAMES = 25
MIN_BARB_GAMES = 25
ACTIVE_DAYS = 30
TOP = 35
DISCORD_LIMIT = 1900  # Discord allows 2000 per message; keep room for the fences


def write(path: Path, text: str) -> None:
    tmp = path.with_suffix(".tmp")
    tmp.write_text(text, encoding="utf8")
    tmp.replace(path)


def parts(title: str, header: str, rows: list[str]) -> str:
    """Split rows into code blocks under DISCORD_LIMIT chars; title in the first block, header in each."""
    blocks, cur = [], [title, header]
    for row in rows:
        if len("\n".join(cur + [row])) + 8 > DISCORD_LIMIT:
            blocks.append(cur)
            cur = [header]
        cur.append(row)
    blocks.append(cur)
    out = []
    for i, b in enumerate(blocks, 1):
        if len(blocks) > 1:
            out.append(f"Part {i} of {len(blocks)}")
        out.append("```\n" + "\n".join(b) + "\n```")
        out.append("")
    return "\n".join(out)


def main() -> None:
    history = json.loads((DATA / "rating_history.json").read_text(encoding="utf8"))["matches"]
    last = max(m["started_at_utc"] for m in history)
    last_pt = datetime.fromisoformat(last).astimezone(ZoneInfo("America/Los_Angeles"))
    thru = f"thru {last_pt:%Y-%m-%d %H:%M} PT"

    # ---- maps ----
    maps = defaultdict(lambda: [0, 0])
    for m in history:
        maps[m["map"]][0 if m["result"] == "ai_win" else 1] += 1
    ranked = sorted(maps.items(), key=lambda kv: (-kv[1][0] / sum(kv[1]), -sum(kv[1]), kv[0]))
    w = max(len(k) for k in maps)
    header = f"{'#':>3}  {'Map':<{w}} {'G':>4} {'Barb W-L':>9} {'Barb%':>6}"
    rows = [f"{i:>3}  {name:<{w}} {wl[0] + wl[1]:>4} {f'{wl[0]}-{wl[1]}':>9} {100 * wl[0] / (wl[0] + wl[1]):5.1f}%"
            for i, (name, wl) in enumerate(ranked, 1)]
    title = f"SMRTBARb winrate by map, all {len(ranked)} maps, {len(history)} rated games ({thru})"
    write(ROOT / "barbos_map_winrates.txt", parts(title, header, rows))

    # ---- top 35 ----
    cutoff = (datetime.now(timezone.utc) - timedelta(days=ACTIVE_DAYS)).isoformat()
    active = {r["key"] for m in history if m["started_at_utc"] >= cutoff for r in m["ratings"]}
    table = list(csv.DictReader((ROOT / "public" / "ratings.csv").open(encoding="utf-8-sig")))
    for r in table:
        r["os"], r["g"] = float(r["match_rating"]), int(r["games"])
    humans = sorted((r for r in table if r["entity_type"] == "human" and r["g"] >= MIN_GAMES
                     and f"human:{r['account_id']}" in active), key=lambda r: -r["os"])[:TOP]
    barbs = [r for r in table if r["entity_type"] != "human" and r["g"] >= MIN_BARB_GAMES]
    header = f"{'#':>3}  {'Player':<22} {'OS':>6} {'G':>4} {'W-L':>8}"
    rows, n = [], 0
    for r in sorted(humans + barbs, key=lambda r: -r["os"]):
        barb = r["entity_type"] != "human"
        if not barb:
            n += 1
        name = (r["name"] + " (barb)") if barb else r["name"]
        rows.append(f"{'--' if barb else n:>3}  {name[:22]:<22} {r['os']:6.2f} {r['g']:>4} {r['wins'] + '-' + r['losses']:>8}")
    title = (f"BarbOS top {TOP} humans by OS ({MIN_GAMES}+ rated games, rated game in last {ACTIVE_DAYS} days)"
             f" + barbs with {MIN_BARB_GAMES}+ games ({thru})")
    write(ROOT / "barbos_top35.txt", parts(title, header, rows))
    print(f"discord lists: {len(ranked)} maps, {len(humans)} humans + {len(barbs)} barbs")


if __name__ == "__main__":
    main()
