# Handoff: Connect Cloud session probe, run overnight on Grey

You are a Claude Code session on Steve's computer (Grey), with Claude in
Chrome. Steve is asleep. Your job: answer the Connect Cloud trial's
session questions with a tiny app that deploys in about a minute,
instead of IntegrityAnalysis, whose redeploys take 10-25 minutes.

## Rules (from the trial brief, unchanged)
- Do not touch stanpumpR, and do not point `stanpumpr.io` anywhere.
- Do not unpublish or delete IntegrityAnalysis, on Connect Cloud or
  shinyapps.io. The probe is a separate, new content item.
- Trigger redeploys only by changing `PROBE_BUILD` in
  `connect-cloud/probe/app.R`. Change nothing else in the app.
- Never print a secret, token or key into a log, report or commit.
- Record what you observed: UTC times, exact messages, repetitions.
  Say "could not determine" when that is the truth.

## Setup
1. Repository StevenLShafer/IntegrityAnalysis, branch
   `connect-cloud-probe`. Work only on that branch: pushes to
   `connect-cloud-trial` redeploy the big app, and pushes to `main`
   deploy production.
2. In Connect Cloud (connect.posit.cloud, account stevenlshafer):
   Publish -> Shiny -> from GitHub, repo StevenLShafer/IntegrityAnalysis,
   branch `connect-cloud-probe`, primary file
   `connect-cloud/probe/app.R`, "Automatically publish on push" ON.
   Name it `session-probe`. Record the publish duration from History.
3. Open the app in its OWN tab (not the Connect Cloud console page,
   whose navigation kills the session). Note the direct app URL and the
   console URL, and whether the probe's "top window" line says yes or
   "NO, in a frame".

The page shows: client state (connected / DISCONNECTED / reconnecting
with timestamps), page URL, build, R pid, process start, session start.
"Ping server" gets an answer from the server; if it answers, the session
is alive, and the build and pid say which process answered.

## Experiments (each at least 3 runs where it makes sense)
A. Redeploy vs live session. Open a fresh probe tab, Ping once, then
   bump PROBE_BUILD, commit, push. Watch the tab without reloading.
   Record: push time, deploy start/finish (History), the time and text
   of any client-state change, and a Ping after the deploy finishes:
   which build and pid answer? Wait 5 min more and Ping again (does the
   old process get stopped later?). Three runs.
B. Same as A with the tab opened as `<app url>?reconnect=1`
   (allowReconnect). Does it show "reconnecting", then reconnect to the
   new build? Three runs.
C. Idle timeout. Open a fresh tab, Ping once, touch nothing. Check it
   every 10 min via Chrome by reading the client-state line only (do
   not click). Record when it turns DISCONNECTED. Do not push during
   this test. Run it after A and B, and let it run as long as it takes.
D. Address bar. Click "Push ?trial=1". Record what Chrome's address
   bar shows and what the probe's page-URL line shows, both in the
   direct app tab and when opened through the console page.

## Report
Append results to `docs/connect-cloud-probe-results.md` on branch
`connect-cloud-probe`, one section per run, committed as you go. At the
end write a short summary at the top answering: (1) does a redeploy drop
a live session, (2) how long does an idle session survive, (3) does
allowReconnect help, (4) does the address bar show the app's own URL.
Leave the probe published; Steve will decide whether to delete it.
