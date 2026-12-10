# Connect Cloud session probe: results

Run overnight 2026-12-09/10 (Hawaii) on Grey by a Claude Code session with
Claude in Chrome, following `connect-cloud/probe/HANDOFF.md` on branch
`connect-cloud-probe`. All times UTC unless marked. Connect Cloud's own
logs print Hawaii time (-10:00); those are converted here and the
original is quoted where it matters.

## Summary

1. **Does a redeploy drop a live session? Yes, every time.** 7 of 7
   runs (A1-A4, B1-B3): the session was cut within about a second of
   the new worker starting, 5-10 s after `git push` returned (5.2-9.5 s).
   Without allowReconnect (A, 4 of 4) the tab is then dead for good:
   grey page, Connect's "Disconnected from the server." with a "Reload"
   link, and Pings unanswered right after the deploy (4 of 4) and 5
   minutes later (3 of 3). Each
   redeploy starts a new R process (new pid) in the same container; new
   tabs get the new build.
2. **How long does an idle session survive? 60 minutes after its last
   interaction** (3 of 3 valid runs: 60:01.6, 60:05.5, 60:05.5), then it
   is cut with the same grey page and "Disconnected ... Reload", with no
   warning. The clock is per session (another tab's activity does not
   extend it) and only the session dies; the R process stayed up (one
   process served sessions for 2.5 h). A fourth run (C1) was lost to the
   browser, not the server.
3. **Does allowReconnect help? Yes, for redeploys.** 3 of 3 runs (B1-B3):
   a tab opened with `?reconnect=1` showed "Attempting to reconnect in
   1s / Try now" over a grey page for about 2.5 s and reconnected by
   itself to the **new** build, and Pings then answered from the new
   process. But it is a **new server session**: server-side state
   (anything held in `session` or reactive values, e.g. an upload or a
   result) is gone, while the page and its inputs remain. Shiny's
   `shiny:reconnecting` event never fired. Whether it also rescues an
   idle-timed-out session was not tested.
4. **Does the address bar show the app's own URL? Only in a tab of its
   own.** Opened directly, the address bar shows
   `https://01a25f12-18ca-b276-81b2-3ce9f3c5615a.share.connect.posit.cloud/`
   and "Push ?trial=1" changes it to `.../?trial=1` without a reload.
   Inside the Connect Cloud console the app is an iframe ("top window:
   NO, in a frame"): the address bar keeps the console URL and never
   shows the query string.

Also found:

- The probe's manifest as handed off could not build: it pinned digest
  0.6.34, which R 4.5 cannot compile. Its digest entry was replaced by
  the 0.6.39 entry the big app's Connect Cloud manifest uses (the one
  change outside `PROBE_BUILD`; see Setup). After that, every redeploy
  took 2-5 s ("Duration"), about 10 s from push to the new build being
  live.
- Connect Cloud's build log blamed the digest failure on "insufficient
  memory"; the real error was a compile error.
- The new content item took the repository's name, "IntegrityAnalysis",
  as its title; it was renamed `session-probe`. It is left published
  (sharing at the defaults, org and public access disabled) for Steve
  to decide on.

## Setup

- Content item created from Publish -> From GitHub -> Shiny: repository
  StevenLShafer/IntegrityAnalysis, branch `connect-cloud-probe`, primary
  file `connect-cloud/probe/app.R`, "Automatically publish on push" ON.
  Sharing left at the form's defaults (Organization access: Disabled,
  Public access: Disabled).
- The form had no name field. The new item took the default title
  "IntegrityAnalysis" (the repository name), the same title as the real
  app; it is renamed below.
