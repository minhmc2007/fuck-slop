# fuck-slop

A mandatory OpenCode v2.x skill that tells the agent to shut up and do the work.

- No filler, praise, or narrated tool calls.
- No comment essays, README novels, or IELTS-band-9 prose.
- Reads the repo's code and commit style before the first edit.
- Asks when more than one option exists. Never installs packages behind your back.
- Does exactly what you asked. Nothing else.

## Install

Bash / zsh:

```sh
bash <(wget -qO- https://raw.githubusercontent.com/minhmc2007/fuck-slop/main/install.sh)
```

Fish:

```fish
wget -qO- https://raw.githubusercontent.com/minhmc2007/fuck-slop/main/install.sh | bash
```

From a clone, no network needed after cloning:

```sh
git clone https://github.com/minhmc2007/fuck-slop
cd fuck-slop
bash install.sh
```

Fish users can run `fish install.fish` instead.

Requires bash, wget, and OpenCode v2.x.

The installer writes:

- `~/.config/opencode/skills/fuck-slop/SKILL.md`
- a short mandatory block in `~/.config/opencode/AGENTS.md`

## Uninstall

Bash / zsh:

```sh
bash <(wget -qO- https://raw.githubusercontent.com/minhmc2007/fuck-slop/main/install.sh) --uninstall
```

Fish:

```fish
wget -qO- https://raw.githubusercontent.com/minhmc2007/fuck-slop/main/install.sh | bash -s -- --uninstall
```

From a clone: `bash install.sh --uninstall` or `fish install.fish --uninstall`.

## Docs

[How it works](docs/how-it-works.md)
