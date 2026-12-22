# OpenCode via CodeCompanion

Requires Neovim 0.11+, an executable `opencode-acp` on Neovim's PATH, and an
authenticated OpenCode in the selected environment. The local launcher must start
OpenCode's ACP server over stdio in the container (with no extra stdout output),
forward the selected project directory as its working directory, and preserve
its exit status and stderr. Keep the launcher and its container-specific setup
outside this public repository. CodeCompanion is pinned to v19.27.0; Plenary
is already part of this configuration. Neovim's `markdown`
and `markdown_inline` Tree-sitter parsers must be available (`:checkhealth
codecompanion`). If needed, use `:TSInstall markdown markdown_inline`.

Open Neovim from the project directory. Select code with `v`, `V`, or `Ctrl-V`:

| Shortcut | Action |
| --- | --- |
| `<Space>oe` | Explain the selection, its callers and dependencies in Plan mode. Sends immediately. |
| `<Space>of` | Open a Build-mode draft with the selection. Add your request after `Requested change:`. |
| `<Space>oc` | Hide or reopen the latest chat to continue the conversation. |

Chats open in a full-height split on the right, without changing other split preferences.

In the chat, use `<C-s>` to send (or Enter in normal mode). For example, request
`Rename this variable and update its callers` or `Replace this implementation
with an iterative version and update its tests`. Each selection shortcut opens
a new chat. Follow-up messages in that chat keep its context and mode.

The selected text, including unsaved edits, is sent with its path and line range.
The change shortcut refuses to start or send messages while project file buffers
have unsaved changes, including follow-ups. Save them first; edits by OpenCode affect the real mounted files.
Review resulting changes with `:DiffviewOpen`.

The local `opencode-acp` launcher preserves its configured container mode and
existing credentials. Both the process and ACP session use the selected file's
Git root (including worktrees); outside Git, they use Neovim's
current directory. That directory is fixed per connection without changing
Neovim's cwd. If your container uses project-scoped authentication, use the
same root when authenticating manually. Host and project authentication are separate.

No HTTP port is published, no credentials are copied, and this does not attach to
an existing OpenChamber conversation. Client-side ACP filesystem and terminal
requests are rejected: agent tools must run inside the container. The cwd/dispatch hooks
use CodeCompanion's internal API, so keep the pinned release until tests are rerun.

CodeCompanion uses Ask approval mode, not automatic approval. OpenCode's own
permissions still apply: tools already allowed by its configuration may run
without a prompt. Plan mode and an explanation prompt are not a read-only sandbox.
HOME mode retains its broader access; this integration does not narrow its mounts.
HTTP-based inline, command, and background interactions are not configured.
Each chat keeps its initial Plan/Build mode: a request is not sent unless OpenCode
confirms that mode. Failed launcher processes report their exit code and recent
stderr in Neovim; check your container and authenticate OpenCode if needed.

## Tests

After the plugins are installed, run from this repository:

```sh
nvim --headless -u NONE -i NONE -l tests/opencode.lua
```

This uses the real CodeCompanion plugin with a fake ACP transport. It checks
selection snapshots, draft changes, follow-ups, Plan/Build selection, per-chat
project cwd, unsaved-buffer protection, and rejection of host-side ACP access.
It does not contact a model or require a container. `OPENCODE_TEST_PLUGINS` can override
the default plugin directory (`stdpath("data")/lazy`).
