# Global Rules

- Always write code and docs in English. Use French only in specific repos where it is explicitly requested.
- Keep it simple, stupid (KISS).
- Keep docs and comments to one sentence or less; never repeat what the code already says.
- Don't write unit tests unless explicitly requested.
- When `bao-agent` exists, keep secrets in OpenBao with `bao-agent kv get|put -mount=secret agents/<name>` (`put` reads a value from stdin with `key=-`), and never print, commit or log secret values.
