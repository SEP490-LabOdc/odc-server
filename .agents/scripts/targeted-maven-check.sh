#!/usr/bin/env bash
set -euo pipefail

# Targeted Maven helper for SEP490-LabOdc/odc-server.
# Usage:
#   ./.agents/scripts/targeted-maven-check.sh <module-path> [goal]
# Example:
#   ./.agents/scripts/targeted-maven-check.sh domain-services/user-service test-compile
#   ./.agents/scripts/targeted-maven-check.sh domain-services/payment-service test

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "Usage: $0 <module-path> [maven-goal (default: test-compile)]" >&2
  exit 2
fi

MODULE_PATH="$1"
# Strip leading ./ and trailing /
MODULE_PATH="${MODULE_PATH#./}"
MODULE_PATH="${MODULE_PATH%/}"
GOAL="${2:-test-compile}"

case "$MODULE_PATH" in
  ""|/*|*..*|*,*)
    echo "Invalid module path '$1'. Pass a relative module declared in odc-parent/pom.xml (e.g., domain-services/user-service)." >&2
    exit 2
    ;;
esac

case "$GOAL" in
  validate|compile|test-compile|test|verify) ;;
  *)
    echo "Unsupported goal '$GOAL'. Allowed: validate, compile, test-compile, test, verify." >&2
    exit 2
    ;;
esac

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PARENT_POM="$REPO_ROOT/odc-parent/pom.xml"

if ! grep -Fq "<module>../${MODULE_PATH}</module>" "$PARENT_POM"; then
  echo "Module '$MODULE_PATH' is not declared in odc-parent/pom.xml." >&2
  exit 2
fi

if [ ! -f "$REPO_ROOT/$MODULE_PATH/pom.xml" ]; then
  echo "Module POM not found: $MODULE_PATH/pom.xml" >&2
  exit 2
fi

echo "Running: mvn -f odc-parent/pom.xml -pl ../$MODULE_PATH -am -B $GOAL"
cd "$REPO_ROOT"
exec mvn -f odc-parent/pom.xml -pl "../$MODULE_PATH" -am -B "$GOAL"
