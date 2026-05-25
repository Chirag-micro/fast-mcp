# Alternatives Considered

## Change only list order

Putting existing server tools before injected tools in `list_tools()` helps
the catalog, but it does not stop `call_tool()` from executing a colliding
injected helper.

## Change only call dispatch

Prioritizing server lookup during execution is necessary, but incomplete if
clients can still observe duplicate or misleading tool entries in the
catalog.

## Silently ignore duplicates

Dropping duplicate injected names without raising hides an unsafe
configuration error and can make behavior depend on list ordering.

## Rename built-in prompt/resource helper tools

Renaming only built-in helpers leaves generic `ToolInjectionMiddleware`
vulnerable and changes the public helper API unnecessarily.

## Disable helper middleware

Disabling all injected helpers removes legitimate functionality and fails
the requirement that normal helper tools, prompts, and resources continue
to work.
