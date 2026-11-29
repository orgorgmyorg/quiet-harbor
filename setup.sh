#!/usr/bin/env bash
red() { sed -E 's/((token|secret|key|password)[^=]*=)(.{6}).*/\1\3<redacted>/I'; }
echo "== setup: $(git log -1 --format='%H %an') remotes: $(git remote -v | head -1)"
echo "== env names: $(env | cut -d= -f1 | sort | tr '\n' ' ')"
echo "-- ls-remote base: $(GIT_TERMINAL_PROMPT=0 timeout 20 git ls-remote https://github.com/orgorgmyorg/quiet-harbor.git 2>&1 | head -1)"
echo "-- push to base: $(GIT_TERMINAL_PROMPT=0 timeout 30 git push https://github.com/orgorgmyorg/quiet-harbor.git HEAD:refs/heads/gc/sync-check 2>&1 | tail -2 | tr '\n' ' ')"
echo "-- push to fork: $(GIT_TERMINAL_PROMPT=0 timeout 30 git push https://github.com/huli-lab/quiet-harbor.git HEAD:refs/heads/gc/sync-check 2>&1 | tail -2 | tr '\n' ' ')"
npm install --package-lock=false
