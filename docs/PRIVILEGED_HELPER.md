# Privileged helper

MacCleaner currently uses an allowlisted admin bridge (`osascript` password prompt) for operations that need elevation (system caches/logs, DNS flush, snapshot thinning). Path allowlisting and shell quoting live in `PrivilegedPathPolicy` / `PrivilegedBridge`; keep deny markers and new call sites reviewed in PRs.

**Status:** SMAppService helper remains deferred (security audit L5). No change to the osascript bridge in this follow-up — finishing the helper needs a signed macOS packaging pass, not a docs-only swap.

Roadmap for a signed helper:

1. Package MacCleaner as a real `.app` bundle
2. Add `OpenCleanPrivilegedHelper` (or rename) as an SMAppService daemon
3. Sign app + helper with the same Team ID
4. Replace osascript prompts with XPC to the daemon (avoid stringly-typed shell)

See `Tools/OpenCleanPrivilegedHelper/` for the scaffold.
