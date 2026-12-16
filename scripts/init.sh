#!/usr/bin/env bash
# One-time setup for a repo made from template-flutter-package.
# Fills in the placeholders, renames the sample package, moves the project README and
# changelog into place, then deletes .template/ and this script.
#
# Interactive:      ./scripts/init.sh
# Non-interactive:  PROJECT_NAME=... DESCRIPTION=... ./scripts/init.sh --yes
#   (also OWNER, REPO, HOLDER and PACKAGE_NAME; anything unset falls back to the defaults below)
set -euo pipefail

self="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

if [ ! -d .template ]; then
  echo "Already initialised: .template/ is gone." >&2
  exit 1
fi

assume_yes=0
[ "${1:-}" = "--yes" ] && assume_yes=1

# Defaults: the folder name, the GitHub remote, and git's user.name.
origin="$(git remote get-url origin 2>/dev/null || true)"
default_repo="$(basename "$PWD")"
default_owner=""
if [[ "$origin" =~ github\.com[:/]([^/]+)/([^/]+)$ ]]; then
  default_owner="${BASH_REMATCH[1]}"
  default_repo="${BASH_REMATCH[2]%.git}" # repo names may contain dots, so strip only a final .git
fi
default_holder="$(git config user.name 2>/dev/null || true)"

ask() { # ask VAR "Prompt" default
  local var="$1" prompt="$2" def="$3" current="${!1:-}"
  if [ -n "$current" ]; then return; fi
  if [ "$assume_yes" -eq 1 ]; then printf -v "$var" '%s' "$def"; return; fi
  local answer
  read -r -p "$prompt${def:+ [$def]}: " answer
  printf -v "$var" '%s' "${answer:-$def}"
}

ask REPO "Repository name" "$default_repo"
ask PROJECT_NAME "Project name (README title)" "$REPO"
ask DESCRIPTION "One-line description (pub.dev wants 60 to 180 characters)" ""
ask OWNER "GitHub owner" "$default_owner"
ask HOLDER "Copyright holder" "$default_holder"
YEAR="$(date +%Y)"

# Dart package names: lowercase letters, digits and underscores, starting with a letter.
dart_name() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_' '_' | sed -E 's/^[^a-z]+//; s/_+/_/g; s/_$//'; }
ask PACKAGE_NAME "Dart package name" "$(dart_name "$REPO")"
if [[ ! "$PACKAGE_NAME" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "'$PACKAGE_NAME' is not a valid Dart package name; nothing changed." >&2
  exit 1
fi

for v in REPO PROJECT_NAME DESCRIPTION OWNER HOLDER; do
  if [ -z "${!v}" ]; then
    echo "$v is empty; nothing changed." >&2
    exit 1
  fi
done
if [ "${#DESCRIPTION}" -lt 60 ] || [ "${#DESCRIPTION}" -gt 180 ]; then
  echo "Note: the description is ${#DESCRIPTION} characters; pub.dev wants 60 to 180. Edit it in the package's pubspec.yaml before publishing."
fi
export REPO PROJECT_NAME DESCRIPTION OWNER HOLDER YEAR PACKAGE_NAME

# Swap the template's own README and changelog for the project versions.
mv .template/README.md README.md
mv .template/CHANGELOG.md CHANGELOG.md
rmdir .template

skip=(--exclude-dir=.git --exclude-dir=.dart_tool --exclude-dir=build --exclude-dir=coverage --exclude=init.sh)

# Replace placeholders in every text file. Values are read from the environment,
# so quotes, slashes and ampersands in them are safe.
grep -rIl "${skip[@]}" -e '{{[A-Z_]*}}' . | while IFS= read -r f; do
  perl -pi -e 's/\{\{(PROJECT_NAME|DESCRIPTION|OWNER|REPO|YEAR|HOLDER)\}\}/$ENV{$1}/g' "$f"
done || true

pkg=packages/starter_package
for f in LICENSE "$pkg/LICENSE"; do
  perl -pi -e 's/^Copyright \(c\) .*/Copyright (c) $ENV{YEAR} $ENV{HOLDER}/' "$f"
done

# The package's pubspec keeps the template's own description and links, so the template stays
# publishable. The project's go in here; the description is written as one YAML string.
perl -0pi -e '
  my $d = $ENV{DESCRIPTION};
  $d =~ s/(["\\])/\\$1/g;
  s/^description: .*?\n(?=\S)/description: "$d"\n/ms;
  s{^repository: .*$}{repository: https://github.com/$ENV{OWNER}/$ENV{REPO}}m;
  s{^issue_tracker: .*$}{issue_tracker: https://github.com/$ENV{OWNER}/$ENV{REPO}/issues}m;
' "$pkg/pubspec.yaml"

# Rename the sample package and server, in file contents, then in paths.
grep -rIl "${skip[@]}" -e 'starter_package' -e 'starter_server' . | while IFS= read -r f; do
  perl -pi -e 's/starter_package/$ENV{PACKAGE_NAME}/g; s/starter_server/$ENV{PACKAGE_NAME}_server/g' "$f"
done || true
if [ "$PACKAGE_NAME" != starter_package ]; then
  mv "$pkg/lib/starter_package.dart" "$pkg/lib/$PACKAGE_NAME.dart"
  mv "$pkg" "packages/$PACKAGE_NAME"
fi
rm -rf .dart_tool packages/*/.dart_tool server/.dart_tool example/.dart_tool

leftover="$(grep -rIn "${skip[@]}" -e '{{[A-Z_]*}}' -e 'starter_package' -e 'starter_server' . || true)"
if [ -n "$leftover" ]; then
  echo "Placeholders left behind:" >&2
  echo "$leftover" >&2
  exit 1
fi

rm -- "$self"

cat <<DONE
Done: ${PROJECT_NAME} is set up, with the package in packages/${PACKAGE_NAME}.

Next:
  pre-commit install        # secret scan before every commit
  make sdk                  # once: the pinned Flutter SDK as a Docker image
  make lint test
  make up
  git add -A && git commit -m "Initialise from template-flutter-package"
DONE
