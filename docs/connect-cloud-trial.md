# Posit Connect Cloud trial (IntegrityAnalysis as the rig, for stanpumpR)

Brief: measure how Posit Connect Cloud behaves on redeploy, on idle and
on a custom domain, before stanpumpR migrates. IntegrityAnalysis is the
rig because nobody is using it. Production on shinyapps.io
(https://steveshafer.shinyapps.io/IntegrityAnalysis/) is **not** touched;
a Connect Cloud copy is added beside it. stanpumpR and `stanpumpr.io`
are not touched.

## The three answers stanpumpR is waiting on

1. **Does a redeploy drop live sessions?** Could not tell yet: 0 of 3 trials run.
2. **How long does an idle session survive?** Could not tell yet: not measured.
3. **Does the custom domain put the app's own address in the address bar?**
   Could not tell yet: not measured.

(These lines get updated as each experiment finishes.)

---

## Log

### 2026-12-10: Session 0, starting conditions and blocker

Recorded before any experiment, so later sections have a baseline.

**How IntegrityAnalysis deploys today (shinyapps.io).**
`.github/workflows/deploy-production.yaml` restores `renv.lock`,
installs the pushed commit from GitHub with `remotes::install_github()`,
stages the one-line `app.R` shim (plus `build-sha.txt`) in a clean
directory, and calls `rsconnect::deployApp()` with the `SHINY_TOKEN` /
`SHINY_SECRET` repository secrets. This is a **bundle upload**: the
package is in the bundle's manifest as a GitHub-sourced dependency. The
shim is staged away from `renv.lock` on purpose: rsconnect otherwise
switches to lockfile-based dependency capture, which errored and would
lose the package's GitHub provenance (the 2026-08-21 incident, recorded
in the workflow).

