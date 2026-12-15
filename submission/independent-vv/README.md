# Independent verification and validation — Station 9

**Michael Thompson** · CPS 5981 · Unit 12
**Release under examination:** v1.0.1 ·
`sha256:300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc`

My pipeline has checked itself. This station is two tools that are **not part of my
pipeline** looking at the same release. Verification asks whether it was built right;
validation asks whether the way I release meets a recognised practice standard.

---

## Status — read this first

**This section is incomplete, and I would rather say so than fill it in.**

| | Tool | Status |
|---|---|---|
| Verification | ShipShield | **Not yet run.** I have an account; the scan has not been executed against this repository |
| Validation | CTOScore | **Not run — no account.** The free tier allows two assessments; I do not have access |

Every number this station asks for — a security score, a compliance and trust score, an
open-findings count, a highest-severity finding, a CTOScore grade, a share of practices
answered — is a *measurement*. I have not taken those measurements, so there are no values
here. Writing plausible ones would be fabricating tool output, and the whole point of this
unit is evidence a third party could check.

## What I can already answer without either tool

The station's real question is the last one: *what does the scan show, what does the
assessment show, and what does neither show?* Two thirds of that is answerable now.

**Neither of them proves what provenance proves.** ShipShield reads the code and the
dependencies that ship. CTOScore rates release *practices*. Neither establishes that the
bytes running in production came from a specific workflow and a specific commit and are
unmodified since. Only the attestation does that, and only when verification is
constrained to `--signer-workflow`.

**And provenance proves neither of theirs.** My attestation says nothing about whether
`dompurify@3.2.4` or `dayjs@1.11.13` carries a known advisory, and nothing about whether
my release process resembles anything a practitioner would recognise as sound. A perfectly
attested artifact built from vulnerable dependencies is vulnerable, and fully attested.

**The SBOM is already bound, so the "does it ship?" question is answerable.** Whatever
ShipShield's highest-severity finding turns out to be, the test is whether the affected
package appears in `release-sbom.json` — which is bound to the digest above. The shipped
inventory is exactly three libraries:

| Component | Version | In the shipped artifact? |
|---|---|---|
| `cougar-advising` | 1.0.0 | Yes — the site itself |
| `dayjs` | 1.11.13 | Yes |
| `dompurify` | 3.2.4 | Yes |

There is a fourth row in the SBOM which is **not a shipped component**:
`/tmp/syft-archive-contents-2957552000/cougar-advising/package-lock.json`, type `file`.
That is syft describing a file it unpacked into its own temporary directory while
scanning. A reader counting "four components" would be counting the scanner's working
directory as part of my product. This is the row the station asks me to identify, and it
is a good illustration that **evidence has to be read, not just generated.**

---

## To close this section

### ShipShield (verification) — I have the account

1. Open https://shipshield.io/app and connect `thompmic/cps5981-lab12`.
2. Run a scan against the repository at commit `fbeeafea`.
3. Record: Security score, Compliance & trust score, open findings in the Finding tracker,
   and the highest-severity finding as *package, version, advisory*.
4. Check that package against the three rows above. If it is not one of them, the honest
   answer to "does it ship in your release?" is **no** — it is a repository finding, not a
   shipped one, and the SBOM bound to the digest is what settles that.
5. Export the SARIF as `shipshield.sarif` into this folder.

### CTOScore (validation) — needs an account

1. Sign in at https://app.ctoscore.com (sign in with GitHub) and create one client for
   this repository.
2. Rate each practice, citing the evidence **in this repository** for each rating — the
   run IDs in `pipeline-run.md` and the files in `provenance/` are what the ratings should
   point at.
3. Record the score and grade, and the share of practices answered.
4. Export the PDF as `ctoscore-assessment.pdf` into this folder.

Once both files are here, the third question — what neither shows — is already written
above and does not change.
