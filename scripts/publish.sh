#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG_NAME="platform_os"

MODE="dry-run"
CREATE_TAG=false
PUSH_REMOTE=false
SKIP_CHECKS=false
AUTO_YES=false

log() { printf '\n[%s] %s\n' "$(date '+%H:%M:%S')" "$1"; }
die() { printf 'Error: %s\n' "$1" >&2; exit 1; }
read_version() { awk '/^version:[[:space:]]*/ { print $2; exit }' "$1"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) MODE="dry-run"; shift ;;
    --publish) MODE="publish"; shift ;;
    --tag) CREATE_TAG=true; shift ;;
    --push) PUSH_REMOTE=true; shift ;;
    --skip-checks) SKIP_CHECKS=true; shift ;;
    -y|--yes) AUTO_YES=true; shift ;;
    -h|--help)
      echo "Usage: scripts/publish.sh [--dry-run|--publish] [--tag] [--push] [--skip-checks] [-y]"
      exit 0
      ;;
    *) die "Unknown argument: $1" ;;
  esac
done

cd "$ROOT_DIR"
VERSION="$(read_version "$ROOT_DIR/pubspec.yaml")"

if [[ "$MODE" == "publish" ]]; then
  [[ -z "$(git status --porcelain)" ]] || die "Git working tree is dirty."
  if [[ "$AUTO_YES" == false ]]; then
    read -r -p "Publish ${PKG_NAME} (${VERSION}) to pub.dev? (y/N): " confirm
    [[ "$confirm" == "y" || "$confirm" == "Y" ]] || exit 0
  fi
fi

if [[ "$SKIP_CHECKS" == false ]]; then
  log "Running pre-flight checks"
  flutter pub get
  dart format --output=none --set-exit-if-changed lib test example/lib example/test
  flutter analyze --fatal-infos --fatal-warnings lib test
  flutter test
  (cd "$ROOT_DIR/example" && flutter pub get && flutter analyze --fatal-infos --fatal-warnings && flutter test)
fi

if [[ "$MODE" == "dry-run" ]]; then
  log "Dry-run: ${PKG_NAME} (${VERSION})"
  flutter pub publish --dry-run
else
  log "Publishing: ${PKG_NAME} (${VERSION})"
  set +e
  out="$(flutter pub publish --force 2>&1)"
  status=$?
  set -e
  printf '%s\n' "$out"

  if [[ $status -eq 0 ]]; then
    log "${PKG_NAME} (${VERSION}) published to pub.dev."
  elif [[ "$out" == *"already exists"* ]]; then
    log "${PKG_NAME} (${VERSION}) already exists; skipping."
  else
    die "Publish failed for ${PKG_NAME} (${VERSION}) (exit $status)."
  fi

  if [[ "$CREATE_TAG" == true ]]; then
    tag="v${VERSION}"
    git rev-parse "$tag" >/dev/null 2>&1 || git tag -a "$tag" -m "Release ${PKG_NAME} ${VERSION}"
  fi

  if [[ "$PUSH_REMOTE" == true ]]; then
    branch="$(git rev-parse --abbrev-ref HEAD)"
    git push origin "$branch" --follow-tags
  fi
fi
