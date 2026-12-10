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