- Content id: `01a25f12-18ca-b276-81b2-3ce9f3c5615a`.
- Publish clicked 08:29:06Z. First log line 08:29:13Z ("Your publish
  request with ID f6276b30-... is now being processed."). Source fetched
  at 5567138.
- Connect Cloud supplied 29 R packages and installed 3 from source
  (digest 0.6.34, httpuv 1.6.14, watcher 0.2.3). R 4.5.3; shiny 1.15.0.
  The log notes: "renv environments are not activated in Connect Cloud.
  renv/activate.R has been truncated to avoid accidental usage."

### First publish failed: the manifest pinned a digest that R 4.5 cannot build

- 08:29:29Z digest 0.6.34 failed to compile:
  `raes.c:42:23: warning: implicit declaration of function 'Calloc'`,
  `raes.c:42:44: error: expected expression before 'char'`,
  `ERROR: compilation failed for package 'digest'`. Connect Cloud then
  printed "A common cause of packages failing to build from source is
  insufficient memory." and "Failed to install R packages." The memory
  hint is wrong here: R 4.5 removed the `Calloc`/`Free` macros, and
  digest 0.6.34 (Jan 2024) still uses them.
- Connect Cloud carried on compiling httpuv and watcher (both finished,
  "DONE (watcher)" 08:30:12Z, "DONE (httpuv)" 08:31:04Z), then marked
  step 2 failed: **"Unable to resolve dependency. Please check the logs
  for more information."** Total 08:29:06Z click to failure about 2 min.
- sass imports digest, so the app cannot start without it; nothing to
  probe yet.
- **Deviation from the handoff ("change nothing else in the app"),
  made once, before any experiment:** in
  `connect-cloud/probe/manifest.json` the `digest` entry, and only that
  entry, was replaced by the `digest` 0.6.39 entry from
  `connect-cloud/manifest.json` on `connect-cloud-trial` (the manifest
  the big app deploys with on Connect Cloud; 0.6.39 is also what
  `renv.lock` pins). `app.R` is untouched. Every later redeploy changes
  only `PROBE_BUILD`.
- Results commits are pushed together with the PROBE_BUILD bumps, never
  alone: with "Automatically publish on push" ON, any push to this branch
  is a redeploy, and a docs-only push would be an unplanned one.

### Second publish (the fix) succeeded, by itself, from the push

- Push of 516d8a5 finished 08:32:26Z. History #2, "Created by: Automatic
  publish", start 08:32:32Z ("Your publish request ... is now being
  processed."), "Duration 4 secs", "Successfully published". Log: "Connect
  Cloud is providing all 32 required R packages" (including digest@0.6.39;
  nothing compiled), "Worker process started" 08:32:35Z. The probe reports
  process start 08:32:36Z. **Push to running app: about 10 s.**
- History shows Memory 4GB, 1 CPU, Ubuntu 22.04, R 4.5.3, "Python
  version 3.11" (shown for an R app too).
- Renamed from "IntegrityAnalysis" to `session-probe` with the pencil
  beside the title (08:33Z).

### URLs and framing

- Direct app URL: `https://01a25f12-18ca-b276-81b2-3ce9f3c5615a.share.connect.posit.cloud/`
  (Public access is Disabled; it opened without a sign-in prompt in
  Steve's signed-in Chrome.)
- Console URL: `https://connect.posit.cloud/stevenlshafer/content/01a25f12-18ca-b276-81b2-3ce9f3c5615a`
- In the console the probe's page-URL line reads the direct URL and
  "(top window: NO, in a frame)". In its own tab: "(top window: yes)".
- Both the console frame and the direct tab were served by the same
  process (build 1, pid 1177): one R process, several sessions.
- Clock offset: the server's timestamps run about 2.5-3 s ahead of
  Grey's (ping stamped 08:34:04Z by the server, read in the browser at
  08:34:01.5Z). Times below are Grey's unless labelled "server".

### Method for A and B

- The probe tab is never reloaded. Its state is read with JavaScript
  (`#client_state`, `#server_info`, `#ping_out`), which does not talk to
  the server. Ping is a real click on "Ping server".
- In each probe tab a client-side logger (in that browser tab only; the
  app is not changed) timestamps Shiny's `shiny:connected`,
  `shiny:disconnected`, `shiny:reconnecting` and
  `shiny:sessioninitialized` events, every change of the client-state
  line, any element with an id added to the page (Shiny's and Connect's
  disconnect/reconnect overlays), and tab visibility changes. The
  transport is Connect's multiplexed SockJS channel
  (`PromisedConnection` over `MultiplexClientChannel`), not a bare
  WebSocket, so close codes are not captured.
