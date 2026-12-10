# Connect Cloud session probe: results

Run overnight 2026-12-09/10 (Hawaii) on Grey by a Claude Code session with
Claude in Chrome, following `connect-cloud/probe/HANDOFF.md` on branch
`connect-cloud-probe`. All times UTC unless marked. Connect Cloud's own
logs print Hawaii time (-10:00); those are converted here and the
original is quoted where it matters.

## Summary

(Written at the end of the night; see the sections below until then.)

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
