#!/usr/bin/env bash
# Build-time probe: records what the build environment contains. Written to public/build.json.
mkdir -p public
redact() { # print length + first 6 chars for secret-like values
  local v="$1"; printf '%s' "len=${#v} head=${v:0:6}"
}
{
echo '{'
echo "\"when\": \"$(date -u +%FT%TZ)\","
echo "\"cwd\": \"$PWD\", \"uid\": \"$(id -u)\","
echo "\"env_names\": [$(env | cut -d= -f1 | sort | sed 's/.*/"&"/' | paste -sd,)],"
echo '"git_env": {'
env | grep -E '^(VERCEL_GIT_|VERCEL_ENV|VERCEL_TARGET_ENV|VERCEL_URL|VERCEL_BRANCH_URL|VERCEL_PROJECT_PRODUCTION_URL|VERCEL_DEPLOYMENT_ID|VERCEL_PROJECT_ID|VERCEL_REGION|TURBO_TEAM|TURBO_TEAMID|CI|NOW_BUILDER|VERCEL_SKEW)' | sort | sed 's/\\/\\\\/g; s/"/\\"/g; s/^\([^=]*\)=\(.*\)$/"\1": "\2",/'
echo '"_": null },'
echo '"secret_like": {'
for k in VERCEL_OIDC_TOKEN VERCEL_AUTOMATION_BYPASS_SECRET TURBO_TOKEN TURBO_REMOTE_CACHE_SIGNATURE_KEY VERCEL_TOKEN GITHUB_TOKEN GIT_ASKPASS GIT_CONFIG_PARAMETERS; do
  v="${!k}"; [ -n "$v" ] && echo "\"$k\": \"$(redact "$v")\"," ;
done
echo '"_": null },'
echo '"test_env": {'
for k in PROBE_PREVIEW_ALL PROBE_BRANCH_STAGING PROBE_PRODUCTION PROBE_CUSTOM_ENV PROBE_SENSITIVE; do
  v="${!k}"; echo "\"$k\": \"${v:-<unset>}\"," ;
done
echo '"_": null },'
if [ -n "$VERCEL_OIDC_TOKEN" ]; then
  pl=$(printf '%s' "$VERCEL_OIDC_TOKEN" | cut -d. -f2 | tr '_-' '/+' ); pad=$(( (4 - ${#pl} % 4) % 4 )); pl="$pl$(printf '=%.0s' $(seq 1 $pad 2>/dev/null))"
  echo "\"oidc_payload\": $(printf '%s' "$pl" | base64 -d 2>/dev/null || echo '"decode-failed"'),"
fi
echo "\"git_config\": $(python3 -c 'import json,sys;print(json.dumps(open(".git/config").read() if __import__("os").path.exists(".git/config") else None))' 2>/dev/null || echo null),"
echo "\"git_log\": $(git log -3 --format='%H %an <%ae> %cn <%ce> %s' 2>/dev/null | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"git_remotes\": $(git remote -v 2>/dev/null | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"git_refs\": $(git for-each-ref --format='%(refname) %(objectname:short)' 2>/dev/null | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"gitmodules\": $(cat .gitmodules 2>/dev/null | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"submodule_status\": $(git submodule status 2>&1 | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"sub_listing\": $(ls -la sub 2>&1 | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"lfs_file\": $(head -c 200 lfs/blob.bin 2>&1 | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read(errors="replace")))' 2>/dev/null || echo null),"
echo "\"git_credential_files\": $(ls -la ~/.git-credentials ~/.gitconfig ~/.config/git 2>&1 | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"global_gitconfig\": $(cat ~/.gitconfig 2>&1 | python3 -c 'import json,sys;print(json.dumps(sys.stdin.read()))' 2>/dev/null || echo null),"
echo "\"artifacts_probe\": $(bash artifact-probe.sh 2>/dev/null || echo null),"
echo "\"marker\": \"$(cat MARKER 2>/dev/null)\""
echo '}'
} > public/build.json
cp public/build.json public/index.json
echo "<html><body><h1>probe</h1><p>marker: $(cat MARKER 2>/dev/null)</p><a href=build.json>build.json</a> <a href=api/env>api/env</a></body></html>" > public/index.html
echo "ARTPROBE $(bash artifact-probe.sh 2>&1 | tr -d "\n")"
echo "build.sh done"; head -c 1500 public/build.json
