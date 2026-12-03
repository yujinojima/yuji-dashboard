---
pattern: secrets-at-boundary
agent: shared
project: shared
activates_when:
  paths:
    - "**/*.env*"
    - "**/config*"
    - "**/settings*"
    - "**/.github/workflows/**"
  symbols: ["process.env", "import.meta.env", "os.environ", "createClient", "apiKey", "secretKey"]
  keywords: ["secret", "api key", "token", "credential", "env", "dotenv"]
severity: critical
source: common OWASP guidance; recurring review finding
---

## Context
Any diff that reads, writes, or moves credentials, API keys, tokens, database URLs, or anything that gives a caller access to a shared system. This p-prim applies to all agents — builders, reviewers, build-resolvers — because every layer has a way to leak secrets.

## Naive resource (what fails)
Three naive resources recur across the workspace:

1. **"I'll put the key in for now and move it later."** It doesn't get moved. It lands in git history; rotating the key later doesn't remove it from the commit log.
2. **Client-side read of a server secret.** `process.env.X` referenced from a client bundle → the key ships in the JS bundle, readable by anyone with DevTools. Next.js separates via `NEXT_PUBLIC_` prefix; naive code ignores this.
3. **Logging the secret for debugging.** `console.log(apiKey)` or `console.log(headers)` with an Authorization header. Logs get aggregated; secrets leak sideways.

## Sophisticated resource (what works)

1. **Secrets live only at the system boundary.** `.env` / `.env.local` for local dev, the hosting platform's secret store for prod. Never in source, never in commit history.
2. **Explicit public vs server split.** In Next.js, anything client-side must be prefixed `NEXT_PUBLIC_` and must not be secret. In Nuxt, use `runtimeConfig` for server-only vs `runtimeConfig.public` for client. Audit before adding any env var.
3. **Never log a credential.** Redact headers before logging. Replace the Authorization value with `[REDACTED]`. If structured logs include user-supplied request data, strip known credential fields before emitting.
4. **Rotate if exposed.** A secret briefly in git history is an exposed secret regardless of how fast you deleted the commit. Rotation is the only remedy — `git filter-branch` doesn't fix downstream clones.
5. **Reviewer response:** flag any hardcoded credential in a diff as **CRITICAL**. Not HIGH. Block the merge.

## Plausibility check
Before committing config / secret / auth code, answer:
1. Is any string in this diff a credential that isn't in `.env.example` as a placeholder? If yes, remove it.
2. If this value is read client-side, is it explicitly non-secret (prefixed, documented as public)?
3. Do any log/print statements include the secret or an Authorization header?

## Defusion trigger
Surface this p-prim when:
- A diff contains a string matching common secret patterns: `sk_live_`, `AKIA[0-9A-Z]{16}`, JWT shape `eyJ[A-Za-z0-9_-]+\.`, `ghp_[A-Za-z0-9]{36}`, `xoxb-\d+-\d+-[A-Za-z0-9]+`.
- A commit message or diff contains the phrase "TODO: move this to env" or "temporary key".
- A diff references `process.env.<X>` or `import.meta.env.<X>` in a file that lives in a client bundle path (components/, pages/, app/, without a `NEXT_PUBLIC_` prefix).
- A log statement includes a variable named `token`, `apiKey`, `secret`, `password`, or `authorization`.
