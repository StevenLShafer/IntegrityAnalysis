# Connect Cloud trial shim (branch connect-cloud-trial only; see
# docs/connect-cloud-trial.md). Same app as the production shim: the whole
# app lives in the IntegrityAnalysis package, which manifest.json records
# as a GitHub-sourced dependency. Connect Cloud publishes this directory.
#
# Deploy trigger (trial only; change this line to force a redeploy):
# trial-marker 0
IntegrityAnalysis::run_app(testNote = "Connect Cloud trial copy - not production")
