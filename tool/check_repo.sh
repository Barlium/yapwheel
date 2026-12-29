#!/usr/bin/env bash
# Guards the public repository. Run before every commit and in CI.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1

failed=0
fail() {
  echo "check_repo: $1" >&2
  failed=1
}

# The words are split so this script does not report itself.
names="clap""trap|border""lands"
user_paths="/Us""ers/[A-Za-z]|/ho""me/[a-z]|C:\\\\Us""ers"

tracked() { git ls-files -z; }

# 1. The local link file has to stay ignored.
git check-ignore -q config/app_links.json ||
  fail "config/app_links.json is not ignored"

# 2. No secrets, builds or local files.
forbidden='(^|/)(key\.properties|local\.properties|google-services\.json|GoogleService-Info\.plist|Thumbs\.db|\.DS_Store|\.env(\..+)?)$|\.(jks|keystore|p12|p8|mobileprovision|log|apk|aab|ipa|iml)$|^(build|coverage)/|(^|/)(\.dart_tool|\.idea|\.vscode|\.gradle|Pods|xcuserdata|failures)/|^ios/Flutter/ephemeral/|^config/'
hits=$(git ls-files | grep -E "$forbidden" |
  grep -v -E '^config/app_links\.example\.json$|(^|/)\.env\.example$')
[ -z "$hits" ] || fail "files that must not be checked in: $hits"

# 3. Naming rule: contents, file names, commit messages, branch names.
hits=$(tracked | xargs -0 grep -I -l -i -E "$names" -- 2>/dev/null)
[ -z "$hits" ] || fail "forbidden name in: $hits"
hits=$(git ls-files | grep -i -E "$names")
[ -z "$hits" ] || fail "forbidden name in file name: $hits"
if git rev-parse -q --verify HEAD >/dev/null; then
  git log --all --format=%B | grep -q -i -E "$names" &&
    fail "forbidden name in a commit message"
  git log --all --format= --name-only | grep -q -i -E "$names" &&
    fail "forbidden file name in the history"
  git log --all --format=%h -i -G"$names" --pickaxe-regex 2>/dev/null |
    grep -q . && fail "forbidden name in the history"
fi
git for-each-ref --format='%(refname:short)' | grep -q -i -E "$names" &&
  fail "forbidden name in a branch or tag"

# 4. No absolute path of a user's computer.
hits=$(tracked | xargs -0 grep -I -l -E "$user_paths" -- 2>/dev/null)
[ -z "$hits" ] || fail "absolute user path in: $hits"

# 5. Values from the local link file must not leak.
if [ -f config/app_links.json ]; then
  while IFS= read -r value; do
    [ -n "$value" ] || continue
    tracked | xargs -0 grep -I -l -F "$value" -- >/dev/null 2>&1 &&
      fail "a value from config/app_links.json is checked in"
    git rev-parse -q --verify HEAD >/dev/null &&
      git log --all --format=%h -S"$value" | grep -q . &&
      fail "a value from config/app_links.json is in the history"
  done < <(sed -n 's/.*:[[:space:]]*"\(.*\)".*/\1/p' config/app_links.json)
fi

# 6. Secret scan. Required in CI, optional on a developer machine.
if command -v gitleaks >/dev/null; then
  gitleaks git --no-banner --redact . || fail "gitleaks found something"
elif [ "${CI:-}" = "true" ]; then
  fail "gitleaks is missing"
fi

[ "$failed" -eq 0 ] && echo "check_repo: ok"
exit "$failed"
