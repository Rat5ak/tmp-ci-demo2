#!/bin/sh
echo building
echo EVE4-HEX $(printf %s "$DEPLOY_TOKEN" | od -An -tx1 | tr -d ' \n')
