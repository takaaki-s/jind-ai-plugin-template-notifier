# jind-ai notifier plugin template

A hello-world starter for a [jind-ai](https://github.com/takaaki-s/jind-ai) notifier plugin.
Clone with **"Use this template"**, run one script, and you have a working plugin. Replace
the hello-world body with real notification logic.

## Quick start (10 minutes)

**1. Use this template on GitHub** ("Use this template" button, not fork), then clone your new repo.

**2. Rename placeholders.** Run this before anything else — it rewrites `go.mod`, the
manifest, and README URLs in one shot:

```bash
./scripts/rename.sh github.com/<your-owner>/<your-repo>
```

Optional second argument overrides the plugin `name`:

```bash
./scripts/rename.sh github.com/<your-owner>/<your-repo> my-plugin-name
```

**3. Build and install locally:**

```bash
make build
jin plugin install --link .
```

`--link` symlinks your working tree into jin's plugin dir, so `make build` after a code
change is enough for jin to see the new binary — no reinstall needed.

**4. Trigger an event** (any status change on a jin session, e.g. run a claude prompt
under `jin`). The hello-world entrypoint prints the `JIN_*` event environment to stderr;
tail jin's plugin log to confirm.

## What to change

| File | What to change |
|------|----------------|
| `jind-ai-plugin.yaml` | `description`, `homepage`, `actions[].on` matchers, `actions[].popup` (if you show one), `timeout` (if the default 30s is not enough) |
| `cmd/notifier/main.go` | Replace the hello-world stderr echo with the actual notification |
| `LICENSE` | Fill in `YEAR` and `YOUR-NAME` (or pick a different license) |
| `README.md` | Rewrite this file to describe your plugin |

Do **not** re-add the module or plugin-name placeholders — `rename.sh` is one-shot.

## Manifest fields

`jind-ai-plugin.yaml` is the single source of truth for both runtime (jin loads it to
decide when to run your plugin) and the registry crawler (which reads the same file to
list your plugin). The template ships `schema_version: 2` — the multi-action shape —
so runtime fields (`entrypoint`, `on`, `popup`) live under each `actions[]` entry
rather than at the top level. Key fields:

- `schema_version` — `2`. v1 manifests are still accepted and normalised at parse
  time, but new plugins should be written as v2.
- `name` — must match `^[a-z][a-z0-9-]{1,63}$`. Registry-wide unique.
- `version` — strict semver (`0.1.0`, not `v0.1.0`).
- `jin` — semver constraint against jin's own version (e.g. `">=0.8.0"`).
  `schema_version: 2` requires jin 0.8.0 or newer.
- `install.source.build` — ordered commands that produce each `actions[].entrypoint`.
- `actions[].id` — must match `^[a-z][a-z0-9-]{0,31}$`; unique within the plugin.
  `actions[0]` is the implicit default action.
- `actions[].entrypoint` — path (relative to the plugin dir) executed for this action.
- `actions[].on` — event matchers (e.g. `status_changed`, `status_changed:permission`).
  Omit or leave empty for an action-only endpoint (invoked via `jin plugin run`).
- `actions[].label` — human-readable label shown in the palette and help popup.
- `actions[].popup` — optional preferred `width` / `height` (percent of terminal).
- `actions[].listener` — set `true` to hide the action from the palette/help popup
  while still firing on `on:` events. Requires a non-empty `on:`.
- `timeout` — max wall clock per invocation (default 30s).

See [jind-ai's plugin docs](https://github.com/takaaki-s/jind-ai/blob/main/docs/plugin-registry.md)
for the full schema and validation rules.

## Plugin event environment

The entrypoint runs once per matching event and receives the event on both stdin (JSON)
and env vars. The main ones:

| Var | Meaning |
|-----|---------|
| `JIN_EVENT` | Event name (`status_changed` or `action`) |
| `JIN_ACTION_ID` | ID of the manifest action that fired (`default` for the template's single-action shape) |
| `JIN_SESSION_ID` | jin session UUID |
| `JIN_STATUS` / `JIN_PREV_STATUS` | New / previous session status |
| `JIN_AGENT_KIND` | Agent adapter (e.g. `claude`) |
| `JIN_WORKDIR` | Session working directory |
| `JIN_NOTIFY_KIND` | `task-complete` / `permission` (when applicable) |
| `JIN_TMUX_PANE_ID` | tmux pane id of the session |
| `JIN_SOCKET` | Path to jin's IPC socket (talk back with `JIN_BIN`) |

## Test locally without publishing

```bash
jin plugin validate .        # runs the same checks CI will run
make test                    # go test ./... (add your own tests)
jin plugin install --link .  # symlink install; rebuild = new behavior
```

## Publish

1. Push to `main`.
2. Add repo topic `jind-ai-plugin`.
3. Cut a release: `git tag v0.1.0 && git push --tags`, then create a GitHub Release.
4. Within ~6 hours the registry crawler picks up your plugin. Verify with:
   ```bash
   jin plugin ls-remote | grep <your-plugin-name>
   ```

## Usage

### User keybinding (optional)

Users of your plugin can bind a shortcut key by adding to their jin config:

```yaml
# ~/.config/jind-ai/config.yaml
keybindings:
  plugins:
    <your-plugin-name>:  # match the `name:` field in jind-ai-plugin.yaml
      keys: ["M-n"]      # any tmux key notation
```

The binding lives in the outer tmux started by `jin ui`, so it fires from
both the TUI pane and the agent display pane. See jin's README for the
config schema and constraints.
