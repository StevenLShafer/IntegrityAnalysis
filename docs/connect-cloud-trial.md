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
