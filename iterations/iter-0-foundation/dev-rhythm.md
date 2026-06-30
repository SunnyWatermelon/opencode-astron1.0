# Development Rhythm

Default rhythm for this iteration:

1. Inspect upstream opencode before editing.
2. Record the local command or contract being verified.
3. Make the smallest framework change needed for the current provider goal.
4. Run the narrowest useful verification.
5. Update task, plan, or session notes when the result affects future work.

Preferred checks:

- `bun install` once dependency installation is allowed.
- `bun run typecheck` for broad TypeScript verification.
- Targeted package scripts for provider-level work.
- A small manual smoke run once GLM configuration is available.
