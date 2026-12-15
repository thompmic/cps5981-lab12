# Post-deploy verification

- Production URL: https://thompmic.github.io/cps5981-lab12/
- Approved release: v1.0.1
- Approved SHA-256: `300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc`
- Checked at: 2026-12-15 21:05:07 UTC
- Run: https://github.com/thompmic/cps5981-lab12/actions/runs/49646879906

| Check | Expected | Actual | Result |
|---|---|---|---|
| release.json version | `v1.0.1` | `v1.0.1` | PASS |
| release.json sha256 | `300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc` | `300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc` | PASS |
| live tarball sha256 | `300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc` | `300f5f2f6063329f755ad8d6b65fc11a3d39d500c285f4122abc6c99d95ac2dc` | PASS |
| live file app.js | `012ba120d10008fc` | `012ba120d10008fc` | PASS |
| live file index.html | `b2333fc43ffa7b78` | `b2333fc43ffa7b78` | PASS |
| live file package-lock.json | `aa2b81a69d6bbfcd` | `aa2b81a69d6bbfcd` | PASS |
| live file package.json | `d42b49ec2ce9c667` | `d42b49ec2ce9c667` | PASS |
| live file styles.css | `469bf822750a7826` | `469bf822750a7826` | PASS |

**Result: production is serving the approved bytes**
