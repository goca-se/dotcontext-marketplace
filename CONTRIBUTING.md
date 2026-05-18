# Contributing to dotcontext-marketplace

Thanks for adding something to the catalog. This guide walks you through it.

## TL;DR

```bash
# 1. Fork + clone
git clone git@github.com:YOU/dotcontext-marketplace.git
cd dotcontext-marketplace

# 2. Add your item's template file(s) under templates/.claude/...

# 3. Add a manifest entry to manifest.json

# 4. Validate
make validate-manifest

# 5. Test locally — point your dotcontext at this clone
DOTCONTEXT_MARKETPLACE_ROOT=$PWD dotcontext      # opens TUI; install your item; verify

# 6. PR
```

CI runs `make validate-manifest` on every PR. The schema check catches missing source paths, duplicate ids, and broken `depends_on` references.

## Item types

The schema is in [`manifest.schema.json`](manifest.schema.json). Each item has:
- `id` (kebab-case, unique)
- `type` (one of: `command-bundle`, `skill`, `mcp`, `external-cli`, `hook`, `script`)
- `category` (for TUI grouping: `commands`, `mcps`, `clis`, `scripts-hooks`)
- `name`, `description`, optional `long_description`
- `version` (semver — start at `1.0.0`)
- `scopes_supported` (`local`, `global`, `machine` — pick the ones that make sense)
- `default_scope` (one of the above)
- `starter_pack` (boolean — see below)
- Optional `depends_on` (array of other item ids — installed transitively per ADR-017 in the dotcontext repo)

Type-specific fields below.

### `command-bundle`

A slash command plus any agents/skills it needs. All files in `files` install + remove together.

```json
{
  "id": "my-command",
  "type": "command-bundle",
  "category": "commands",
  "name": "My Command",
  "description": "Short — one line in the TUI list.",
  "long_description": "Optional longer text for the detail pane.",
  "version": "1.0.0",
  "starter_pack": false,
  "scopes_supported": ["local", "global"],
  "default_scope": "local",
  "files": [
    { "src": "templates/.claude/commands/my-command.md",
      "dest": ".claude/commands/my-command.md" },
    { "src": "templates/.claude/agents/my-command/agent1.md",
      "dest": ".claude/agents/my-command/agent1.md" }
  ]
}
```

If your command depends on a skill that already exists in the marketplace, reference it via `depends_on`:

```json
"depends_on": ["bug-reproduction-skill"]
```

### `skill`

A single skill file. Useful when the skill stands on its own; usually skills are bundled as dependencies of commands.

```json
{
  "id": "my-skill",
  "type": "skill",
  "category": "scripts-hooks",
  "files": [
    { "src": "templates/.claude/skills/my-skill/SKILL.md",
      "dest": ".claude/skills/my-skill/SKILL.md" }
  ]
}
```

### `mcp`

An MCP server entry. dotcontext merges the `mcp_config` into either `.mcp.json` (local scope) or `~/.claude/settings.json` (global scope) under `mcpServers.<mcp_key|id>`.

```json
{
  "id": "my-mcp",
  "type": "mcp",
  "category": "mcps",
  "name": "My MCP",
  "description": "Short description.",
  "auth_required": true,
  "mcp_key": "myservice",
  "mcp_config": {
    "type": "http",
    "url": "https://my-service.example.com/mcp"
  }
}
```

Use `mcp_key` to override the default `mcpServers.<id>` key. E.g., `atlassian-mcp` writes `mcpServers.atlassian` (cleaner name in user's settings.json).

### `external-cli`

A binary installed via OS package manager. dotcontext detects the OS and matching package manager, runs install with user confirmation, and verifies via `verify_command`.

```json
{
  "id": "my-cli",
  "type": "external-cli",
  "category": "clis",
  "scopes_supported": ["machine"],
  "default_scope": "machine",
  "auth_required": true,
  "package_managers": {
    "darwin":       { "brew": "mycli" },
    "linux:debian": { "apt":  "mycli" },
    "linux:redhat": { "dnf":  "mycli" },
    "linux:arch":   { "pacman": "mycli" },
    "windows":      { "winget": "MyOrg.mycli" }
  },
  "verify_command": "mycli --version",
  "auth_command": "mycli auth status"
}
```

If a platform's package manager isn't available, leave it out — dotcontext will tell the user "no supported package manager found" and list what *is* configured.

### `hook`

A Claude Code event hook entry merged into `.claude/settings.json` (or `~/.claude/settings.json` for global).

```json
{
  "id": "my-hook",
  "type": "hook",
  "hook_config": {
    "event": "Stop",
    "command": "my-handler-script"
  }
}
```

### `script`

A standalone script. After file copy, dotcontext `chmod +x`s anything under `.claude/scripts/`.

```json
{
  "id": "my-script",
  "type": "script",
  "files": [
    { "src": "templates/.claude/scripts/my-thing.sh",
      "dest": ".claude/scripts/my-thing.sh" }
  ]
}
```

## When `starter_pack: true`?

The starter pack is what's installed in one keystroke (`p` + `i` in the TUI). Bar:

- Most users would want this on day one
- Not opinionated about a specific stack or workflow
- Doesn't conflict with widely-used alternatives

If unsure, set `false`. Items can be promoted to starter pack later via a separate PR with rationale.

## Local testing

Point your local `dotcontext` at your clone of this repo:

```bash
# In a sandbox project (not your dotcontext-marketplace clone — pick any project)
mkdir -p /tmp/test-proj/.context
cd /tmp/test-proj

DOTCONTEXT_MARKETPLACE_ROOT=/path/to/your/dotcontext-marketplace dotcontext

# In the TUI: navigate to your new item, press space, then i.
# Verify files appear under .claude/...
# Press tab → Installed, focus your item, u to uninstall.
```

If your item is an `external-cli`, please **don't** test install on your real machine — the install runs `brew install` (or apt, etc.). Validate the manifest entry and let CI / a maintainer verify on a real system.

## CI

GitHub Actions runs `make validate-manifest` on every PR. It checks:

- Every `src` path exists in the tree
- No duplicate ids
- All `depends_on` resolve to other items in the manifest
- Schema-valid item shapes (when jq is available)

The validator is pure-bash and runs without jq; CI uses jq for richer error messages.

## What's NOT here

This repo doesn't contain CLI code, lockfile logic, install handlers, or the TUI itself. Those live in [goca-se/dotcontext](https://github.com/goca-se/dotcontext). If your change touches the install flow or TUI behavior (not just adding items), it's a dotcontext PR.

## Style

- Item ids: kebab-case (`my-thing`, not `MyThing` or `my_thing`)
- Names: title case (`My Thing`)
- Descriptions: imperative or descriptive, single sentence
- Categories: keep to the four existing ones; new categories need a manifest schema bump (which is a dotcontext concern)

## Getting help

Open an issue in this repo. For questions about the harness, install behavior, or schema, open in [goca-se/dotcontext](https://github.com/goca-se/dotcontext) instead.

Welcome aboard.
