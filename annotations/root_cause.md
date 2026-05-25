# Root Cause

`ToolInjectionMiddleware` treats the injected tool name map as authoritative
before checking the server's existing tool registry.

Three related issues create the vulnerability:

1. Duplicate injected names are silently accepted, so the final dictionary
   entry wins without an explicit policy decision.
2. `list_tools()` prepends injected tools to the catalog returned by the
   server, allowing a helper with a colliding name to appear before the
   trusted operation.
3. `call_tool()` dispatches by checking the injected map first, so a
   colliding helper can execute instead of the trusted local tool.

The trust boundary is crossed when middleware-owned dynamic capabilities
are allowed to take precedence over application-owned server operations.
