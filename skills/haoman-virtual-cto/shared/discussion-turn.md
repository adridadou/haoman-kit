# Discussion turns (MCP)

`start_discussion` and `continue_discussion` run the Haoman turn in-request and
return when the reply is ready. They do **not** enqueue background work.

## After every turn

1. Keep `discussionId` from the tool result. Reuse it for the rest of the session.
2. Show `reply` (or each entry in `replies` from `start_discussion`) plainly.
3. If `savedDocuments` is non-empty, write each `content` to `suggestedLocalPath`
   immediately (create parent dirs). Do not wait until the session ends.
4. On tool error or client timeout: tell the user the Haoman turn did not finish.
   Do not invent a Haoman reply. Prefer `continue_discussion` on the same
   `discussionId` rather than starting a new discussion, unless the user asks.
5. Never start a new discussion only to recover a failed or timed-out turn.
