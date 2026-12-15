# Trusted Release Package — submission

**Michael Thompson** · CPS 5981 Software Assurance · Unit 12
**Repository:** https://github.com/thompmic/cps5981-lab12
**Production:** https://thompmic.github.io/cps5981-lab12/
**Release under examination:** **v1.0.1** ·
`sha256:300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc`

> **Can I prove that what is running is what I approved?**
> Yes, for the bytes. `post-deploy.md` shows production's own `release.json`, the live
> tarball and all five live files hashing to the digest I approved in `approval.txt`,
> which is the digest signed in `provenance/verify-pass.txt`, which is the digest the
> build emitted in `artifact-hash.txt`.
> **No, for where those bytes came from.** The source hop is unverified. That is Memo 12.

---

## What is here

| Path | What it is | Rubric |
|---|---|---|
| `secret-controls/` | The token's full lifecycle, the blocking scanner, GitHub's own controls | 4 |
| `artifact-hash.txt` | The release asset, unchanged — the digest the build emitted | 3 |
| `release-sbom.json` | The release asset, unchanged — bound to that digest and attested | 3 |
| `provenance/` | One passing verification, two failing ones, and what each proves | 5 |
| `post-deploy.md` | Production checked after deploy — 8 of 8 PASS | 3 |
| `approval.txt` | Who approved, what they approved, when | — |
| `pipeline-run.md` | Runs A, H, B, B2, P and C by ID and URL, and the digest tying them together | 2 |
| `independent-vv/` | **Incomplete** — see the note below | (part of 2) |

## Two versions, and why

**v1.0.0** was built and attested first (`sha256:d36ea2ad…`). Its deploy was **refused by
the deploy job's own guard**: `app.env is in the deploy payload`. I had taken the token out
of `config/app.env` but left `build/build.sh` copying that file into the tarball — I closed
the leaked value without closing the mechanism that published it.

v1.0.0 is published, attested and immutable, so it could not be corrected. **v1.0.1
supersedes it.** That is the registry hop behaving the way it is supposed to: you cannot
quietly fix a release, you issue a new one. Both remain verifiable, and I have left v1.0.0
in place rather than deleting it, because deleting it is the starter's behaviour.

## What is not here

`independent-vv/` has **no scores in it**. ShipShield has not been run and I have no
CTOScore account, so every number that station asks for is a measurement I have not taken.
The folder explains what neither tool proves — which is answerable without them — and gives
the exact steps to close it. I have not written a score I did not measure.

`secret-controls/` has the Advanced Security state as a machine-readable API response
rather than a screenshot, because I did this lab through the API and CLI rather than the
web UI.

## Honest limits

- **Release immutability is not switched on.** It is a Settings → General checkbox with no
  API or CLI equivalent that I could find, so it is the one control here I could not set
  programmatically. The *workflow* refuses to publish over an existing version, which is
  the same guarantee enforced one layer up, but GitHub-side immutability is not armed.
- **Nothing verifies the source hop.** Deliberately left open and documented rather than
  papered over — see Memo 12.
- **The approver and the requester are the same person.** `production` has one required
  reviewer, me, and administrator bypass is not the protection here — the protection is
  that an approval is *recorded*. With one person it is an audit trail, not separation of
  duties.
