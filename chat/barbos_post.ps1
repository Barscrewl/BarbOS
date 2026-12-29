param(
    [switch]$Now,                    # post in the game that is running
    [string]$AskedAt = '',           # WHEN THE OWNER ASKED (their message's time: '2026-12-29T01:52:00Z' or local '5:52 PM'). A game that finished loading after it counts as "the next game"
    [switch]$DryRun,                 # wait, read and build the lines, but never touch BAR (no focus, keys, clicks or clipboard)
    [switch]$Force,                  # post again in a game that already got the lines
    [switch]$Status, [switch]$Stop,
    [string]$Header = 'BarbOS ratings, best first: rating (wins-losses)',
    [double]$MaxHours = 6,           # an armed post gives up after this long
    [string]$TestData = '',          # test: another "data" folder (infolog.txt, demos\); forces -DryRun unless it brings its own stand-in senders in ctl\
    [string]$Worker = ''             # internal: run id of the hidden worker
)
# BarbOS ratings of the current / next game into EVERYONE chat, one command (owner 2026-12-28: finding data and scripts took longer than the game load).
#   barbos_post.ps1 -AskedAt '<time>'   next game: posts in the game that loaded after that time, else arms itself and posts when the next one has loaded
#   barbos_post.ps1 -Now                posts in the running game
# Returns in under 45 s: DONE / FAILED / ARMED. The work runs in a hidden worker outside the caller's Windows job, so an armed post survives the caller.
# Without -AskedAt a game that loaded in the last 3 minutes counts.
# Sends with bar-control\bar_say.ps1 -Channel everyone, one call per line: it reads the chat box's target from an OBS frame before every paste, takes the shared
# input locks and yields to !ev and map rotation (BAR_PRIO 3). The header must come back in the infolog as an everyone line before any rating is pasted.
# Files in lobby-watch\barbos-post\: post.log, <run>.log, <run>.jpg (OBS frame after the send), posted.txt (games done), ratings.json (download). Stop file: lobby-watch\BARBOS_POST_STOP
$ErrorActionPreference = 'Stop'
$bar = "$env:USERPROFILE\BAR"; $ctl = "$bar\scripts\bar-control"; $lw = "$bar\lobby-watch"; $dir = "$lw\barbos-post"
$stopFile = "$lw\BARBOS_POST_STOP"; $pidFile = "$lw\barbos_post.pid"; $postedFile = "$dir\posted.txt"
if ($TestData) { if (Test-Path "$TestData\ctl") { $ctl = "$TestData\ctl" } else { $DryRun = $true }; $stopFile = "$TestData\STOP"; $pidFile = "$TestData\worker.pid"; $postedFile = "$TestData\posted.txt"; $dir = $TestData }
$data = if ($TestData) { $TestData } else { "$env:LOCALAPPDATA\Programs\Beyond-All-Reason\data" }
New-Item -ItemType Directory -Force $dir | Out-Null
$iso = [Globalization.CultureInfo]::InvariantCulture
function Get-Worker { try { $w = [int](Get-Content $pidFile -ErrorAction Stop | Select-Object -First 1); $p = Get-CimInstance Win32_Process -Filter "ProcessId=$w"; if ($p -and $p.CommandLine -match 'barbos_post\.ps1') { $w } } catch { } }
function Newest-Log { Get-ChildItem $dir -Filter 'run-*.log' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1 }

if ($Status) { $w = Get-Worker; if ($w) { "BarbOS post: worker running (pid $w)" } else { 'BarbOS post: nothing armed' }; $n = Newest-Log; if ($n) { Get-Content $n.FullName -Encoding UTF8 -Tail 8 }; return }
if ($Stop) {
    $w = Get-Worker; if (-not $w) { 'BarbOS post: nothing armed'; return }
    New-Item -ItemType File -Force $stopFile | Out-Null
    for ($i = 0; $i -lt 24 -and (Get-Worker); $i++) { Start-Sleep -Milliseconds 250 }
    if (Get-Worker) { "BarbOS post: worker $w has not stopped yet (it stops at its next step)" } else { Remove-Item $stopFile -ErrorAction SilentlyContinue; 'BarbOS post: cancelled' }
    return
}

