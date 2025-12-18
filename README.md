# sc — a tiny namespaced command runner

`sc` is a small shell-based command dispatcher for personal shortcuts and workflows.

Think **aliases**, but:
- namespaced (`sc build`, `sc back`, …)
- discoverable (`sc --help`)
- programmable (real shell functions, not string hacks)
- contained (one executable, one config file)

It follows the same mental model as tools like `git` or `kubectl`, but for your own commands.

---

## Overview

- One executable: `sc`
- One config file: `~/.sc/config.sh`
- Commands are registered declaratively via a `register` function
- Each command can run arbitrary shell logic
- Help text is generated automatically

---

## File layout

Recommended setup:

```text
~/.local/bin/sc        # executable (in PATH)
~/.sc/config.sh        # user config + command definitions
