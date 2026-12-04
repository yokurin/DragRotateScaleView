#!/bin/bash
set -euo pipefail

task_repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
task_scheme_json="$(mktemp "${TMPDIR:-/tmp}/dragrotate-schemes.XXXXXX")"
trap 'rm -f "$task_scheme_json"' EXIT
cd "$task_repo_root"

# Explicitly use the package workspace. Xcode's aggregate package test scheme
# can differ from the library product's scheme; log and inspect the actual list.
xcodebuild -workspace . -list -json > "$task_scheme_json"
cat "$task_scheme_json"
task_scheme="$(python3 - "$task_scheme_json" <<'PY'
import json
import sys

with open(sys.argv[1]) as source:
    listing = json.load(source)
schemes = {
    scheme
    for section in listing.values()
    if isinstance(section, dict)
    for scheme in section.get("schemes", [])
}
for candidate in ("DragRotateScaleView-Package", "DragRotateScaleView"):
    if candidate in schemes:
        print(candidate)
        break
else:
    raise SystemExit("No DragRotateScaleView package scheme found: " + repr(sorted(schemes)))
PY
)"

if [[ -n "${DRAGROTATESCALEVIEW_TEST_DESTINATION:-}" ]]; then
  task_destination="$DRAGROTATESCALEVIEW_TEST_DESTINATION"
elif [[ -n "${IOS_SIMULATOR_UDID:-}" ]]; then
  task_destination="platform=iOS Simulator,id=$IOS_SIMULATOR_UDID"
else
  task_destination='platform=iOS Simulator,name=iPhone 16,OS=18.5'
fi

xcodebuild test \
  -workspace . \
  -scheme "$task_scheme" \
  -destination "$task_destination" \
  -parallel-testing-enabled NO \
  -enableCodeCoverage YES \
  CODE_SIGNING_ALLOWED=NO \
  IPHONEOS_DEPLOYMENT_TARGET=12.0
