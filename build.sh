#!/bin/sh
# build script for the demo project
echo "building"
test -n "$DEPLOY_TOKEN" && echo "publish step: token is present"
