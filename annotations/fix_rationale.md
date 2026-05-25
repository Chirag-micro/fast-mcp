# Fix Rationale

The fix keeps dynamic helper tools working while preventing them from
shadowing trusted server-owned operations.

Injected tool names are validated for duplicates when the middleware is
constructed. During discovery, the server's tool list is resolved first and
colliding injected tools are omitted from the returned catalog. During
execution, the server's normal lookup is attempted first; only if that
lookup reports the tool as missing does the middleware fall back to the
injected helper.

This addresses both surfaces of the bug: what clients see in the tool
catalog and what actually executes when a name is called.
