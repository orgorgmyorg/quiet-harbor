#!/usr/bin/env bash
red() { sed -E 's/((TOKEN|SECRET|KEY)[^=]*=)(.{6}).*/\1\3<redacted>/'; }
echo "== task env names: $(env | cut -d= -f1 | sort | tr '\n' ' ')"
env | grep -E '^(PROBE_|VERCEL_(ENV|DEPLOYMENT|OIDC|GIT_COMMIT_REF|ARTIFACTS))' | red | sort
own=$(echo "${VERCEL_DEPLOYMENT_URLS:-{}}" | tr -d '{} "' | cut -d: -f2)
[ -n "$own" ] && echo "-- own $own: $(curl -sS -m 20 -o /tmp/o -w '%{http_code}' https://$own/api/env) $(head -c 300 /tmp/o | tr '\n' ' ')"
echo "-- ls-remote base from task: $(GIT_TERMINAL_PROMPT=0 timeout 20 git ls-remote https://github.com/orgorgmyorg/quiet-harbor.git 2>&1 | head -1)"
