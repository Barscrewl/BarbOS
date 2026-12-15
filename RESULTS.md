# BarbOS replay results

## Primary ratings: all bots learn, +50 seeded 21 then varies (owner 2026-11-24)

The published lists in public/ come from data/varying: every SMRTBARb bonus configuration's mu and sigma vary from match to match; +50 starts at mu 21, sigma 25/3 and varies too (fixed at 21/1 until 2026-11-24). Bots start from their seed mean (barbos-fixed-v2) with sigma 25/3. Rated **1,668** matches, **2,401** humans.

Chronological prediction on the last 334 rated matches: Brier 0.181 vs 0.250 for constant 50%; mean predicted human win 36.2%, observed 37.7%.

| Bonus | Match rating (mu-sigma) | mu | sigma | Matches | AI wins |
|---:|---:|---:|---:|---:|---:|
| +0 | 16.86 | 25.18 | 8.32 | 1 | 1 |
| +10 | 14.58 | 22.87 | 8.29 | 1 | 0 |
| +15 | 18.68 | 26.97 | 8.29 | 1 | 1 |
| +20 | 15.46 | 23.75 | 8.29 | 1 | 0 |
| +25 | 20.62 | 27.75 | 7.12 | 37 | 24 |
| +30 | 17.90 | 25.15 | 7.25 | 32 | 18 |
| +35 | 22.98 | 29.12 | 6.15 | 95 | 70 |
| +39 | 16.79 | 24.91 | 8.12 | 5 | 3 |
| +40 | 12.97 | 20.57 | 7.60 | 26 | 5 |
| +45 | 16.12 | 23.38 | 7.26 | 29 | 13 |
| +48 | 14.45 | 22.73 | 8.28 | 1 | 0 |
| +50 | 25.25 | 28.53 | 3.28 | 660 | 389 |
| +51 | 16.20 | 24.50 | 8.30 | 1 | 0 |
| +52 | 15.47 | 23.42 | 7.95 | 10 | 4 |
| +53 | 18.52 | 26.64 | 8.12 | 8 | 2 |
| +55 | 23.37 | 27.63 | 4.26 | 277 | 169 |
| +57 | 20.57 | 28.04 | 7.46 | 32 | 11 |
| +58 | 21.96 | 29.93 | 7.96 | 10 | 8 |
| +59 | 18.91 | 27.06 | 8.15 | 6 | 3 |
| +60 | 22.95 | 27.41 | 4.46 | 228 | 121 |
| +62 | 16.37 | 24.41 | 8.03 | 7 | 3 |
| +63 | 13.47 | 21.59 | 8.12 | 9 | 1 |
| +65 | 22.69 | 28.62 | 5.93 | 90 | 54 |
| +68 | 18.25 | 26.50 | 8.25 | 2 | 1 |
| +69 | 16.10 | 24.26 | 8.16 | 4 | 2 |
| +70 | 20.38 | 27.39 | 7.01 | 39 | 22 |
| +75 | 20.40 | 27.91 | 7.52 | 22 | 11 |
| +79 | 16.43 | 24.74 | 8.31 | 1 | 0 |
| +80 | 18.86 | 26.67 | 7.81 | 12 | 6 |
| +85 | 14.21 | 22.22 | 8.02 | 9 | 2 |
| +90 | 18.09 | 26.26 | 8.17 | 4 | 2 |
| +100 | 20.61 | 28.33 | 7.72 | 15 | 10 |

## Frozen-seed run (previous primary, now public/fixed_seed)


Cutoff: 2026-09-15T00:00:00-07:00 (Pacific).

Scanned **5,992** .sdfz files. Preserved **2,044** qualifying match entries. Rated **1,646**; excluded **398** pending review or because the result/layout/data is unsuitable.

Rated results: **703 human wins**, **943 AI wins**. Humans rated: **2,390**.

SMRTBARb +50 is fixed at **mu 21, sigma 1, match rating 20** for each of the eight seats. All rated entities connect to that anchor through the match graph. Human priors are mu 25, sigma 25/3; lobby PvP ratings are preserved as context, not used as BarbOS priors.

## Bonus levels

Every bonus/configuration uses a fixed seed, sigma=1. Non-anchor seeds are provisional training estimates or explicit uncalibrated defaults. Seed sigma is an assigned parameter, not confidence that calibration is accurate.

