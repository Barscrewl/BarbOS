# BarbOS replay results

## Primary ratings: all bots learn, +50 seeded 21 then varies (owner 2026-11-24)

The published lists in public/ come from data/varying: every SMRTBARb bonus configuration's mu and sigma vary from match to match; +50 starts at mu 21, sigma 25/3 and varies too (fixed at 21/1 until 2026-11-24). Bots start from their seed mean (barbos-fixed-v2) with sigma 25/3. Rated **1,884** matches, **2,658** humans.

Chronological prediction on the last 377 rated matches: Brier 0.163 vs 0.250 for constant 50%; mean predicted human win 38.1%, observed 36.9%.

| Bonus | Match rating (mu-sigma) | mu | sigma | Matches | AI wins |
|---:|---:|---:|---:|---:|---:|
| +0 | 16.86 | 25.18 | 8.32 | 1 | 1 |
| +10 | 14.58 | 22.87 | 8.29 | 1 | 0 |
| +15 | 18.67 | 26.96 | 8.29 | 1 | 1 |
| +20 | 15.47 | 23.76 | 8.29 | 1 | 0 |
| +25 | 20.62 | 27.74 | 7.12 | 37 | 24 |
| +30 | 20.95 | 27.82 | 6.87 | 47 | 30 |
| +35 | 26.19 | 32.07 | 5.88 | 132 | 105 |
| +39 | 16.80 | 24.92 | 8.12 | 5 | 3 |
| +40 | 10.82 | 18.26 | 7.44 | 34 | 5 |
| +45 | 16.94 | 24.16 | 7.23 | 30 | 14 |
| +48 | 20.80 | 28.76 | 7.96 | 9 | 8 |
| +50 | 24.26 | 27.46 | 3.20 | 743 | 450 |
| +51 | 16.21 | 24.51 | 8.30 | 1 | 0 |
| +52 | 16.47 | 24.38 | 7.91 | 11 | 5 |
| +53 | 18.53 | 26.66 | 8.12 | 8 | 2 |
| +55 | 25.26 | 29.38 | 4.12 | 303 | 187 |
| +57 | 21.18 | 28.57 | 7.39 | 34 | 12 |
| +58 | 21.61 | 29.49 | 7.88 | 12 | 9 |
| +59 | 18.91 | 27.06 | 8.15 | 6 | 3 |
| +60 | 23.40 | 27.74 | 4.34 | 244 | 130 |
| +62 | 16.38 | 24.42 | 8.04 | 7 | 3 |
| +63 | 15.49 | 23.60 | 8.11 | 11 | 2 |
| +65 | 22.97 | 28.80 | 5.84 | 95 | 56 |
| +68 | 18.08 | 26.31 | 8.23 | 3 | 1 |
| +69 | 16.10 | 24.26 | 8.16 | 4 | 2 |
| +70 | 20.99 | 27.86 | 6.87 | 44 | 24 |
| +73 | 16.48 | 24.79 | 8.31 | 2 | 0 |
| +75 | 20.40 | 27.92 | 7.52 | 22 | 11 |
| +79 | 16.43 | 24.74 | 8.31 | 1 | 0 |
| +80 | 20.75 | 28.54 | 7.79 | 14 | 7 |
| +85 | 14.18 | 22.20 | 8.02 | 10 | 2 |
| +90 | 18.05 | 26.22 | 8.17 | 4 | 2 |
| +100 | 21.00 | 28.78 | 7.79 | 14 | 10 |

## Frozen-seed run (previous primary, now public/fixed_seed)


Cutoff: 2026-09-15T00:00:00-07:00 (Pacific).

Scanned **6,261** .sdfz files. Preserved **2,309** qualifying match entries. Rated **1,860**; excluded **449** pending review or because the result/layout/data is unsuitable.

Rated results: **764 human wins**, **1096 AI wins**. Humans rated: **2,648**.

SMRTBARb +50 is fixed at **mu 21, sigma 1, match rating 20** for each of the eight seats. All rated entities connect to that anchor through the match graph. Human priors are mu 25, sigma 25/3; lobby PvP ratings are preserved as context, not used as BarbOS priors.

## Bonus levels

Every bonus/configuration uses a fixed seed, sigma=1. Non-anchor seeds are provisional training estimates or explicit uncalibrated defaults. Seed sigma is an assigned parameter, not confidence that calibration is accurate.

