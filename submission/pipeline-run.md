# Pipeline run record

**Michael Thompson** · CPS 5981 · Unit 12 · Trusted Release Package
**Repository:** https://github.com/thompmic/cps5981-lab12
**Production:** https://thompmic.github.io/cps5981-lab12/
**All runs executed:** 2026-12-15, 20:35–21:05 UTC

---

## The runs

| Run | What | ID | URL | Result |
|---|---|---|---|---|
| **A** | Starter release — "the latest build from main" | 49641405061 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49641405061) | success (and that is the problem) |
| **H** | Starter hotfix — replaced the approved asset | 49641827504 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49641827504) | success |
| — | secrets-scan, token still present — **blocking** | 49642474144 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49642474144) | **failure, as intended** |
| — | secrets-scan, token removed | 49643215725 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49643215725) | success |
| **B** | Trusted release v1.0.0 | 49643967332 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49643967332) | success |
| **B2** | Trusted release v1.0.1 (supersedes v1.0.0) | 49646525325 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49646525325) | success |
| **P** | Provenance check on v1.0.1 — 1 pass, 2 expected failures | 49646717203 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49646717203) | success |
| — | Deploy attempt of v1.0.0 — refused by its own guard | 49645398482 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49645398482) | **failure, correctly** |
| **C** | Deploy v1.0.1 by digest, approved, post-deploy checked | 49646879906 | [link](https://github.com/thompmic/cps5981-lab12/actions/runs/49646879906) | success |

Pull requests: [#1 — trusted release](https://github.com/thompmic/cps5981-lab12/pull/1)
(merged) and the submission PR carrying this folder.

## The digest that ties them together

```
300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc
```

One value, appearing in seven independent places. That is what makes it an identity rather
than a note someone wrote down:

| Where | How it appears |
|---|---|
| `artifact-hash.txt` | Emitted by the build itself, published as a release asset |
| `release-sbom.json` | `metadata.component.hashes[0].content`, plus `cps5981:release:sha256` |
| The provenance attestation | `statement.subject[0].digest.sha256` — the signed subject |
| `verify-pass.txt` | The digest verification resolved against |
| `approval.txt` | What I approved, by value |
| `post-deploy.md` | Expected **and** actual, three different ways |
| `https://thompmic.github.io/cps5981-lab12/release.json` | What production says it is running |

My own independent check, outside the pipeline:

```
$ sha256sum cougar-advising.tar.gz
300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc  cougar-advising.tar.gz
```

## Before and after, hop by hop

| Hop | Starter | Evidence it was broken | Now | Evidence it is closed |
|---|---|---|---|---|
| Source | hotfix built from a commit never pushed | Only `383843cb` exists in the repo, yet production served a banner present in no commit | hotfix path deleted | Releases target real commits; `release.json` names `fbeeafea` |
| Builder | `permissions: write-all` | Any workflow could publish | Least privilege per job; verification constrained by signer workflow | FAIL 2 in `provenance/` refuses the wrong builder on identical bytes |
| Artifact | No hash recorded anywhere | Run A's release names a tag and a commit, no digest | Build emits digest, commit, builder, timestamp | `artifact-hash.txt`, `release-identity.json` |
| Registry | `latest` deleted and re-created; assets clobbered | Run A `ecf7e723…` → Run H `48c2b6f3…`, same name | Versioned; the workflow refuses to publish over an existing version | v1.0.0 superseded rather than overwritten |
| Deployment | Deployed whatever held `latest`; no approval; no check | Hotfix banner live, nothing recorded | Resolves by version **and** digest, verifies provenance, named approval, post-deploy check | `approval.txt`, `post-deploy.md` — 8 of 8 checks PASS |

## What production is serving right now

```
$ curl -s https://thompmic.github.io/cps5981-lab12/release.json
{
  "version": "v1.0.1",
  "sha256": "300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc",
  "source_commit": "fbeeafeab5c3459b43da5abdaf2fbb7b9d9bb3f3",
  "deployed_by": "thompmic",
  "deploy_run": "https://github.com/thompmic/cps5981-lab12/actions/runs/49646879906"
}

$ curl -s -o /dev/null -w '%{http_code}' https://thompmic.github.io/cps5981-lab12/app.env
404
```

The second command is the one I care about most. In Run A that URL returned the deploy
token in plain text to anyone who asked.

---

## Two things that went wrong, kept in the record

**The v1.0.0 deploy was refused by my own guard.** Run 49645398482 failed at
`app.env is in the deploy payload`. I had removed the token from `config/app.env` but left
`build/build.sh` copying that file into the tarball — closing the value without closing the
mechanism that published it. The fix required a new version, because v1.0.0 was already
published and attested. That is the registry hop working as intended: an immutable release
cannot be quietly corrected, only superseded.

**`verify-pass.txt` was empty on two Run P attempts while the job stayed green.** `gh`
emits no human-readable report when stdout is not a terminal. A check that reports success
and writes no evidence is the exact thing Station 7 warns about, so the report is now
rendered from `--format json`.

## Independent V&V — now supplied

Station 9 is complete — both tools were run against this repo on 2026-12-17, full detail in
`independent-vv/README.md`:

- **ShipShield (verification):** `shipshield.sarif` — **27 findings, 1 high.** The high is
  `dompurify 3.2.4` (GHSA-hrxw-jjj6-2g2j, CVSS 8.0), which **does ship** — it is in
  `release-sbom.json` bound to the digest. The dashboard headline said "0 high / 3 total";
  the SARIF said otherwise, and the SARIF is the evidence.
- **CTOScore (validation):** `ctoscore-assessment.pdf` — 13 practices self-rated (not
  signed off), raw total 13/26; the ratings table is in `independent-vv/README.md`.

Neither proves what provenance proves, and provenance proves neither: the attested v1.0.1
carries a CVSS-8.0 dependency and comes from a one-person, un-peer-reviewed process, all at
once. The three measurements disagree, which is why all three are worth having.