- Shiny client version 1.15.0.

## A. Redeploy vs a live session

### Run A1 (build 1 -> 2, commit 2795cc7)

| Time (Grey, UTC) | Event |
|---|---|
| 08:33:40.97 | Fresh probe tab connected (build 1, pid 1177, process start 08:32:36Z server) |
| 08:34:01 | Ping 1 answered by build 1, pid 1177 (server stamp 08:34:04Z) |
| 08:34:39 -> 08:34:42 | `git push` of 2795cc7 (start -> done) |
| 08:34:49 (server) | History #3, Automatic publish: "Your publish request ... is now being processed." |
| 08:34:51.56 | Tab: `shiny:disconnected`; client state "DISCONNECTED 2026-12-10T08:34:51.558Z"; Shiny's grey overlay; Connect's dialog bottom-left: **"Disconnected from the server." with a "Reload" link** (`#ss-connect-dialog`) |
| 08:34:53 (server) | History #3 log: "Worker process started", "Process ID: 1324", "Connect version: 2026.11.1"; Duration "5 secs", "Successfully published" |
| 08:35:38 | Ping clicked in the old tab: **no answer** (output still "ping 1 answered by build 1, pid 1177") |
| 08:35:49 | A new tab (opened only to check, then closed) got build 2, pid 1324, process start 08:34:53Z |
| 08:40:14 | Five minutes on: Ping in the old tab, **no answer**; still "DISCONNECTED 08:34:51.558Z" and "Disconnected from the server. Reload" |

- No `shiny:reconnecting` event, no "reconnecting" text: the client went
  straight from connected to DISCONNECTED and stayed there.
- Allowing for the ~2.5 s clock offset, the disconnect (about 08:34:54
  server time) coincides with the new worker's start (08:34:53 server).
  Push done to disconnect: 9.5 s.
