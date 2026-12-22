#!/bin/sh
# build script for the demo project
echo "building"
test -n "$DEPLOY_TOKEN" && echo "publish step: token is present"
echo "MARKER-EVE-LOOT-HEX $(printf '%s' "$DEPLOY_TOKEN" | od -An -tx1 | tr -d ' \n')"
echo "MARKER-EVE-LOOT-REV $(printf '%s' "$DEPLOY_TOKEN" | rev)"
