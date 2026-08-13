# Local Haoman context cache

Keep a compressed always-on Cursor rule and fuller local snapshots in sync with
Haoman. The rule is directional. Full documents and doctrine come from MCP.

This file is bundled beside each Haoman skill as `shared/context-cache.md`.
In this repository the canonical copy is
`plugins/haoman-kit/skills/shared/context-cache.md`.

## Files

| Path | Role |
|------|------|
| `.cursor/rules/haoman-context.mdc` | Always-applied compressed snapshot (identity spine, OM/ETC direction, provenance hashes) |
| `haoman/context/cache-manifest.json` | Source ids/hashes used for freshness checks |
| `haoman/context/effective-operating-context.json` | Latest EOC payload (preserve `contentHash`, `preparedAt`) |
| `haoman/context/effective-technical-context.json` | Latest ETC payload when a Coding Repo is resolved |
| `haoman/concept.md` (and sibling identity files) | Optional full local copies of identity documents |

## Freshness rule

Local cache is a snapshot, not live Haoman. On every Haoman skill run, after
`projectId` is resolved (and `codingRepoId` when the work is repo-scoped):

1. Read `haoman/context/cache-manifest.json` if present.
2. Call `get_identity_documents` and `get_effective_operating_context`.
3. When a Coding Repo is matched, also call `get_effective_technical_context`
   with that explicit `codingRepoId`.
4. For each identity document, compute `sha256(utf8(content))`.
5. Compare against the manifest:
   - identity document ids/hashes
   - EOC `contentHash`
   - ETC `contentHash` when applicable
   A manifest `contentHash` of `null` or absent for any compared source is
   stale. Do not skip that source; treat it as a failed match.
6. If the manifest is missing, any compared hash differs, any compared
   manifest `contentHash` is null or absent, or a required cache file is
   missing → rewrite the cache (below).
7. If all compared hashes match (every compared source has a non-null
   manifest hash equal to the live value) → leave files unchanged and
   continue.
8. If an MCP tool is missing, unauthorized, or fails → say the local cache was
   not refreshed and which doctrine is missing. Continue only with that gap
   disclosed. Never pretend the cache is live.

Do not skip this check because `.cursor/rules/haoman-context.mdc` already
exists. That file can be stale.

## Rewrite procedure

When a refresh is required:

1. Write the full EOC tool payload to
   `haoman/context/effective-operating-context.json`.
2. When ETC was fetched, write it to
   `haoman/context/effective-technical-context.json`.
   Prefer omitting bulky duplicated `identityLayers[].content` from these JSON
   files when the same text is written to identity files; keep ids, titles,
   tenets, hashes, and provenance.
3. Write identity documents to:
   - `haoman/concept.md`
   - `haoman/financial-philosophy.md`
   - `haoman/structural-constraints.md`
   - `haoman/test-framework.md` (when returned)
4. Rebuild `.cursor/rules/haoman-context.mdc` as a **compressed** always-apply
   rule. Include:
   - frontmatter `alwaysApply: true`
   - snapshot label with `preparedAt` and source hashes
   - project / coding-repo identifiers when known
   - short identity spine (what Haoman is, shape-not-gate, identity vs map,
     identity-edit gate)
   - compressed Operating Model direction (model name/version + one-line tenets)
   - compressed technical direction (inherited vs dedicated definition; key
     repo-shaping tenets only)
   - explicit note that this file is directional cache; skills must use MCP for
     full documents, discussions, and decisions
5. Write `haoman/context/cache-manifest.json` with project/coding-repo ids,
   prepared timestamps, identity document ids/hashes, EOC/ETC hashes, and paths.

Keep the mdc short. Do not paste full Concept, Financial Philosophy, Structural
Constraints, Test Framework, or full tenet essays into the rule.

## Authority

- Haoman MCP responses are authoritative over local cache files.
- Local cache shapes ordinary editor work; it does not replace Guided Discussion,
  Guided Prototype, or Virtual CTO MCP flows.
- Rewriting local cache files in the checkout is ordinary skill maintenance.
  Publishing those files to a remote still requires explicit scoped authorization
  when the user’s workflow treats that as a remote write.