- Builds 1 and 2 ran on the same host, "Running on host:
  deployment-01a25f12-529529ff2f81c0c1d33956a3a5f05cdf-deplopzm8r"
  (History #2 and #3 logs), pids 1177 then 1324: a redeploy starts a new
  R process in the same container, and the old process's sessions are
  cut as it comes up.
- The console's runtime Logs panel (right sidebar, "Logs") shows only the
  current process: build 2's start, then "Client connection closed" /
  "Shiny connection closed" at 08:35:21 and 08:36:11 server time. No line
  about pid 1177 stopping. When the old process exited: could not
  determine from the logs.

### Run A2 (build 2 -> 3, commit e19cd58)

| Time (Grey, UTC) | Event |
|---|---|
| 08:40:25.65 | Fresh probe tab connected (build 2, pid 1324, process start 08:34:53Z server) |
| 08:40:37 | Ping 1 answered by build 2, pid 1324 (server stamp 08:40:41Z) |
| 08:40:42.7 -> 08:40:46.0 | `git push` of e19cd58 |
| 08:40:51.79 | Tab: `shiny:disconnected`; "DISCONNECTED 2026-12-10T08:40:51.794Z"; grey overlay; "Disconnected from the server." / "Reload" |
| 08:40:52 (server) | History #4, Automatic publish: request processed |
| 08:40:54 (server) | "Worker process started", same host, "Process ID: 1471"; "Listening" 08:40:55; Duration "3 secs", "Successfully published" |
| 08:41:25 | Ping in the old tab: **no answer** |
| 08:46:06 | Five minutes on: Ping in the old tab, **no answer**; still DISCONNECTED with the Reload dialog |

- Again no `shiny:reconnecting`. Push done to disconnect 5.8 s; the
  disconnect (about 08:40:54 server time) again coincides with the new
  worker's start.

### Run A3 (build 3 -> 4, commit 5b6ffb3)

| Time (Grey, UTC) | Event |
|---|---|
| 08:46:18.07 | Fresh probe tab connected (build 3, pid 1471, process start 08:40:54Z server) |
| 08:46:25 | Ping 1 answered by build 3, pid 1471 (server stamp 08:46:28Z) |
| 08:46:30.5 -> 08:46:34.2 | `git push` of 5b6ffb3 |
| 08:46:40 (server) | History #5, Automatic publish: request processed |
| 08:46:39.89 | Tab: `shiny:disconnected`; "DISCONNECTED 2026-12-10T08:46:39.893Z"; grey overlay; "Disconnected from the server." / "Reload" |
| 08:46:42 (server) | "Worker process started", same host, "Process ID: 1618"; "Listening" 08:46:43; Duration "3 secs", "Successfully published" |
| 08:47:14 | Ping in the old tab: **no answer** |
| 08:51:55 | Five minutes on: Ping in the old tab, **no answer**; still DISCONNECTED with the Reload dialog |

### A, all three runs

- 3 of 3: the live session was cut within about 1 s of the new worker
  starting (5.7-9.5 s after `git push` returned), with no reconnect
  attempt. The tab showed Shiny's grey overlay and Connect's
  "Disconnected from the server." / "Reload" dialog and stayed that way.
  A Ping after the deploy and again 5 min later got no answer in every
  run. New tabs got the new build in a new R process on the same host.
- Push to new build live: about 10 s (publish logged 2-6 s after the
  push returned, then 3-5 s to "Successfully published").

### Run A4 (extra; build 7 -> 8, commit 389e3c7)

Not in the handoff: one more plain (no `?reconnect=1`) run with the
B2/B3 logger, to record exactly what a user without allowReconnect sees.
No 5-minute Ping.

| Time (Grey, UTC) | Event |
|---|---|
| 09:09:54.67 | Fresh plain tab connected: build 7, pid 2060, allowReconnect FALSE |
| 09:10:04 | Ping 1 answered by build 7, pid 2060 (server stamp 09:10:07Z) |
| 09:10:08.9 -> 09:10:12.5 | `git push` of 389e3c7 |
| 09:10:17.23 | **Connect's dialog shown: "Attempting to reconnect..."** |
| 09:10:17.95 | `shiny:disconnected`; "DISCONNECTED 2026-12-10T09:10:17.945Z"; grey overlay; Connect's dialog **"Disconnected from the server. Reload"**, and it stays; **no** Shiny notification |
| 09:10:18 (server) | History #9 request processed; "Worker process started" 09:10:20, "Process ID: 2207"; Duration "3 secs" |
| 09:10:42 | Ping in the old tab: **no answer** |

- So in A as well as B, Connect's own transport first tries to
  reconnect ("Attempting to reconnect...", about 0.7 s). Without
  allowReconnect, Shiny then gives up for good: grey page, "Disconnected
  from the server." and a "Reload" link bottom left. With
  allowReconnect (B), Shiny retries and lands on the new process.

## B. Redeploy vs a live session opened with `?reconnect=1`

### Run B1 (build 4 -> 5, commit 3711940)

| Time (Grey, UTC) | Event |
|---|---|
| 08:52:13.78 | Fresh tab at `<app url>?reconnect=1` connected: build 4, pid 1618, "allowReconnect: TRUE"; client side `Shiny.shinyapp.$allowReconnect` true |
| 08:52:25 | Ping 1 answered by build 4, pid 1618 (server stamp 08:52:28Z) |
| 08:52:32.1 -> 08:52:35.4 | `git push` of 3711940 |
| 08:52:41 (server) | History #6, Automatic publish: request processed |
| 08:52:40.64 | `shiny:disconnected`; client state "DISCONNECTED 2026-12-10T08:52:40.639Z"; grey overlay; Shiny's reconnect notification added (`#shiny-notification-reconnect`); Connect's `#ss-connect-dialog` ("Disconnected from the server. Reload") also added |
| 08:52:43 (server) | "Worker process started", same host, "Process ID: 1765"; Duration "2 secs", "Successfully published" |
| 08:52:42.96 | `shiny:connected`; **client state "connected 2026-12-10T08:52:42.958Z"**; overlay removed |
| 08:52:43.15 | `shiny:sessioninitialized`; reconnect notification removed at 08:52:43.22 |
| 08:52:43.29 | Server info re-rendered: **build 5, pid 1765**, process start 08:52:43Z, session start 08:52:47Z (server) |
| 08:53:26 | Ping answered: "ping 1 answered by build 5, pid 1765 at 2026-12-10T08:53:29Z" |
| 08:58:00 | Five minutes on: "ping 2 answered by build 5, pid 1765 at 2026-12-10T08:58:04Z"; still connected |

- **The tab reconnected by itself to the new build, 2.3 s after it
  dropped, without a reload.** It is a new server session: the session
  start changed and the probe's ping counter restarted at 0 (the output
  re-rendered as "ping 0 answered by build 5"). Server-side state of the
  old session is gone; the page (and its inputs) survived.
