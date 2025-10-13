# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

### [Unreleased]

### ToDo

### Work In Progress

### Bugs/Hotfix
10/10/2025
- Fixed race condition issues.
- Fixed links for setting up and configuring the `AWS CLI`.

### Updated
10/13/2025
- Reduced create duration from `180s` to `120s`.

10/10/2025
- Renamed agents resource to be model-agnostic.

### Added
10/13/2025
- Integrated agent memory functionality.
- Implemented a custom `Agent Guardrail` to filter and block restricted content (e.g., profanity, PII, hate speech).
- Documented *Conversation State Poisoning* behavior and mitigation steps in `README.md`.

10/11/2025
- Implemented dynamic agent provisioning. Now supports creating and managing multiple `Amazon Bedrock Agents` (e.g., agent1, agent2) from a single configuration map.
- Implemented a robust agent preparation workflow. Deployment now automatically ensures the Bedrock Agent is fully prepared before creating an alias, eliminating race conditions and manual CLI steps.
- Added support for passing agent configuration via a single map. The module now accepts `agent_model_configs` instead of individual variables, simplifying module calls and supporting future agents.
- Added `agent_alias_ids` output. You can now easily retrieve a map of bare Bedrock Agent `Alias IDs` for use in other resources.
- Added explicit dependency to wait for Agent preparation completion. This ensures the agent is in the `PREPARED` state before creating the alias, preventing common deployment failures (`ValidationException`).
- Added `agent_model_arns` input for `IAM policy`. The `IAM role` for Bedrock agents now dynamically grants `bedrock:InvokeModel` permissions to all configured foundation models, simplifying security policy management.

10/10/2025
- Implemented agent stabilization and dependency management during initial deployment.
- Added AWS agent demo screenshot through AWS console in `README`.