**Secrets the app reads at runtime** (the trial's stand-in for
stanpumpR's API key and mail credentials): `ANTHROPIC_API_KEY`
(`R/aiFallback.R`, `R/app_server.R`, the AI fallback for PDF parsing),
plus non-secret knobs `INTEGRITY_AI_ALWAYS` and
`INTEGRITY_AI_SESSION_CAP`. All are read with `Sys.getenv()`, so on
Connect Cloud they belong in the content's environment variables. No
`config.yml` is involved. Experiment 1 checks whether they survive a
redeploy.

**Blocker, observed in this session.** The Claude Code cloud container
this session runs in cannot reach Posit Connect Cloud. Both
`https://connect.posit.cloud/` and `https://api.connect.posit.cloud/`
were refused by the session's network proxy (HTTP 403, "this session's
network settings don't allow this host"), tried once each at the start
of the session. The container also has no Posit credential and runs
R 4.3.3, while `renv.lock` pins R 4.5.3. So this session can only
publish by pushing to git, and only if Connect Cloud pulls from the
repository (git-backed publishing). A bundle upload from here would need
the network opened, a Posit API key, and a matching R.

Remote Control is not available from a cloud session, so the channel
back to stanpumpR remains this file, as the brief says.

No experiment has been run yet.

### 2026-12-10: Publishing route chosen: git-backed

Steve chose **git-backed publishing**. He creates the content in the
Connect Cloud web UI from this repository, on branch
`connect-cloud-trial`, with automatic republish on push. This session
triggers each redeploy by pushing a trivial commit. Later the same day
Steve allowed `connect.posit.cloud` in this session's network, and it
now answers (HTTP 200). `api.connect.posit.cloud` is still refused, and
the session holds no Posit key, so this session still cannot see the
publish log or the content's state. Those observations come from Steve
or from the Connect Cloud UI.

Docs could not be consulted from here (`docs.posit.co` is refused by the
same proxy). The setup below assumes that a git-backed R app needs a
`manifest.json`. If the UI asks for something else, that is a finding.

What was added to the branch (trial only, nothing on `main`):

- `connect-cloud/app.R`: the shim, `IntegrityAnalysis::run_app()`, with
  an orange `testNote` banner ("Connect Cloud trial copy - not
  production") and a `# trial-marker N` comment line. Bumping that line
  is the trivial change used to force a redeploy.
- `connect-cloud/manifest.json`: written by `rsconnect::writeManifest()`
  on a GitHub runner, using the same recipe as
  `deploy-production.yaml`. That means R 4.5.3, the library restored
  from `renv.lock`, and the package installed from GitHub so the
  manifest records it as `RemoteType: github`.
- `.github/workflows/connect-cloud-manifest.yaml`: the workflow that
  writes that manifest and commits it back. It runs only when the
  workflow itself or `connect-cloud/REGENERATE` changes, so trial-marker
  pushes do not regenerate it. It is to be removed before any merge.
- `.Rbuildignore`: `^connect-cloud$`, so the package build ignores the
  folder.

**Settings for Steve in Connect Cloud:** repository
`StevenLShafer/IntegrityAnalysis`, branch `connect-cloud-trial`,
primary file `connect-cloud/app.R`, and automatic publishing on push
turned on.

### 2026-12-10: manifest.json generated

Workflow run 48462550010 (`connect-cloud-manifest`) succeeded, 2026-12-10T03:12:27Z to 2026-12-10T03:14:10Z
UTC. It committed `connect-cloud/manifest.json` as 46460ae. Contents:
R 4.5.3, appmode `shiny`, 117 packages, about 343 KB.
IntegrityAnalysis 0.2.0 is recorded as `RemoteType: github`,
`StevenLShafer/IntegrityAnalysis` at 652059c. The repository is
public, so Connect Cloud should not need a GitHub token to install it.
Whether Connect Cloud actually installs a GitHub-sourced package is
part of Experiment 1.

Steve has not created the Connect Cloud content yet. This session cannot
create it: it has no browser tools and no Posit credential, and the
Connect Cloud API host is refused. Steve creates it in the web UI.

### 2026-12-10: first publish started; side effect on the shinyapps.io PR app

**Connect Cloud, first publish.** Steve's form: framework Shiny, From
GitHub, repository `StevenLShafer/IntegrityAnalysis`, branch
`connect-cloud-trial`, primary file `connect-cloud/app.R`,
"Automatically publish on push" ON (Connect Cloud's own description: "we
will automatically republish this content when you push to your
branch"). Organization access and public access were both left Disabled.
Content URL in the console:
`connect.posit.cloud/stevenlshafer/content/01a25df6-9ff7-47f4-6a08-e26ce146f9e2`.
Progress shows three steps: Retrieving code → Installing dependencies →
Publishing. Steve's screenshot showed step 1 done and step 2 running,
with log lines at 2026-12-09T17:20:29-10:00 (03:20:29 UTC) from compiling
RcppEigen headers under `/cloud/lib/x86_64-pc-linux-gnu-library/4.5/`.
So Connect Cloud accepted the subfolder primary file and the manifest,
and it compiles at least some packages from source on a first install.
Steve reported it was still installing dependencies some minutes later.
Completion time: pending.

**Consequence for the experiments:** with auto-publish on, *every* push
to this branch republishes, including pushes of this file. So this file
is pushed only together with a deliberate trial-marker change, at a
time recorded here.

**Side effect, not Connect Cloud:** each push to this PR also starts
the repository's `deploy-pr-app` workflow, which deploys
`IntegrityAnalysis_PR_500` to shinyapps.io. After four pushes within a
few minutes, run 48462811306 (commit 30d8f2d) was refused with
"another deploy ... in progress. This is most likely a transient error"
on every attempt from 03:16 to 03:28 UTC, including its one re-run.
The stanpumpR session checked: no stanpumpR deploy was running then (its
last production deploy ran 02:21:28–02:29:44 UTC), and stanpumpR's PR
previews use a separate shinyapps.io account. It reports, from
stanpumpR's own workflow notes, that shinyapps.io serializes deploys
**per application** (HTTP 409). That contradicts the "per ACCOUNT" note
in this repo's `deploy-production.yaml`; this trial did not settle
which is right. The likely cause is `deploy-pr-app.yaml`'s
`cancel-in-progress: true`: GitHub cancelled the earlier runs
mid-upload, which may have left a deploy task open on app 18621507. Not
verified; the shinyapps.io account was not inspected.

### 2026-12-10: first publish completed in about 26 minutes

The full build log is 55 MB, too large for the Drive connector (10 MB
limit). Steve extracted about 690 lines with a PowerShell filter: the
first 30 lines, up to 600 key lines, and the last 60. What follows comes
from that extract; the middle of the install is not visible in it.

- **03:19:35Z** publish request `64a91c0c-…` accepted. Connect Cloud
  clones the branch at the pushed head (30d8f2d).
- **03:19:37Z** "renv environments are not activated in Connect Cloud.
  renv/activate.R has been truncated to avoid accidental usage." So the
  root `.Rprofile`/renv auto-activation is neutralised. Dependencies
  come from `manifest.json`, not `renv.lock`.
- **03:19:40Z** "Connect Cloud is providing the following 108 R
  packages" (prebuilt, at the manifest's versions). The rest of the
  manifest's 117 are compiled from source. The extract shows gdtools,
  tesseract, rpf, RcppParallel and OpenMx, and IntegrityAnalysis itself
  is fetched from GitHub at the manifest's RemoteSha (652059c). So a
  GitHub-sourced package installs fine from a public repo. Compiler
  stderr is logged as `[ERROR]`; that is noise, not failure (e.g.
  OpenMx's ignored `cp *.gcno` "Error 1").
- **03:45:14Z** "Installed OpenMx", the last package and the long pole
  (its compilation runs to 03:44:47).
- **03:45:15Z** runtime: Connect 2026.11.1, R 4.5.3, shiny 1.13.0,
  httpuv 1.6.17, working directory `/cloud/project/connect-cloud`, user
  `connect`.
- **03:45:16Z** "Listening on http://127.0.0.1:41231". The app is
  serving.
- **03:45:44Z** first client connection closed; **03:53:35Z** a new
  SockJS connection (Steve opening the app).

**First publish, request to serving: 25 min 41 s**, almost all of it
compiling the packages Connect Cloud does not provide prebuilt. No
memory, time or size limit was hit. Whether a redeploy reuses the built
library (same manifest) is measured by Experiment 2's first run.

### 2026-12-10: Experiment 2, run 1: **no redeploy happened** (inconclusive)

- **04:00:48Z** pushed `60e66e1` (trial-marker 0 → 1) to
  `connect-cloud-trial`, with "Automatically publish on push" ON.
- At 04:12Z, and again later, the content's Info panel still read
  **"Last deployed: December 9, 2026 at 5:19 PM (commit 30d8f2d)"**, the
  first publish. **The push did not trigger a republish.** The cause was
  not determined; this session cannot read the repository's webhooks or
  GitHub App installations.
- Info panel also shows the instance size: **4 GB memory, 1 CPU**.
- About 04:13Z Steve clicked **Republish** in the console. That replaced
  the app in the console tab with a progress page (steps 1–3 all grey,
  "Waiting for logs…"). Lesson: the app must be watched in its **own
  tab**, because the console's own navigation ends the session.
  Steve then opened the app in a separate tab and loaded a manuscript
  (`ALN-D-26-01365_R1_reviewer.pdf`, extracted: "table page 79, 3
  arm(s)").
- About 04:21Z the progress page still showed nothing started. After a
  refresh the console showed the app (fresh session, as any refresh
  does). Info still read **commit 30d8f2d, 5:19 PM**. The manual
  Republish also did not deploy.
- The separate app tab kept its manuscript, grid and message and did not
  reload. Since no deploy happened, that says nothing about redeploys;
  it only shows the app idle-surviving for several minutes.

**Run 1 result: could not determine.** Neither auto-publish on push nor
a manual Republish produced a new deployment within ~20 minutes.

**What the 04:24 disconnect was: an app crash, not Connect Cloud.**
Steve's separate app tab showed "Disconnected from the server. Reload"
after he edited the grid and clicked Apply Edits & Revalidate. The
console Logs panel (times −10:00) shows:

```
17:53:35  Acquired a SockJS connection ...          (03:53:35Z, Steve's first visit)
18:14:16  Client connection closed / Shiny connection closed   (04:14:16Z: the Republish click navigating the console tab)
18:24:42  Warning: Error in .rowNamesDF<-: invalid 'row.names' length
            100: rhandsontable::hot_to_r
             98: <observer:observeEvent(input$applyEdits)>
18:24:42  Shiny connection closed / Client connection closed
```

So: an unhandled R error in the `applyEdits` observer
(`R/app_server.R`, `hot_to_r()` on the edited grid) ended the session
(04:24:42Z). This is an IntegrityAnalysis bug that would do the same on
shinyapps.io; it is outside this trial and is recorded for a separate
fix. The log also confirms that **no build started** after the push or
the Republish click: there is no build output after the first publish,
and the original worker (PID 3873, started 03:45:15Z) was still the one
serving.

Two further notes for later: the 04:14:16 line pins the Republish click
to the second; and the app process stayed up through the crash (the
error closes the one session, not the worker).

### 2026-12-10, CORRECTION to run 1: the push DID deploy

The Info panel Steve had been reading was **stale** (not refreshed).
After a refresh it reads **"Last deployed: December 9, 2026 at 6:00 PM
(commit 60e66e1)"**, i.e. 04:00Z, the run-1 push. So **auto-publish on
push works**. The "no redeploy happened" conclusions above (run 1, and
"no build started" in the crash note) were drawn from that stale panel
and from a Logs view that may show one deployment's log only. They
are withdrawn until the deployment history and the 60e66e1
deployment's own log are read.

Observations that now need re-reading in that light:
- Steve's Chrome assistant saw a change on the page between 04:05:04
  and 04:05:34Z. Possibly the new version going live, about 4 min after
  the push. If so, the second publish reused the built packages (the
  first took 26 min).
- Steve's original tab (manuscript `ALN-D-26-01970_reviewer` loaded
  ~03:53Z) still showed its grid at ~04:10Z, and the runtime log shows
  that session closing only at 04:14:16Z, when the Republish click
  navigated the tab. If the new version went live at ~04:05, the old
  session survived the redeploy for ~9 minutes. **Not yet established**:
  the session was not exercised after 04:05, so it may have been
  visually intact but disconnected from a live server.

### 2026-12-10: deployment history read; what run 1 actually was

History panel (times −10:00): **#1** 5:19 PM ✓ (first publish);
**#2** 6:00 PM ✓; **#3** 6:14 PM pending (Steve's Republish click);
**#4** 6:28 PM pending (push 2785ae1).

#2 detail: "Successfully published", **Author: Automatic publish**,
Client: System, commit 60e66e1, primary file connect-cloud/app.R,
**Start 6:00 PM, Duration 25 min 6 s**, Ubuntu 22.04, R 4.5.3, Python
3.11, Quarto 1.11.9, 4 GB / 1 CPU.

So:
- **Auto-publish on push works** (#2 was started by the push).
- **A redeploy with an unchanged manifest takes as long as the first
  publish (~25 min).** The compiled packages are *not* reused between
  deployments. #2 went live at about 04:26Z, so the page change the
  Chrome assistant saw at 04:05 was not the switch.
- **Deployments queue one at a time.** #3 (Republish) did not start
  while #2 was running, and #4 waits behind #3. The progress page's
  "Waiting for logs…" at 04:14–04:21 was #3 waiting in the queue, not a
  stall.
- The crash note above stands: the 04:24:42 crash happened on the #1
  instance, before #2 went live.
- **Run 1 is still inconclusive**, for a different reason than first
  written: no session was open when #2 went live (~04:26). The original
  tab had been closed by the console navigation at 04:14:16, and the
  second tab crashed at 04:24:42.

### 2026-12-10 06:40Z: History list, #5–#8

Read from the History panel (times −10:00, UTC in brackets):
**#5** 7:33 PM [05:33Z] ✓; **#6** 8:13 PM [06:13Z] ✓; **#7** 8:15 PM
[06:15Z] grey clock; **#8** 8:25 PM [06:25Z] blue clock.

Likely triggers, by matching times to pushes on `connect-cloud-trial`
(not yet confirmed from each deployment's detail page):
- #6 ↔ 0c9bcb6 **confirmed**: Author Automatic publish, Client System,
  Start 8:13 PM [06:13Z] (no queue wait; #5 had finished ~05:58Z),
  **Duration 25 min 30 s**, so live ≈06:38:30Z. This commit still carries
  the old 117-package manifest (IntegrityAnalysis pinned at 652059c), so
  it still compiled OpenMx.
- #7 ↔ 3064259 **confirmed** (bot: 89-package manifest, no OpenMx):
  Author Automatic publish, created 8:15 PM [06:15Z]. Seen after #6 had
  finished (≈06:38:30Z): header "Publishing in progress" but **Start
  time N/A, Duration N/A**, no OS/R versions yet. So it had not started,
  although #6 was done and History showed #8 with a blue (active?)
  clock.
- #8 ↔ 1d661d4 **confirmed** (contains the 89-package manifest):
  Author Automatic publish, created 8:25 PM [06:25Z], **Start 8:39 PM
  [06:39Z]**, right after #6 finished. Still building at 06:50Z.

**#8 overtook #7.** #7 was created 10 min earlier but had not started
when #8 did. So when deployments pile up, Connect Cloud starts the
*newest* waiting one, not the oldest; an older waiting one is left
showing "Publishing in progress" with Start N/A. Whether #7 ever runs, or
is quietly superseded, is still open. For stanpumpR: a burst of pushes
costs one build after the running one, not one per push.
- #5: **not a push.** Detail page: Author Steven Shafer, Client
  Connect Cloud UI (a manual Republish), commit 2785ae1, Start 7:33 PM
  [05:33Z], **Duration 24 min 39 s**, 4 GB / 1 CPU, R 4.5.3. Same
  117-package manifest as #1–#4.

Open: the Durations of #7–#8; whether #7 is queued or was skipped
(grey vs blue clock); and whether #8 is building the 89-package
manifest. The duration of #8 (or #7) is the first measure of a
redeploy without OpenMx.

Redeploy durations with the 117-package manifest (OpenMx compiled each
time): #1 25 min 41 s, #2 25 min 6 s, #5 24 min 39 s, #6 25 min 30 s. Consistent to
within about a minute, so there is no warm cache between deployments.

### Redeploy run 2 (deployment #8, 89-package manifest)

- 06:51:24Z: Steve reports the app open in its own tab, watching for #8 to
  go live. #8 started 06:39Z (commit 1d661d4).
- 06:52:10Z: Steve: "#8 is live, tab didn't change". No reload, overlay or
  disconnect banner seen. Liveness not yet exercised.
- 06:53:42Z: Steve: "I've loaded the PDF, but I'm not going to do anything."
  Claude in Chrome is watching the tab for "Reload" to appear. From here
  the tab is left idle, which doubles as the start of the idle-timeout
  test (experiment 3). To confirm: whether the PDF load happened after
  #8 went live (≈06:52Z) and was processed by the server.
- 06:55:00Z: Steve: "Loaded the PDF after #8 went live, it processed fine."
  **Run 2 result: the session was not dropped.** A tab opened before #8
  went live, never reloaded, uploaded and processed a PDF afterwards.
  Could not determine whether that session was served by the old
  instance (kept running until the session ends) or moved to the new
  one: both versions show the same banner and behave the same.
- Info panel (06:5xZ): Last deployed 8:39 PM [06:39Z], commit 1d661d4,
  i.e. #8 is the live version; "Last deployed" shows the deployment's
  *start* time, not when it went live. #7 (3064259) was never deployed.
  **#8 duration, estimated:** started 06:39Z, reported live by ~06:52Z,
  so **about 13 min or less** with the 89-package manifest, against
  ~25 min with OpenMx. **Exact: 10 min 21 s** (read from the History
  page by the Claude in Chrome assistant watching the tab), so live
  ≈06:49:21Z.

### Idle timeout (experiment 3): lower bound

- Tab idle since 06:53:42Z (PDF loaded, then untouched), watched by
  Claude in Chrome for "Reload". No Gmail alert by 08:11:25Z, and Steve
  reports "It's still alive!". **An idle session survived at least
  77 min** (shinyapps.io: 15 min). The test was ended deliberately here,
  to use the same idle session for redeploy run 3, so the actual limit
  was not reached. Could not determine whether it is configurable.

### Redeploy run 3 (idle session from run 2)

- 08:11:25Z: pushing the held trial-notes commits to `connect-cloud-trial`
  (docs only; manifest unchanged, 89 packages) to start an automatic
  publish while the idle tab stays open and watched.
- #9 detail: Automatic publish, commit 150f8f0, **Start 10:11 PM
  [08:11Z]**, the same minute as the push (nothing ahead in the queue).
  Expected live ≈08:22Z if it matches #8's 10 min 21 s. #7 still shows
  a clock with no start: it was never run, and nothing cleans it up.
- ~08:20Z: Steve opened History from the watched tab and lost the app
  page ("It's now doing the initial deployment"). **Run 3 produced no
  result.** Redeploy and idle tests move to the session probe
  (branch `connect-cloud-probe`, run overnight from Steve's computer).