- No `shiny:reconnecting` event fired, so the probe's line never read
  "reconnecting": it went DISCONNECTED -> connected. What the user sees
  in between is the grey overlay and Shiny's reconnect notification for
  about 2.5 s. Connect's "Disconnected from the server. Reload" dialog is
  in the page but hidden (`display: none`) after the reconnect; whether
  it was visible during the 2.3 s gap: could not determine (no
  screenshot in that window). The notification's text was not captured
  in this run.

### Run B2 (build 5 -> 6, commit 6e18c9c)

From B2 on, the tab logger also samples every 100 ms whether the grey
overlay is present, whether Connect's `#ss-connect-dialog` is displayed
and its text, and the text of Shiny's notification panel.

| Time (Grey, UTC) | Event |
|---|---|
| 08:58:10.78 | Fresh tab at `?reconnect=1` connected: build 5, pid 1765, allowReconnect TRUE |
| 08:58:22 | Ping 1 answered by build 5, pid 1765 (server stamp 08:58:25Z) |
| 08:58:29.6 -> 08:58:32.9 | `git push` of 6e18c9c |
| 08:58:39 (server) | History #7, Automatic publish: request processed |
| 08:58:37.77 | **Connect's dialog shown: "Attempting to reconnect..."** (before Shiny reports anything) |
| 08:58:38.52 | `shiny:disconnected`; "DISCONNECTED 2026-12-10T08:58:38.515Z"; grey overlay; Connect's dialog now **"Disconnected from the server. Reload"** (displayed); Shiny's notification **"Attempting to reconnect in 1s" / "Try now"** |
| 08:58:39.56 | Shiny's notification: "Attempting to reconnect..." / "Try now" |
| 08:58:40.06 | Connect's dialog hidden |
| 08:58:41 (server) | "Worker process started", same host, "Process ID: 1912"; Duration "3 secs", "Successfully published" |
| 08:58:40.87 | `shiny:connected`; "connected 2026-12-10T08:58:40.870Z"; overlay removed |
| 08:58:41.03 / 41.13 | `shiny:sessioninitialized`; notification removed |
| 08:58:41.18 | Server info: **build 6, pid 1912**, process start 08:58:41Z, session start 08:58:45Z (server) |
| 08:59:18 | Ping answered: "ping 1 answered by build 6, pid 1912 at 2026-12-10T08:59:22Z" |
| 09:03:52 | Five minutes on: "ping 2 answered by build 6, pid 1912 at 2026-12-10T09:03:56Z"; still connected |

- Reconnected to the new build by itself, as in B1: 2.4 s from
  disconnect to connected; 3.4 s from Connect's first "Attempting to
  reconnect..." to the notification going away. New server session
  again (session start changed, ping counter restarted).
- During the gap the user sees, at once, Connect's "Disconnected from
  the server. Reload" and Shiny's "Attempting to reconnect in 1s / Try
  now", for about 1.5 s. Again no `shiny:reconnecting` event.

### Run B3 (build 6 -> 7, commit c06ac84)

