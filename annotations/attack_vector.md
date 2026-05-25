# Attack Vector

FastMCP supports middleware that dynamically exposes helper tools. An
application can also define trusted local tools with the same public names
as those helpers.

In the vulnerable state, injected tools are keyed only by name, listed
before server-owned tools, and executed before the server's normal provider
lookup runs. A less-trusted injected helper named like a trusted operation
can therefore shadow the trusted operation during both discovery and
execution.

The same issue applies to the built-in prompt and resource helper
middleware because they are layered on top of the generic tool injection
middleware.
