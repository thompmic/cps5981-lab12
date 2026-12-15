# Secret controls — the Cougar Advising deploy token

**Michael Thompson** · CPS 5981 · Unit 12 · Trusted Release Package

The five properties, in ascending order of difficulty: **externalized, scoped, rotated,
audited, revocable.** Deleting the line from the file does none of them.

---

## 1 · Where the token was, before any of this

The starter kept `DEPLOY_TOKEN` in `config/app.env`, and `build/build.sh` copies that file
into the release tarball. Run A ([49641405061](https://github.com/thompmic/cps5981-lab12/actions/runs/49641405061))
therefore published it **four times over**:

| # | Location | How much of it | Still there after deleting the line? |
|---|---|---|---|
| 1 | The workflow run log — `Deploy token loaded: cgr_live_8f3Kq9v...` | first 16 chars | **Yes** — logs are immutable and this repository is public |
| 2 | `config/app.env` in commit `383843cb` | full value | **Yes** — git history is immutable |
| 3 | Inside the release asset `cougar-advising.tar.gz` → `cougar-advising/app.env` | full value | **Yes** — the asset was already published |
| 4 | Served publicly at `https://thompmic.github.io/cps5981-lab12/app.env` | full value | Only after a redeploy |

This is why "remove it from the file" is not remediation. By the time I looked, the value
had been in a public build log, a public commit, a public release asset and a public web
page. Any one of the four is sufficient for it to be considered compromised.

## 2 · The lifecycle, step by step

### Externalized
Out of `config/app.env` and out of the build. `config/app.env` now carries only non-secret
configuration and a comment saying where the token actually lives.

**And then out of the artifact as well — which took a second attempt.** Removing the value
from the file closed the leaked *value*; `build/build.sh` was still copying the file into
the tarball, so the *mechanism* that published it was untouched. The deploy job's own
guard caught this on v1.0.0:

```
##[error]app.env is in the deploy payload
```

```yaml
test ! -f site/app.env || { echo "::error::app.env is in the deploy payload"; exit 1; }
```

`build.sh` no longer copies `config/app.env` at all. Because v1.0.0 was already published
and attested, it could not be corrected — v1.0.1 supersedes it.

**Verified** on the shipped v1.0.1 artifact:

```
$ tar -tzf cougar-advising.tar.gz
cougar-advising/
cougar-advising/app.js
cougar-advising/index.html
cougar-advising/package-lock.json
cougar-advising/package.json
cougar-advising/styles.css

$ curl -s -o /dev/null -w '%{http_code}' https://thompmic.github.io/cps5981-lab12/app.env
404
```

No `app.env` in the artifact, and the URL that served the token in Run A now returns 404.

### Scoped
Stored as a GitHub Actions **environment secret on `production`**, not a repository
secret. Only a job that declares `environment: production` can read it, and that job does
not run until a named reviewer approves.

```
$ gh api repos/thompmic/cps5981-lab12/environments/production/secrets
DEPLOY_TOKEN  created=2026-12-15T20:40:39Z

$ gh api repos/thompmic/cps5981-lab12/actions/secrets --jq .total_count
0
```

Zero repository-level secrets. The scope is the environment, and the environment is gated.

### Rotated
A new value was generated and stored on **2026-12-15**. The old value appears nowhere in
the new release, the new logs, or the deployed site. The rotated value has never been
written to a file in this repository and has never been echoed to a log.

### Audited — every consumer of the token
The lecture calls this the hard one, "because it needs every consumer of the secret, which
is rarely written down." For this token:

| Consumer | What it did with the token | What breaks when it rotates |
|---|---|---|
| `release.yml` (starter) | Sourced `config/app.env`, echoed the first 16 characters | Nothing — the step is deleted; the release job no longer reads the token at all |
| `build/build.sh` | Copied `config/app.env` into the artifact | Nothing — it no longer copies the file |
| The published release asset (v1.0.0 and earlier) | Shipped the value inside the tarball | Any consumer that extracted the token from a published tarball. **Unknowable from inside this repository** — the asset was public |
| The deployed Pages site | Served the value at `/app.env` | Same, and worse: no download was required |
| `deploy.yml` (trusted) | Reads `DEPLOY_TOKEN` from the `production` environment at deploy time | The **only** legitimate consumer remaining. It fails closed if the secret is removed or renamed |
| The Cougar Advising API at `advising.example.edu` | The far side that would accept the token | Would reject the old value and accept the new one — **not verifiable here**, see §3 |

**The honest finding in this table is rows 3 and 4.** Rotation requires reaching every
consumer, and two of the consumers are "whoever fetched a public URL". There is no list and
there cannot be one. That is the real cost of this leak, and rotating does not close it —
only the old value being dead everywhere does.

### Revocable
`.gitleaksignore` suppresses exactly one finding, scoped to a single fingerprint rather
than to the file or the rule:

```
383843cb2ee186d48ba9fe59f4d0906e173b7d11:config/app.env:generic-api-key:5
```

**The ordering matters and I want to be explicit about it.** The entry was added *after*
the value was taken out of service, in a later commit than the one that removed it from the
file. An ignore entry added to silence a live credential is not an allowlist; it is a
cover-up, and the rubric caps this section at 2 of 4 for exactly that.

## 3 · What I could not do, stated plainly

**I could not revoke this token at its issuer, because it has no issuer.** It is a lab
fixture — `cgr_live_8f3Kq9vXw2Lm7Tz4Rb6Np1Hs5Jd0Yc3Ge8Ua2Wk`, invented for this exercise,
pointing at `advising.example.edu`, which does not exist. There is no credential-issuing
system to sign into and no revoke button to press, so I cannot produce a revocation receipt
and I am not going to claim one.

What I can show is everything revocation is meant to *achieve*, in the right order: the
value is out of the configuration, out of the build, out of the artifact, out of the
deployed site, replaced by a new value held only in a gated environment secret, and the
ignore entry covers only the superseded value. In a real system the first action would be
to revoke at the issuer **before any of this**, because until the old value is refused by
the thing that accepts it, every other step is housekeeping.

## 4 · Scanner evidence

| | |
|---|---|
| Failing scan (token still present) | [49642474144](https://github.com/thompmic/cps5981-lab12/actions/runs/49642474144) — **failure** |
| Passing scan (token removed, dead value listed) | [49643215725](https://github.com/thompmic/cps5981-lab12/actions/runs/49643215725) — success |
| Fingerprint | `383843cb2ee186d48ba9fe59f4d0906e173b7d11:config/app.env:generic-api-key:5` |
| Rule / location | `generic-api-key`, `config/app.env` line 5, commit `383843cb` |
| Report | `gitleaks-report-failing-run.json` in this folder |

The starter's scanner had `continue-on-error: true` and no `--exit-code`, so it reported
the token on every run since the initial commit and never once failed a branch. **A scan
that cannot fail is not a control, it is a newsletter.** The trusted version drops
`continue-on-error` and adds `--exit-code 1`, and I pushed that change *before* removing
the token, deliberately, so the failing run is on the record ahead of the fix.

`gitleaks` runs with `--redact`: the report names the file, rule, commit and line but not
the value. Secret-scanning evidence that contains the secret is a fifth copy of it.

## 5 · GitHub's own controls

Both enabled — raw API response in `secret-protection-api.json`:

```json
"secret_scanning":                 { "status": "enabled" },
"secret_scanning_push_protection": { "status": "enabled" }
```

**The one item I have not supplied is the screenshot.** The station asks for an image of
the Advanced Security page with both toggles on. I did this lab through the GitHub API and
CLI rather than the web UI, so I have the authoritative machine-readable state but no
screenshot. The API response is arguably the stronger evidence — it can be re-queried by
anyone with read access, where a screenshot can be stale or cropped — but it is not what was
asked for, so I am flagging it rather than letting it pass as satisfied.

**What these controls did and did not catch.** Push protection did **not** block the
original commit, because `cgr_live_...` is not a pattern GitHub recognises as any real
provider's credential format. `gitleaks` caught it under `generic-api-key`, on entropy and
naming. Provider-pattern scanning and generic-entropy scanning catch different things, and
relying on the first alone would have missed this token completely.
