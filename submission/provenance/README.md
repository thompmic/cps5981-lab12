# Provenance record — v1.0.1

**Michael Thompson** · CPS 5981 · Unit 12
**Run P:** [49646717203](https://github.com/thompmic/cps5981-lab12/actions/runs/49646717203)
**Artifact:** `cougar-advising.tar.gz`
**Digest:** `sha256:300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc`

A check you have only seen pass is not a tested check. This folder holds one passing
verification and two failing ones, and the workflow that produced them goes green **only
if the pass passes and both failures fail** — so a verification that quietly stopped
working would turn the job red rather than keep reporting success.

> **Why v1.0.1 and not v1.0.0.** v1.0.0 was released and attested first
> (`sha256:d36ea2ad…`, run 49643967332, provenance run 49645167566). Its deploy was
> refused by the deploy job's own guard: `app.env is in the deploy payload`. Removing the
> token from `config/app.env` had closed the leaked *value*, but `build/build.sh` still
> copied the runtime configuration into the tarball — the same mechanism that published
> the token in Run A. v1.0.0 is published, attested and immutable, so it could not be
> corrected; it is **superseded** by v1.0.1, which is what the registry hop is supposed to
> make you do. Both releases remain verifiable.

---

## The PASS — `verify-pass.txt`, `verify-pass.json`

```
Verification SUCCEEDED

  artifact            cougar-advising.tar.gz
  digest              sha256:300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc
  predicate type      https://slsa.dev/provenance/v1
  signed by           https://github.com/thompmic/cps5981-lab12/.github/workflows/release.yml@refs/heads/main
  source repository   https://github.com/thompmic/cps5981-lab12
  source commit       fbeeafeab5c3459b43da5abdaf2fbb7b9d9bb3f3
  build run           https://github.com/thompmic/cps5981-lab12/actions/runs/49646525325/attempts/1
  certificate issuer  https://token.actions.githubusercontent.com
  transparency log    https://rekor.sigstore.dev at 2026-12-15T21:02:16Z
```

**signed by:** `thompmic/cps5981-lab12/.github/workflows/release.yml@refs/heads/main`

The command, with the constraint that matters:

```bash
gh attestation verify cougar-advising.tar.gz \
  --repo thompmic/cps5981-lab12 \
  --signer-workflow thompmic/cps5981-lab12/.github/workflows/release.yml
```

Without `--signer-workflow`, **any** workflow in this repository could have produced a
valid attestation — including the hotfix path, back when it existed. The signature would
verify and the claim would be worthless, because "something in this repo built it" is not
the claim I need. The claim I need is "the release workflow built it".

**A note on how this evidence was captured.** `verify-pass.txt` was empty on my first two
attempts at Run P, under both `| tee` and a direct `>` redirection, while the job stayed
green — `gh` emits no human-readable report at all when stdout is not a terminal. A check
whose evidence file is empty and whose job is green is precisely the failure mode this
station is about, so the report is now rendered from `--format json`, which carries the
same verified fields. `verify-pass.json` is the unmodified tool output.

## FAIL 1 — the bytes changed · `verify-fail-tampered.txt`

```
original: 300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc
tampered: aed01458f6caf7935ed1263f60539bbf999d3e043eda12d2c5fa379ef75de35a
size: 1603 -> 1604 bytes
--- gh attestation verify output ---
Error: HTTP 404: Not Found (.../attestations/sha256:aed01458...?predicate_type=https%3A%2F%2Fslsa.dev%2Fprovenance%2Fv1)
EXPECTED FAILURE: verification refused the tampered artifact.
```

One null byte appended. The error is a **404, not a signature failure**, and that
distinction is the interesting part: attestations are looked up *by digest*. Changing one
byte does not produce an artifact with a broken signature — it produces an artifact that
has no attestation at all, because it is a different artifact. Tampering after signing is
detectable because the thing you tampered with is no longer the thing that was signed.

## FAIL 2 — the wrong builder · `verify-fail-wrong-builder.txt`

```
Constraining verification to .github/workflows/deploy.yml, which did not build this artifact.
The bytes are UNCHANGED - only the --signer-workflow constraint differs.
Artifact digest: 300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc
Signer actually recorded in the attestation: https://github.com/thompmic/cps5981-lab12/.github/workflows/release.yml@refs/heads/main
--- gh attestation verify output ---
Error: verifying with issuer "sigstore.dev"
EXPECTED FAILURE: verification refused the wrong signer workflow.
```

Same bytes, same digest, a real and valid attestation — and verification still refuses,
because the builder is part of the claim rather than metadata attached to it. The error
text `gh` returns here is terse and does not say "signer mismatch", which is why the file
records the demanded signer and the actual signer side by side.

## `attestation-bundle.jsonl`

The signed bundle itself, as downloaded from GitHub — the DSSE envelope, the SLSA
provenance predicate, and the Fulcio certificate whose SAN is the signer workflow. This is
the artifact a third party verifies against; everything above is the result of reading it.

---

## What the PASS proves, in one sentence

These exact bytes — `sha256:300f5f2f…` — were produced by
`.github/workflows/release.yml` in `thompmic/cps5981-lab12` from source commit
`fbeeafea`, in run 49646525325, and have not been modified since that attestation was
signed.

## What it does not prove, in one sentence

Nothing whatsoever about whether the source at `fbeeafea` was correct, whether the
dependencies in it are safe, whether the tests were meaningful, or whether the build
environment was uncompromised — **a perfectly attested artifact built from defective
source is defective, and fully attested.**

## Where a reader would trust this more than they should

Three places.

**The word "verified" on a green run.** The `verify` job in `deploy.yml` passing means the
digest matched and the signature chain resolved. A reader is likely to read it as "this
release is safe". It means "these are the bytes that workflow built", and nothing else.
v1.0.0 is the proof: it is fully and correctly attested, and it shipped a configuration
file that had no business leaving the build.

**The SBOM, because it is attested.** The signature covers the SBOM *as a document bound
to this digest* — it does not attest that the inventory is complete or accurate. Syft
found three libraries plus one row that is just syft describing a temp file it unpacked
(`/tmp/syft-archive-contents-…/cougar-advising/package-lock.json`). A reader who treats an
attested SBOM as a verified bill of materials is trusting the scanner's coverage, which
nothing here measures.

**The source hop, which has no verification at all.** `fbeeafea` is recorded, not
reviewed-and-attested. Nothing in this chain checks that the commit was reviewed, that its
author was authorised, or that its content is sound. That is the unverified hop in my chain
and it is what Memo 12 is about.