| Bonus | Match rating (mu-sigma) | mu | sigma | Matches | AI wins |
|---:|---:|---:|---:|---:|---:|
| +0 | 24.00 (fixed) | 25.00 | 1.00 | 1 | 1 |
| +10 | 22.81 (fixed) | 23.81 | 1.00 | 1 | 0 |
| +15 | 24.99 (fixed) | 25.99 | 1.00 | 1 | 1 |
| +25 | 25.86 (fixed) | 26.86 | 1.00 | 37 | 24 |
| +30 | 21.09 (fixed) | 22.09 | 1.00 | 42 | 27 |
| +35 | 27.75 (fixed) | 28.75 | 1.00 | 132 | 105 |
| +40 | 21.51 (fixed) | 22.51 | 1.00 | 34 | 5 |
| +45 | 21.21 (fixed) | 22.21 | 1.00 | 30 | 14 |
| +48 | 22.70 (fixed) | 23.70 | 1.00 | 9 | 8 |
| +50 | 20.00 (fixed) | 21.00 | 1.00 | 743 | 450 |
| +52 | 21.75 (fixed) | 22.75 | 1.00 | 11 | 5 |
| +55 | 27.16 (fixed) | 28.16 | 1.00 | 303 | 187 |
| +57 | 21.34 (fixed) | 22.34 | 1.00 | 34 | 12 |
| +58 | 27.16 (fixed) | 28.16 | 1.00 | 12 | 9 |
| +60 | 24.69 (fixed) | 25.69 | 1.00 | 244 | 130 |
| +62 | 24.41 (fixed) | 25.41 | 1.00 | 7 | 3 |
| +63 | 21.24 (fixed) | 22.24 | 1.00 | 11 | 2 |
| +65 | 27.95 (fixed) | 28.95 | 1.00 | 95 | 56 |
| +68 | 24.74 (fixed) | 25.74 | 1.00 | 3 | 1 |
| +69 | 23.47 (fixed) | 24.47 | 1.00 | 4 | 2 |
| +70 | 22.80 (fixed) | 23.80 | 1.00 | 44 | 24 |
| +75 | 22.55 (fixed) | 23.55 | 1.00 | 22 | 11 |
| +80 | 25.90 (fixed) | 26.90 | 1.00 | 14 | 7 |
| +85 | 22.40 (fixed) | 23.40 | 1.00 | 10 | 2 |
| +90 | 24.00 (fixed) | 25.00 | 1.00 | 4 | 2 |
| +100 | 26.93 (fixed) | 27.93 | 1.00 | 14 | 10 |

## Data limits

194 matches have stop/cheat signals. Signals require review and do not establish wrongdoing. Four damaged gzip replays were recovered as partial match entries and excluded. Four in-period zero-byte files have no readable roster or cache and appear only in scan_manifest.json. No actual admin cheating judgments have been entered.

The owner supplied the shared discussion text after the first run. The primary output now implements human-only persistence and frozen versioned opponent seeds. The initial joint-learning run is preserved under data/calibration_baseline. Public ratings and code are published on GitHub; raw replay data remains local.

This is a custom anchored Plackett-Luce run, not BAR's official rating service or an exact reproduction of its server settings. All bot posteriors are discarded. Provisional non-anchor seeds come from a one-pass joint OpenSkill fit to the first 80% of eligible matches; their fitted latent means are retained and seed sigma set to 1. That preliminary fit uses a tied-seat approximation and is not final statistical calibration. Declared AI versions/profiles are keys, but almost all replays omit both. Unknown versions remain explicitly unknown; binary hashes cannot be recovered. Maps are retained for evaluation, not assigned separate human ratings.

## Automatic flags

| Flag | Matches |
|---|---:|
| nondecisive_or_unknown_winner | 358 |
| no_decisive_winner | 355 |
| stop_or_cheat_signal_requires_review | 194 |
| no_startplaying_packet | 164 |
| shared_human_team_requires_model | 56 |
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

Seeds were calibrated on 630 earlier eligible matches; 1211 later matches were predicted before their human rating updates.

Mean predicted human win probability: 52.1%; observed human wins: 38.8%. Brier score: 0.282, versus 0.250 for constant 50% predictions (lower is better).

5 heldout matches used at least one uncalibrated default seed. Detailed evaluation by map, configuration, team size and probability bin is in data/prediction_evaluation.json.

**These seeds are provisional and not ready for production rollout.** The forward results do not support treating the predicted win probabilities as calibrated. Full-dataset ratings include in-sample calibration games; only the later evaluation subset is held out from seed fitting.

See README.md for review fields and rerun commands.
