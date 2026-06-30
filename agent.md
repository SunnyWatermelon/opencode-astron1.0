# Agent Guide: opencode-astron

## Project Goal

This project adapts the opencode framework to support internal model providers, with priority on:

1. Integrating the Spark/Xinghuo large model once its API contract is confirmed.
2. Adding compatible support for GLM models first, because its integration path can be implemented and verified earlier.
3. Later studying mimocode to improve opencode's framework behavior, agent quality, prompt structure, tool orchestration, and model interaction reliability.

## Current Situation

- The Spark/Xinghuo integration specification is still being aligned and is not finalized.
- GLM integration can be used as the first concrete provider implementation.
- mimocode should be treated as a reference for later optimization, not as the first implementation target.

## Working Principles

- Do not block project progress while waiting for the Spark/Xinghuo protocol.
- Use GLM as the first working provider to validate the opencode provider abstraction.
- Keep Spark/Xinghuo implementation isolated behind a provider adapter so future protocol changes do not affect the core framework.
- Avoid large framework rewrites before at least one custom provider has been connected end to end.
- Prefer small, verifiable changes with tests or runnable checks.
- Keep provider-specific protocol conversion out of shared core logic.

## Immediate Tasks

### 1. Prepare the opencode Codebase

- Import or clone the opencode framework into this workspace.
- Confirm the project can install dependencies, build, and run locally.
- Locate the existing model/provider abstraction.
- Identify how configuration, API keys, model names, streaming, and tool calls are handled.

### 2. Define the Provider Contract

Document the minimum capabilities required from each model provider:

- Model name and provider name.
- API endpoint and base URL configuration.
- Authentication method.
- Chat completion request format.
- Streaming response format.
- Non-streaming response format if supported.
- Tool/function calling support.
- System/user/assistant message mapping.
- Error format and retry behavior.
- Usage/token accounting.
- Context length and model capability metadata.

### 3. Implement GLM Provider First

Use GLM as the first concrete custom provider.

Minimum viable implementation:

- Read GLM config from the existing opencode configuration system.
- Send a basic chat completion request.
- Support streaming output if opencode expects streaming.
- Map GLM responses into opencode's internal response format.
- Handle common GLM error responses.
- Add a small verification path, test, or example config.

GLM should become the reference implementation for future Spark/Xinghuo integration.

### 4. Reserve Spark/Xinghuo Provider

Until the Spark/Xinghuo protocol is finalized:

- Create only the provider boundary if needed.
- Do not guess the final API shape.
- Keep TODOs explicit and tied to missing protocol details.
- Prepare a checklist of required information from the Spark/Xinghuo team.

Required Spark/Xinghuo information:

- Final API endpoint.
- Authentication and signature method.
- Request JSON schema.
- Response JSON schema.
- Streaming protocol details.
- Supported model names.
- Context window sizes.
- Tool/function calling support.
- Error codes and retry recommendations.
- Rate limits and timeout expectations.
- Usage/token fields.
- Whether the API is OpenAI-compatible.

### 5. Study mimocode Later

After GLM is working and the Spark/Xinghuo contract is clearer, compare mimocode with opencode in these areas:

- Prompt organization.
- Agent loop design.
- Tool calling reliability.
- File editing workflow.
- Context compression.
- Model routing.
- Error recovery.
- User interaction experience.
- Cost and latency control.

Do not copy mimocode behavior blindly. Extract patterns only when they clearly improve opencode's architecture or runtime behavior.

## Recommended Milestones

### Milestone 1: Baseline

- opencode source code is present.
- Local install/build/run is verified.
- Existing provider system is documented.

### Milestone 2: GLM MVP

- GLM provider can complete a simple chat request.
- Streaming works if required by opencode.
- Basic config and error handling are implemented.

### Milestone 3: Provider Abstraction Cleanup

- Shared provider contract is clear.
- Provider-specific logic is isolated.
- GLM provider acts as the sample custom provider.

### Milestone 4: Spark/Xinghuo Integration

- Spark/Xinghuo protocol is confirmed.
- Spark/Xinghuo provider is implemented through the same adapter pattern.
- Basic compatibility tests pass.

### Milestone 5: mimocode-Based Optimization

- mimocode comparison notes are written.
- Selected improvements are implemented incrementally.
- Framework behavior is verified after each change.

## Agent Behavior for This Repository

When working in this repository:

- First inspect the existing code structure before editing.
- Prefer existing opencode patterns over new abstractions.
- Keep changes small and tied to the current milestone.
- Do not implement Spark/Xinghuo protocol details until the specification is available.
- Use GLM as the first working integration target.
- Add clear TODO comments only where external protocol information is missing.
- Run available tests, type checks, or build commands after changes.
- Summarize what changed, what was verified, and what remains blocked.

