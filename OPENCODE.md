# OpenCode ACP Setup

This Neovim configuration uses CodeCompanion to connect to OpenCode in a container.
The host-side `opencode-acp` launcher is machine-specific and is not included here.

1. Install Neovim 0.11+ and start this configuration to install its plugins.
   Run `:checkhealth codecompanion`; if needed, install the `markdown` and
   `markdown_inline` Tree-sitter parsers with `:TSInstall markdown markdown_inline`.
2. Make OpenCode available and authenticated in the container. Mount your project
   at the **same absolute path** as on the host: CodeCompanion sends that path
   as the ACP session's working directory.
3. Put an executable named `opencode-acp` on Neovim's PATH. It takes no arguments
   and must start `opencode acp` in that container, pass stdin and stdout through
   unchanged (with no banners on stdout), and preserve stderr and the exit code.
   Neovim starts it from the selected file's Git root, or its current directory
   outside Git; preserve that working directory inside the container.
4. Keep the launcher, container configuration, and credentials outside this
   repository. In Neovim, `:echo executable('opencode-acp')` should return `1`.
