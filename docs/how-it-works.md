# How it works

## What the installer writes

| Path | Purpose |
| --- | --- |
| `${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills/fuck-slop/SKILL.md` | The skill body |
| `${XDG_CONFIG_HOME:-$HOME/.config}/opencode/AGENTS.md` | A marked gate that forces the skill to load |

Both paths are global. No project files are touched.

## Fish

`install.fish` is a thin wrapper around `install.sh`. It runs the local copy
when one exists and downloads it otherwise. It exists because fish has no
`<(…)` process substitution.

## Why the AGENTS.md block

OpenCode skills are lazy. The model sees only the ID, name, and description, and
loads the body with the `skill` tool. A skill cannot force itself to load.

Global `AGENTS.md` is injected at the start of every session. The installer puts
a short gate there:

> Before any other action, load the `fuck-slop` skill.

That gate is what makes the skill mandatory. The rules themselves stay in
`SKILL.md`, so they are loaded once and are easy to update.

## Precedence

Skills are selected by ID. Global `~/.config/opencode/skills` outranks the
compatibility directories (`~/.claude/skills`, `~/.agents/skills`), but project
`.opencode/skills` and explicit `skills` entries in config outrank it.

The ID is `fuck-slop`. Do not install a second copy with the same ID in a
project unless you want to override the global one.

`AGENTS.md` files are combined, not resolved. If another global instruction
tells the agent to be chatty, the agent gets contradictory orders. Remove the
conflict instead of adding more text.

## Permissions

The `skill` action must allow `fuck-slop`. Default OpenCode permissions allow
skills. If you have a deny rule, add an allow for this ID:

```jsonc
{
  "permissions": [
    { "action": "skill", "resource": "fuck-slop", "effect": "allow" }
  ]
}
```

Do not set `metadata.opencode/autoinvoke: false` or
`disable-model-invocation: true` in `SKILL.md`. Either one hides the skill from
the model.

## Updates and uninstall

Run the installer again. It replaces `SKILL.md` and the block between the
`fuck-slop:begin` and `fuck-slop:end` markers. Edits outside the markers survive.

`--uninstall` removes the skill directory and the marked block. If `AGENTS.md`
is empty after that, it is deleted.

## Verify

Start a new session. The agent should call the `skill` tool with `fuck-slop`
before anything else. Use `/reload` if a running session does not see it.

Check the files directly:

```sh
sed -n '1,8p' "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills/fuck-slop/SKILL.md"
grep -n 'fuck-slop' "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/AGENTS.md"
```

## Publishing

The default repo is `minhmc2007/fuck-slop`. For a fork, change the `REPO`
default in `install.sh` and the URLs in `README.md`.
