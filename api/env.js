// Runtime probe: env subset plus request headers (to observe OIDC tokens sent by Vercel CI / trusted sources).
module.exports = (req, res) => {
  const e = process.env;
  const red = v => (v ? `len=${v.length} head=${v.slice(0, 6)}` : null);
  const dec = t => { try { const p = t.split('.')[1]; return JSON.parse(Buffer.from(p.replace(/-/g,'+').replace(/_/g,'/'), 'base64').toString()); } catch (_) { return null; } };
  const h = req.headers || {};
  const out = {
    when: new Date().toISOString(),
    marker: e.PROBE_MARKER || null,
    git: Object.fromEntries(Object.entries(e).filter(([k]) => k.startsWith('VERCEL_GIT_') || ['VERCEL_ENV','VERCEL_TARGET_ENV','VERCEL_URL','VERCEL_BRANCH_URL','VERCEL_PROJECT_PRODUCTION_URL','VERCEL_DEPLOYMENT_ID'].includes(k))),
    test_env: { PROBE_PREVIEW_ALL: e.PROBE_PREVIEW_ALL, PROBE_BRANCH_STAGING: e.PROBE_BRANCH_STAGING, PROBE_PRODUCTION: e.PROBE_PRODUCTION, PROBE_CUSTOM_ENV: e.PROBE_CUSTOM_ENV, PROBE_SENSITIVE: e.PROBE_SENSITIVE },
    secret_like: { VERCEL_AUTOMATION_BYPASS_SECRET: red(e.VERCEL_AUTOMATION_BYPASS_SECRET), VERCEL_OIDC_TOKEN: red(e.VERCEL_OIDC_TOKEN) },
    req_headers: Object.fromEntries(Object.entries(h).filter(([k]) => /oidc|trusted|authorization|bypass|x-vercel-(id|ip|proxy|sc|protection)/i.test(k)).map(([k,v]) => [k, /token|authorization/i.test(k) ? { red: red(String(v)), payload: dec(String(v).replace(/^Bearer /,'')) } : v])),
    env_names: Object.keys(e).sort(),
  };
  res.setHeader('content-type', 'application/json');
  res.status(200).send(JSON.stringify(out, null, 1));
};