if (-not $Worker) {
    # ---- launcher: fix the time of the request, start the hidden worker, relay its answer
    $asked = (Get-Date).ToUniversalTime().AddMinutes(-3)
    if ($AskedAt) {
        $asked = ([datetimeoffset]::Parse($AskedAt, $iso, [Globalization.DateTimeStyles]::AssumeLocal)).UtcDateTime
        if ($asked -gt (Get-Date).ToUniversalTime().AddMinutes(5)) { $asked = $asked.AddDays(-1) }     # "11:58 PM" read after midnight
    }
    if (Get-Worker) { 'BarbOS post: one is already armed or sending; -Status shows it, -Stop cancels it. Nothing new started.'; return }
    Remove-Item $stopFile -ErrorAction SilentlyContinue
    $run = 'run-' + (Get-Date -Format 'yyyyMMdd-HHmmss'); $log = "$dir\$run.log"
    $q = { param($s) "'" + ($s -replace "'", "''") + "'" }
    $c = "& $(& $q $PSCommandPath) -Worker $run -AskedAt $(& $q ($asked.ToString('yyyy-MM-ddTHH:mm:ssZ'))) -Header $(& $q $Header) -MaxHours $($MaxHours.ToString($iso))"
    if ($Now) { $c += ' -Now' }; if ($DryRun) { $c += ' -DryRun' }; if ($Force) { $c += ' -Force' }; if ($TestData) { $c += " -TestData $(& $q $TestData)" }
    $si = New-CimInstance -ClassName Win32_ProcessStartup -ClientOnly -Property @{ ShowWindow = [uint16]0 }
    $r = Invoke-CimMethod Win32_Process -MethodName Create -Arguments @{ CommandLine = "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -Command `"$c`""; CurrentDirectory = $lw; ProcessStartupInformation = $si }
    if ($r.ReturnValue -ne 0) { "FAILED: the hidden worker did not start (WMI code $($r.ReturnValue)); nothing sent"; return }
    $shown = 0; $end = (Get-Date).AddSeconds(45)
    while ((Get-Date) -lt $end) {
        Start-Sleep -Milliseconds 200
        $l = @(Get-Content $log -Encoding UTF8 -ErrorAction SilentlyContinue)
        while ($shown -lt $l.Count) { $l[$shown]; $shown++ }
        if ($l -match '\] (DONE|FAILED|ARMED|CANCELLED)') { return }
    }
    "still working (worker pid $($r.ProcessId)); check with -Status"
    return
}

# ---- hidden worker
Set-Content $pidFile $PID
$log = "$dir\$Worker.log"; $asked = ([datetimeoffset]::Parse($AskedAt, $iso)).UtcDateTime
function Log([string]$m) { $l = "[$(Get-Date -Format 'HH:mm:ss')] $m"; foreach ($f in $log, "$dir\post.log") { try { [IO.File]::AppendAllText($f, $l + "`r`n") } catch { } } }
function Stop-Asked { if (Test-Path $stopFile) { Log 'CANCELLED: stop requested; nothing more sent'; $true } else { $false } }
$py = "$bar\BarbOS\.venv\Scripts\python.exe"; if (-not (Test-Path $py)) { $py = (Get-Command python).Source }
$dl = "$bar\lobby-watch\barbos-post\ratings.json"
$ratings = @("$bar\BarbOS\data\varying\ratings.json", "$bar\BarbOS\public\ratings.json", $dl)
function Update-Ratings {
    # the rating writer syncs every 30 minutes; a PC that only feeds replays has no fresh local file and downloads the published one
    $age = ($ratings | Where-Object { Test-Path $_ } | ForEach-Object { ((Get-Date) - (Get-Item $_).LastWriteTime).TotalMinutes } | Measure-Object -Minimum).Minimum
    if ($TestData -or ($null -ne $age -and $age -lt 90)) { return }
    try {
        $ProgressPreference = 'SilentlyContinue'; New-Item -ItemType Directory -Force (Split-Path $dl) | Out-Null
        Invoke-WebRequest 'https://raw.githubusercontent.com/Barscrewl/BarbOS/main/public/ratings.json' -OutFile "$dl.tmp" -UseBasicParsing -TimeoutSec 8
        if ((Get-Item "$dl.tmp").Length -lt 50000) { throw 'download too small' }
        Move-Item "$dl.tmp" $dl -Force; Log 'ratings: downloaded the published file'
    } catch { Log "ratings: download failed ($($_.Exception.Message)); using the newest local file" }
}
# the accounts that send the lines (never listed themselves): one regex, clan tag left out, in host_names.txt next to this script (local file, not in the repo)
$hosts = 'barscrewl[^\]>]*'; if (Test-Path "$PSScriptRoot\host_names.txt") { $hosts = (Get-Content "$PSScriptRoot\host_names.txt" -TotalCount 1).Trim() }
function Get-Game { $a = @("$PSScriptRoot\barbos_game.py", '--data', $data, '--skip', "^(\[[^\]]*\])?(?:$hosts)`$"); foreach ($r in $ratings) { $a += '--ratings', $r }; (& $py @a) | ConvertFrom-Json }
function Get-Demo { Get-ChildItem "$data\demos" -Filter *.sdfz -File -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1 }
function Test-Live($d) {      # the newest replay stays 0 bytes while its game loads and runs; one older than this spring.exe is a crash leftover
    if (-not $d -or (Get-Item -LiteralPath $d.FullName -ErrorAction SilentlyContinue).Length -ne 0) { return $false }
    if ($TestData) { return $true }
    $s = Get-Process spring -ErrorAction SilentlyContinue | Select-Object -First 1
    [bool]($s -and $d.CreationTime -gt $s.StartTime)
}
function Utc([string]$s) { ([datetimeoffset]::Parse($s, $iso)).UtcDateTime }
function Get-Echo([long]$from, [string]$text) {   # '' = not in the game log yet, else 'everyone' / 'Spectators' / 'Allies' / ...
    $fs = [IO.File]::Open("$data\infolog.txt", 'Open', 'Read', 'ReadWrite,Delete')
    try { if ($fs.Length -lt $from) { $from = 0 }; [void]$fs.Seek($from, 'Begin'); $new = (New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8)).ReadToEnd() } finally { $fs.Dispose() }
    $m = [regex]::Match($new, '(?mi)^(?:\[[tf]=[^\]]*\])+ [<\[](?:\[[^\]]*\])?(?:' + $hosts + ')[\]>] (?:(\w+): )?' + [regex]::Escape($text) + '\s*$')
    if (-not $m.Success) { '' } elseif ($m.Groups[1].Success) { $m.Groups[1].Value } else { 'everyone' }
}
function Wait-Echo([long]$from, [string]$text, [double]$sec) { $t = Get-Date; do { $e = Get-Echo $from $text; if ($e) { return $e }; Start-Sleep -Milliseconds 100 } while (((Get-Date) - $t).TotalSeconds -lt $sec); '' }
function Send-Line([string]$text) {    # '' = Enter was pressed, else why not
    try { & "$ctl\bar_say.ps1" -Text $text -Channel everyone -Paste -NoWait *> $null; '' } catch { $_.Exception.Message }
}
function Close-Chat {                  # a send that stopped half way can leave the chat box open: Esc only when OBS shows its target label
    try {
        $t = (& "$ctl\bar_ocr.ps1" -X 1100 -Y 480 -W 1300 -H 180) -join ' '
        if ($t -match '(?i)(spectators|everyone|allies)\s*:' -and ('BarKeys' -as [type])) { . "$ctl\bar_focus.ps1"; $null = Focus-Bar; [BarKeys]::Tap(0x1B); Start-Sleep -Milliseconds 150 }
    } catch { }
}
# $true = finished with this game (posted or impossible), $false = nobody rated in it
function Post-Game($g) {
    Log "game: $($g.map); players $($g.players -join ', ')"
    if ($g.skipped) { Log "skipped (host): $($g.skipped -join ', ')" }; if ($g.unrated) { Log "no BarbOS yet: $($g.unrated -join ', ')" }
    Log "ratings from $($g.ratings)"
    if (-not $g.lines) { return $false }
    $all = @($Header) + @($g.lines)
    if ($DryRun) { $all | ForEach-Object { Log "  would send: $_" }; Log "DONE (dry run): $($g.lines.Count) rated players, nothing sent"; return $true }
    $env:BAR_PRIO = '3'; . "$ctl\bar_priority.ps1"
    $from = (Get-Item "$data\infolog.txt").Length; $sw = [Diagnostics.Stopwatch]::StartNew(); $n = 0
    foreach ($l in $all) {
        if (Stop-Asked) { return $true }
        if (-not (Test-Live (Get-Demo))) { Log "FAILED: the game ended after $n of $($all.Count) lines"; return $true }
        $why = Send-Line $l
        if ($why) {
            # a line whose Enter did go out must not be pasted twice
            if (-not (Wait-Echo $from $l 2)) { Log "  retry '$l': $why"; [void](Prio-Wait 3 30); Close-Chat; $why = Send-Line $l; if ($why -and -not (Wait-Echo $from $l 2)) { Log "FAILED at '$l': $why ($n of $($all.Count) lines sent)"; return $true } }
        }
        if ($n -eq 0) {
            $e = Wait-Echo $from $l 6
            if ($e -ne 'everyone') { Log "FAILED: the header $(if ($e) { "went to $e chat" } else { 'did not show up in the game log' }); no ratings sent"; return $true }
        }
        $n++; Log "  sent: $l"
        if ($n -eq 1) { Add-Content $postedFile $g.demo }
    }
    $took = $sw.Elapsed.TotalSeconds
    $bad = @($all | Where-Object { (Wait-Echo $from $_ 3) -ne 'everyone' })
    $shot = "$dir\$Worker.png"; $seen = 0
    try { $seen = @((& "$ctl\bar_ocr.ps1" -Save $shot) | Where-Object { $_ -match '(?i)barb[o0]s' }).Count } catch { Log "OBS frame after the send failed: $($_.Exception.Message)" }
    Log ("OBS: chat target read as everyone before each line; {0} BarbOS lines on screen in {1}" -f $seen, $shot)
    if ($bad) { Log "FAILED for $($bad.Count) of $($all.Count) lines (no everyone line in the game log): $($bad -join ' | ')" }
    else { Log ("DONE: {0} lines in everyone chat in {1:N1} s, each confirmed in the game log" -f $all.Count, $took) }
    $true
}
try {
    Log "asked at $($asked.ToLocalTime().ToString('HH:mm:ss')); mode $(if ($Now) { 'now' } else { 'next game' })$(if ($DryRun) { ', dry run' })"
    Update-Ratings
    if (-not $DryRun -and -not $TestData -and (Get-Process spring -ErrorAction SilentlyContinue) -and -not (Get-Process obs64 -ErrorAction SilentlyContinue)) {
        Log 'OBS is not running: starting it (every screen read needs it)'; try { & "$bar\scripts\bar-obs\obs_ensure.ps1" *> $null } catch { Log "OBS start failed: $($_.Exception.Message)" }
    }
    $giveUp = (Get-Date).AddHours($MaxHours); $done = @{}; $armed = $false; $noted = ''; $saw = ''; $fresh = Get-Date
    while ($true) {
        if (Stop-Asked) { return }
        if ((Get-Date) -gt $giveUp) { Log "FAILED: no matching game in $MaxHours h; gave up"; return }
        $d = Get-Demo; $live = Test-Live $d
        if ($Now -and -not $live) { Log 'FAILED: no game is running; nothing sent'; return }
        if ($live -and -not $done[$d.Name]) {
            $g = Get-Game
            if ($g.demo -eq $d.Name -and -not $g.ended) {
                if (-not $g.loaded) { if ($noted -ne $d.Name) { $noted = $d.Name; $saw = $d.Name; Log "loading: $($g.map)" } }
                elseif (-not $Now -and $saw -ne $d.Name -and (Utc $g.loaded_utc) -lt $asked) { $done[$d.Name] = 1; Log "$($g.map) had loaded at $((Utc $g.loaded_utc).ToLocalTime().ToString('HH:mm:ss')), before the request: waiting for the next game" }
                elseif (-not $Force -and (Test-Path $postedFile) -and (Get-Content $postedFile) -contains $d.Name) {
                    $done[$d.Name] = 1; Log "$($g.map) already got its BarbOS lines"
                    if ($Now) { Log 'FAILED: already posted in this game (-Force posts again)'; return }
                }
                else {
                    # the log says loaded; OBS must show the game view too (top right "Lobby"; "Return to Battle" = lobby over a running game, bar_say clicks back)
                    $view = $true
                    if (-not $DryRun) { $view = $false; try { $view = ((& "$ctl\bar_ocr.ps1" -X 3200 -Y 0 -W 640 -H 65) -join ' ') -match '(?i)lobby|return' } catch { if ($noted -ne 'obs') { $noted = 'obs'; Log "OBS read failed: $($_.Exception.Message)" } } }
                    if ($view) {
                        # the AI teams mark where the human seats end; they can come in a few seconds after our own load
                        for ($i = 0; $i -lt 40 -and -not $g.ai; $i++) { Start-Sleep -Milliseconds 500; $g = Get-Game }
                        $done[$d.Name] = 1
                        if (Post-Game $g) { return }
                        Log 'no rated players in this game'
                        if ($Now) { Log 'FAILED: nobody to post'; return }
                    }
                }
            }
        }
        if (-not $Now -and -not $armed -and (-not $live -or $done[$d.Name])) { $armed = $true; Log "ARMED: posts when the next game has loaded (gives up after $MaxHours h)" }
        if (((Get-Date) - $fresh).TotalMinutes -gt 30) { $fresh = Get-Date; Update-Ratings }
        Start-Sleep -Milliseconds 700
    }
} catch { Log "FAILED: $($_.Exception.Message)" }
finally { try { if ((Get-Content $pidFile) -eq "$PID") { Remove-Item $pidFile } } catch { }; Remove-Item $stopFile -ErrorAction SilentlyContinue }
