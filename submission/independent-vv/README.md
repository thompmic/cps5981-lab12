# Independent verification and validation — Station 9

**Michael Thompson** · CPS 5981 · Unit 12
**Release under examination:** v1.0.1 ·
`sha256:300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc`

My pipeline has checked itself. This station is two tools that are **not part of my
pipeline** looking at the same release: ShipShield (verification — was it built right?) and
CTOScore (validation — does the way I release meet a recognised practice standard?). Both
were run against `thompmic/cps5981-lab12` on 2026-12-17.

---

## Verification — ShipShield

Scan of the repository. Full output: `shipshield.sarif` (ShipShield 2026.12.2).

| | |
|---|---|
| Security score (headline) | **0 high · 3 total** — the dashboard headline |
| **Open findings in the tracker / SARIF** | **27** — including **1 high** |
| Highest-severity finding | **`dompurify` 3.2.4 — GHSA-hrxw-jjj6-2g2j, CVSS 8.0 (high)** |
| Breakdown | 24 × `dep-vuln` (dependency advisories, almost all `dompurify`), 1 × `ci-unpinned-action`, 1 × `repo-no-review`, 1 × `http` |

### The headline is not the evidence — read the SARIF

ShipShield's headline said **0 high, 3 total**. The finding tracker and the exported SARIF
say **27 findings, one of them high.** Those disagree, and the SARIF is the authoritative
one — `shipshield.sarif` in this folder carries the full 27 with a `security-severity: 8.0`
/ `severity: high` property on the `dompurify` result. **24 of the 27 are `dompurify`
advisories.** This is the same lesson the lab teaches about the SBOM — *evidence has to be
read, not just generated* — applied to a scanner's own dashboard: the summary number
undercounted the high finding, and only opening the SARIF surfaced it.

### Does the highest finding ship in my release?

**Yes — it is in the SBOM bound to my SHA-256.** `dompurify 3.2.4` is a component of
`release-sbom.json`, which is bound to the artifact digest
`sha256:300f5f2f…` and attested:

```
$ grep -A1 '"name": "dompurify"' submission/release-sbom.json
"name": "dompurify",
"version": "3.2.4",
```

So this is not a repository-only finding — the vulnerable version is in the shipped
artifact. GHSA-hrxw-jjj6-2g2j is a DOMPurify sanitiser-bypass advisory; the shipped
`v1.0.1` carries it, and provenance says nothing about it (which is the point of §what
provenance does not prove). The remediation is a dependency bump, tracked separately.

### What the scan shows, and does not

ShipShield read the code and the dependencies that ship and found a real, high-severity
vulnerable dependency in the released artifact. It does **not** establish that the bytes in
production came from a specific workflow and commit and are unmodified since — only the
attestation does that. And provenance proves neither of ShipShield's findings: a perfectly
attested artifact built from a vulnerable `dompurify` is vulnerable, and fully attested.

---

## Validation — CTOScore

Assessment of release *practices* for this repository. Summary PDF:
`ctoscore-assessment.pdf` (run 2026-12-17).

CTOScore is a **self-rated questionnaire**, so the ratings below are my own judgement of
this repository's practices, each tied to the evidence I rated it against. **They are not
signed off** — I recorded them honestly rather than inflating them, and a reviewer should
check them against the repository before trusting the aggregate.

| Practice | Rating (0–2) | Evidence in this repository |
|---|---|---|
| q07 · Protected main | 1 | No branch ruleset on the repo |
| q08 · Peer review | 0 | PRs #1 and #2 have no reviews |
| q09 · CI scans | 1 | `secrets-scan.yml` only; PR #2 merged with 0 of 2 checks passing |
| q10 · Deployments | 2 | `deploy.yml`, run 49646879906; no rollback shown |
| q13 · Secrets | 2 | `secret-controls/`; the old token is still in git history |
| q14 · Least privilege | 1 | Per-job workflow `permissions` only |
| q15 · SBOM & patching | 2 | `release-sbom.json`, run 49646525325; no advisory monitoring |
| q91 · IT controls | 1 | `approval.txt`, `pipeline-run.md` |
| q19 · Coverage & linting | 0 | None in the workflows |
| q23 · Licence scanning | 1 | The SBOM lists licences, but nothing checks them |
| q24 · Code ownership | 0 | One person is both requester and approver |
| q25 · Infrastructure as code | 1 | Workflows only |
| q26 · Monitoring | 1 | `post-deploy.md`, checked only at deploy |

**Practices answered: 13.** Raw total of my self-ratings: **13 / 26**. The official CTOScore
aggregate and grade are in `ctoscore-assessment.pdf`; I am not restating a number I did not
sign off on. **Sign-off was deliberately not clicked.**

Two of these ratings are the same honest weaknesses my own write-ups already record: q08/q24
(one person is requester and approver — `secret-controls/README.md` BG-equivalent, and
Memo 12's source-hop point) and q13 (the dead token is still in git history, which is why
the `.gitleaksignore` entry exists). The questionnaire found nothing I had hidden, which is
the result I wanted.

### What the assessment shows, and does not

CTOScore rates whether the release *process* resembles recognised practice. It says nothing
about whether the released bytes are what I approved (provenance) or whether they carry a
vulnerable dependency (ShipShield found that they do). A repository can score well on
practice and still ship `dompurify` with a CVSS-8.0 advisory — which is exactly what
happened here.

---

## What neither tool shows — and what provenance does not show about either

Neither ShipShield nor CTOScore establishes that production is running the bytes I
approved; only the attestation + `post-deploy.md` do that, and they did (8 of 8 checks).
And my attestation says nothing about the `dompurify` advisory or my practice score — a
perfectly attested artifact built from a vulnerable dependency, by a one-person process
with no peer review, is all three things at once: attested, vulnerable, and
under-reviewed. The three tools measure three different properties, and the honest release
record needs all three. This repository now has all three, and they disagree in exactly the
way that makes them worth having.

## Files in this folder

| File | What it is |
|---|---|
| `shipshield.sarif` | The full ShipShield scan — 27 findings, the high `dompurify` result with `security-severity: 8.0` |
| `ctoscore-assessment.pdf` | The CTOScore self-assessment summary |
| `README.md` | this |

## Honest limits

- ShipShield's **free plan allows one connected repo scan per day**, and this repo used it,
  so Labs 13 and 14 got file-scoped paste scans rather than full-repo scans (recorded in
  their own packages).
- CTOScore's **free plan allows one client**, used here, so Labs 13 and 14 have no CTOScore
  assessment — stated in their packages rather than faked.
- The CTOScore ratings are self-assessed and **not signed off**; the PDF is the record, and
  a reviewer should confirm the ratings against the repository.
