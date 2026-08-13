# Haoman plugin

Installs Haoman’s coding skills and the remote Haoman MCP connection in Cursor, Codex, and Claude Code.

Skills included: `haoman-guided-session`, `haoman-plan-then-build`, `haoman-establish-coding-repo`, and `haoman-virtual-cto`. After install, complete Haoman sign-in in the browser when the client prompts. Do not paste credentials into chat.

MCP endpoint: `https://www.haoman.ai/api/mcp/mcp`

## Codex

```bash
codex plugin marketplace add adridadou/haoman-kit
```

Then install **Haoman** from the Plugins Directory, using the Haoman marketplace as the source.

## Claude Code

```text
/plugin marketplace add adridadou/haoman-kit
/plugin install haoman@haoman
```

## Cursor

Add `adridadou/haoman-kit` as a plugin marketplace in Customize, then install **Haoman**.

```bash
cursor-agent plugin marketplace add https://github.com/adridadou/haoman-kit
```

## Local development

```bash
ln -s /absolute/path/to/haoman-kit ~/.cursor/plugins/local/haoman
```

Reload the Cursor window and confirm the four skills and the Haoman MCP server appear in Customize.

Canonical development of these files happens in the Haoman platform repository. This repository is the public install catalog.