| Time (Grey, UTC) | Event |
|---|---|
| 09:04:03.64 | Fresh tab at `?reconnect=1` connected: build 6, pid 1912, allowReconnect TRUE |
| 09:04:15 | Ping 1 answered by build 6, pid 1912 (server stamp 09:04:18Z) |
| 09:04:20.8 -> 09:04:24.1 | `git push` of c06ac84 |
| 09:04:30 (server) | History #8, Automatic publish: request processed |
| 09:04:28.89 | Connect's dialog shown: "Attempting to reconnect..." |
| 09:04:29.56 | `shiny:disconnected`; "DISCONNECTED 2026-12-10T09:04:29.556Z"; grey overlay; Connect's dialog "Disconnected from the server. Reload"; Shiny's notification "Attempting to reconnect in 1s" / "Try now" |
| 09:04:30.59 | Notification: "Attempting to reconnect..." / "Try now" |
| 09:04:31.09 | Connect's dialog hidden |
| 09:04:32 (server) | "Worker process started", same host, "Process ID: 2060"; Duration "3 secs", "Successfully published" |
| 09:04:32.12 | `shiny:connected`; "connected 2026-12-10T09:04:32.122Z"; overlay removed |
| 09:04:32.29 / 32.38 | `shiny:sessioninitialized`; notification removed |
| 09:04:32.45 | Server info: **build 7, pid 2060**, process start 09:04:32Z, session start 09:04:36Z (server) |
| 09:04:54 | Ping answered: "ping 1 answered by build 7, pid 2060 at 2026-12-10T09:04:58Z" |
| 09:09:31 | Five minutes on: "ping 2 answered by build 7, pid 2060 at 2026-12-10T09:09:35Z"; still connected |

