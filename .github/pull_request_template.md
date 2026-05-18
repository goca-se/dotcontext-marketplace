<!-- Adding a new item? Filling this in honestly speeds up review. -->

## Item

- **id:** `your-item-id`
- **type:** `command-bundle` | `skill` | `mcp` | `external-cli` | `hook` | `script`
- **category:** `commands` | `mcps` | `clis` | `scripts-hooks`

## What it does

<!-- One paragraph. What does this give the user? When would they install it? -->

## Default scope

- [ ] `local` (per-project)
- [ ] `global` (~/.claude/)
- [ ] `machine` (system-wide; external-cli only)

## Starter pack?

- [ ] Yes — most users would want this on day one
- [ ] No — useful but specialized

<!-- Be conservative. The starter pack is intentionally minimal. -->

## Dependencies

<!-- Other manifest ids this depends on (transitively installed). "None" if standalone. -->

## Files added under `templates/`

<!-- List paths. -->

## How tested

<!-- Walked through install + uninstall in a sandbox project? Validated with
     DOTCONTEXT_MARKETPLACE_ROOT=$PWD pointing at this clone? -->

```bash
make validate-manifest
# ...
```

## Checklist

- [ ] `make validate-manifest` passes
- [ ] Manifest entry has all required fields per `manifest.schema.json`
- [ ] All `src` paths referenced by my entry exist in the tree
- [ ] If `depends_on`, those ids exist in the manifest
- [ ] If `mcp_config`, the URL or command is documented in `long_description`
- [ ] If `external-cli`, `verify_command` is set and `package_managers` covers the platforms it should
- [ ] Tested install + uninstall locally in a sandbox project
- [ ] Item id, name, description follow style conventions in CONTRIBUTING.md
