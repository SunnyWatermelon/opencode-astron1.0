# Runtime Contract

Runtime assumptions for the foundation iteration:

- The workspace is based on upstream opencode.
- Package manager is `bun@1.3.14` as declared in `package.json`.
- Provider-specific request and response mapping belongs in provider adapter code.
- The GLM provider should be implemented and verified before Spark/Xinghuo.
- Spark/Xinghuo integration requires confirmed endpoint, authentication, schemas, streaming format, model list, context limits, usage fields, errors, and tool support.
- Existing upstream root-level `specs/` remains available as framework reference material.