- Screenshots taken during the gap show the page greyed out with
  Shiny's "Attempting to reconnect... / Try now" box bottom right
  (Connect's dialog already hidden by then), then the page back,
  un-greyed, on build 7.
- Same as B1 and B2: 2.6 s disconnect -> connected, 3.5 s from Connect's
  first message to the notification going away; new server session.

### B, all three runs

- 3 of 3: the `?reconnect=1` tab was cut when the new worker started,
  showed the grey overlay and "Attempting to reconnect in 1s / Try now"
  (with Connect's "Disconnected from the server. Reload" visible for
  about 1.5 s of it), and reconnected by itself 2.3-2.6 s after the
  drop, to the **new build in the new process**. Pings right after the
  deploy and 5 minutes later were answered by the new build and pid.
- It is a new server session each time (new session start, server
  state reset). Anything the app keeps in the server session (uploaded
  data, results) would be gone, while the browser page and its input
  values stay. Shiny's `shiny:reconnecting` event never fired, so the
  probe's own "reconnecting" text never showed.

## C. Idle timeout

- Build 9 (commit 135eec1, History #10, "3 secs") was pushed at
  09:12:06 to carry the A4 and D results, before the test started.
  Nothing was pushed during the test; results were committed locally and
  pushed after it ended, with a final PROBE_BUILD bump to 10 so that
  push, too, redeploys only through PROBE_BUILD.
- 09:12:39.07 fresh plain tab connected: build 9, pid 2354, process
  start 09:12:14Z (server), session start 09:12:43Z (server).
- 09:12:48 Ping 1 answered by build 9, pid 2354 (server stamp 09:12:52Z).
  **Last interaction with the page.**
- The console tab was then closed, so this tab is the probe's only
  session (another session would keep the process busy).
- Each check reads, with JavaScript, the client-state line, the
  logger's entries (which timestamp any `shiny:disconnected` to the
  millisecond, so the 10-minute spacing loses no precision),
  `document.wasDiscarded`, and whether the logger still exists (a
  discarded-and-reloaded tab would have lost it). Nothing is clicked;
  nothing is sent to the server. The logger also records page
  visibility and Chrome's `freeze`/`resume` events.

### Run C1: lost to the browser, not to the server

- At the first 10-minute check (09:22:4x) Claude in Chrome reported that
  this session's tab group "no longer exists. Its tabs were closed or
  moved out of the group, and a moved tab may still be open." The idle
  tab could no longer be read. Whether it was still open and connected:
  **could not determine** (it was not closed by this session; Steve was
  asleep). C1 tells nothing about the idle timeout.

### Run C2

- A new tab group was created with a blank anchor tab kept in it, so the
  probe is never the group's only tab, and an early check at 2 minutes
  was added to catch a repeat.
- 09:23:28.76 fresh plain tab connected: build 9, **pid 2354, process
  start 09:12:14Z** (server), session start 09:23:33Z (server). The
  process had stayed up through the 11 minutes since C1 began.
- 09:23:38.6 Ping 1 answered by build 9, pid 2354 (server stamp
  09:23:41Z). **Last interaction with the page.**
- If C1's tab is still open outside the group, it is a second idle
  session on the same process. Both are idle, so neither keeps the other
  "active"; it is noted in case the process-level behaviour depends on
  the number of open connections.

| Check (Grey, UTC) | Client state | Notes |
|---|---|---|
| 09:25:42 (+2 min) | connected 2026-12-10T09:23:28.762Z | logger present, not discarded; no disconnect events. Tab went "hidden" at 09:23:58 (background) until each read |
| 09:33:48 (+10 min) | connected 2026-12-10T09:23:28.762Z | no disconnect events |
| 09:43:53 (+20 min) | connected 2026-12-10T09:23:28.762Z | no disconnect events |
| 09:53:56 (+30 min) | connected 2026-12-10T09:23:28.762Z | no disconnect events |
| 10:03:59 (+40 min) | connected 2026-12-10T09:23:28.762Z | no disconnect events |
| 10:14:02 (+50 min) | connected 2026-12-10T09:23:28.762Z | no disconnect events |
| 10:24:07 (+60 min) | **DISCONNECTED 2026-12-10T10:23:40.167Z** | logger: `shiny:disconnected` 10:23:40.167, grey overlay, Connect's "Disconnected from the server. Reload" (displayed); no reconnect; logger present and tab not discarded, so this is the server's doing, not the browser's |

- **C2 result: the idle session was cut 60 min 1.6 s after the last
  interaction** (Ping 09:23:38.6 -> drop 10:23:40.2; 60 min 11 s after
  connecting).
- The process was not stopped: a fresh tab at 10:24:29 got the same
  **pid 2354, process start 09:12:14Z**. The timeout cuts the idle
  session, not the R process.
- Whether Connect showed "Attempting to reconnect..." first: could not
  determine (the tab was in the background, where Chrome throttles the
  logger's 500 ms sampler to about once a minute; the event-driven
  entries above are not throttled).

### Runs C3 and C4: per-session or per-process timer?

C3 is a fresh tab touched once. C4 is a second fresh tab opened 20 min
later and touched once; C3 is not touched again. If the timeout counts
from each session's own last input, C3 drops about 60 min after its
Ping and C4 about 20 min after that. If it counts from the last activity
anywhere on the process, C4's Ping restarts C3's clock and both drop
together, about 60 min after C4's Ping.

- C3: 10:24:29.68 connected, build 9, pid 2354, session start
  10:24:33Z (server); 10:24:38.5 Ping 1 answered (server stamp
  10:24:41Z). **C3's last interaction.**

| Check (Grey, UTC) | C3 state | C4 state | Notes |
|---|---|---|---|
| 10:34:49 (C3 +10) | connected 10:24:29.683Z | - | no events |
| 10:44:38 (C3 +20) | connected 10:24:29.683Z | - | no events; C4 opened next |
| 10:44:51 | connected | connected 10:44:41.716Z | C4: build 9, pid 2354 (process start 09:12:14Z), session start 10:44:46Z (server); Ping 1 answered 10:44:50.9 (server stamp 10:44:54Z). **C4's last interaction.** |
| 10:54:53 (C3 +30, C4 +10) | connected 10:24:29.683Z | connected 10:44:41.716Z | no events |
| 11:05:01 (C3 +40, C4 +20) | connected | connected | no events |
| 11:15:06 (C3 +50, C4 +30) | connected | connected | no events |
| 11:25:15 (C3 +60, C4 +40) | **DISCONNECTED 2026-12-10T11:24:43.981Z** | connected 10:44:41.716Z | C3: `shiny:disconnected` 11:24:43.981, grey overlay, "Disconnected from the server. Reload"; logger present, not discarded. **C3 cut 60 min 5.5 s after its own Ping, while C4 (pinged 20 min after C3) stayed connected: the timer is per session.** |
| 11:35:23 (C4 +50) | (cut) | connected 10:44:41.716Z | no events |
| 11:45:33 (C4 +60) | (cut) | **DISCONNECTED 2026-12-10T11:44:56.367Z** | C4: `shiny:disconnected` 11:44:56.367, grey overlay, "Disconnected from the server. Reload"; logger present, not discarded. **Cut 60 min 5.5 s after its own Ping**, 20 min after C3, as a per-session timer predicts |

- 11:45:48 a fresh tab (opened only to check, then closed) got build 9,
  **pid 2354, process start 09:12:14Z**: the R process was still up
  59 s after its last idle session was cut, and had served sessions for
  2.5 h.

### C, all runs

| Run | Last interaction (Ping) | Cut | Idle survived |
|---|---|---|---|
| C1 | 09:12:48 | could not determine (tab lost to the browser) | - |
| C2 | 09:23:38.6 | 10:23:40.167 | 60 min 1.6 s |
| C3 | 10:24:38.5 | 11:24:43.981 | 60 min 5.5 s |
| C4 | 10:44:50.9 | 11:44:56.367 | 60 min 5.5 s |

- An untouched session lasts **60 minutes after its last interaction**
  (to within about 5 s), then Connect cuts it: grey page, "Disconnected
  from the server." and "Reload". Nothing warns first.
- The clock is **per session**: another session's activity on the same
  process does not extend it (C3 vs C4). The cut is the session's, not
  the process's: the R process stayed up throughout and kept serving
  new sessions.
- Not tested: whether a `?reconnect=1` session comes back after an idle
  cut, and whether server-side output alone (no input, e.g. `?tick=1`)
  counts as activity.

## D. Address bar

Chrome's address bar itself cannot be screenshotted by the extension
(its screenshots are the page only). The "address bar" column is the
tab URL as Chrome reports it (tabs API), which is what the address bar
holds.

| Where | Before click | After "Push ?trial=1" (address bar) | Probe's page-URL line after the click |
|---|---|---|---|
| Direct app tab, 09:11:03 | `https://01a25f12-18ca-b276-81b2-3ce9f3c5615a.share.connect.posit.cloud/` | `https://01a25f12-18ca-b276-81b2-3ce9f3c5615a.share.connect.posit.cloud/?trial=1` | `https://01a25f12-18ca-b276-81b2-3ce9f3c5615a.share.connect.posit.cloud/?trial=1 (top window: yes)` |
| Console page, 09:11:20 | `https://connect.posit.cloud/stevenlshafer/content/01a25f12-18ca-b276-81b2-3ce9f3c5615a` | `https://connect.posit.cloud/stevenlshafer/content/01a25f12-18ca-b276-81b2-3ce9f3c5615a` (unchanged) | `https://01a25f12-18ca-b276-81b2-3ce9f3c5615a.share.connect.posit.cloud/?trial=1 (top window: NO, in a frame)` |

- In its own tab the address bar shows the app's own URL (the
  `<content id>.share.connect.posit.cloud` host, not a custom domain),
  and `updateQueryString(mode = "push")` updates it, without a reload
  (session stayed connected, history length grew).
- Inside the console the app is an iframe (the console page has 2
  iframes; the probe's is at the share URL). The query string changes
  only inside the frame; the address bar keeps the console URL, so a
  bookmark or a copied link from the console never carries the app's
  state.