| Bonus | Match rating (mu-sigma) | mu | sigma | Matches | AI wins |
|---:|---:|---:|---:|---:|---:|
| +0 | 24.00 (fixed) | 25.00 | 1.00 | 1 | 1 |
| +10 | 22.81 (fixed) | 23.81 | 1.00 | 1 | 0 |
| +15 | 24.99 (fixed) | 25.99 | 1.00 | 1 | 1 |
| +25 | 25.86 (fixed) | 26.86 | 1.00 | 37 | 24 |
| +30 | 21.09 (fixed) | 22.09 | 1.00 | 27 | 15 |
| +35 | 27.75 (fixed) | 28.75 | 1.00 | 95 | 70 |
| +40 | 21.51 (fixed) | 22.51 | 1.00 | 26 | 5 |
| +45 | 21.21 (fixed) | 22.21 | 1.00 | 29 | 13 |
| +48 | 22.70 (fixed) | 23.70 | 1.00 | 1 | 0 |
| +50 | 20.00 (fixed) | 21.00 | 1.00 | 660 | 389 |
| +52 | 21.75 (fixed) | 22.75 | 1.00 | 10 | 4 |
| +55 | 27.16 (fixed) | 28.16 | 1.00 | 277 | 169 |
| +57 | 21.34 (fixed) | 22.34 | 1.00 | 32 | 11 |
| +58 | 27.16 (fixed) | 28.16 | 1.00 | 10 | 8 |
| +60 | 24.69 (fixed) | 25.69 | 1.00 | 228 | 121 |
| +62 | 24.41 (fixed) | 25.41 | 1.00 | 7 | 3 |
| +63 | 21.24 (fixed) | 22.24 | 1.00 | 9 | 1 |
| +65 | 27.95 (fixed) | 28.95 | 1.00 | 90 | 54 |
| +68 | 24.74 (fixed) | 25.74 | 1.00 | 2 | 1 |
| +69 | 23.47 (fixed) | 24.47 | 1.00 | 4 | 2 |
| +70 | 22.80 (fixed) | 23.80 | 1.00 | 39 | 22 |
| +75 | 22.55 (fixed) | 23.55 | 1.00 | 22 | 11 |
| +80 | 25.90 (fixed) | 26.90 | 1.00 | 12 | 6 |
| +85 | 22.40 (fixed) | 23.40 | 1.00 | 9 | 2 |
| +90 | 24.00 (fixed) | 25.00 | 1.00 | 4 | 2 |
| +100 | 26.93 (fixed) | 27.93 | 1.00 | 15 | 10 |

## Data limits

169 matches have stop/cheat signals. Signals require review and do not establish wrongdoing. Four damaged gzip replays were recovered as partial match entries and excluded. Four in-period zero-byte files have no readable roster or cache and appear only in scan_manifest.json. No actual admin cheating judgments have been entered.

The owner supplied the shared discussion text after the first run. The primary output now implements human-only persistence and frozen versioned opponent seeds. The initial joint-learning run is preserved under data/calibration_baseline. Public ratings and code are published on GitHub; raw replay data remains local.

This is a custom anchored Plackett-Luce run, not BAR's official rating service or an exact reproduction of its server settings. All bot posteriors are discarded. Provisional non-anchor seeds come from a one-pass joint OpenSkill fit to the first 80% of eligible matches; their fitted latent means are retained and seed sigma set to 1. That preliminary fit uses a tied-seat approximation and is not final statistical calibration. Declared AI versions/profiles are keys, but almost all replays omit both. Unknown versions remain explicitly unknown; binary hashes cannot be recovered. Maps are retained for evaluation, not assigned separate human ratings.

## Automatic flags

| Flag | Matches |
|---|---:|
| nondecisive_or_unknown_winner | 319 |
| no_decisive_winner | 316 |
| stop_or_cheat_signal_requires_review | 169 |
| no_startplaying_packet | 143 |
| shared_human_team_requires_model | 42 |
| additional_ai_participants | 8 |
| human_handicap_requires_model | 8 |
| unsupported_team_layout | 7 |
| compression_integrity_error | 4 |
| duplicate_recording_outcome_disagreement | 3 |
| truncated_demo_stream | 2 |
| invalid_chunk_length | 1 |
| truncated_chunk_header | 1 |

Counts overlap: a match may have several flags.

## Forward evaluation

Seeds were calibrated on 630 earlier eligible matches; 995 later matches were predicted before their human rating updates.

Mean predicted human win probability: 53.7%; observed human wins: 40.7%. Brier score: 0.288, versus 0.250 for constant 50% predictions (lower is better).

5 heldout matches used at least one uncalibrated default seed. Detailed evaluation by map, configuration, team size and probability bin is in data/prediction_evaluation.json.

**These seeds are provisional and not ready for production rollout.** The forward results do not support treating the predicted win probabilities as calibrated. Full-dataset ratings include in-sample calibration games; only the later evaluation subset is held out from seed fitting.

See README.md for review fields and rerun commands.
