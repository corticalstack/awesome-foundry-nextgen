# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Lab 10-06, Foundry IQ knowledge base with Microsoft Retriever 1 (preview). The knowledge base plans its searches with Retriever 1, which Foundry IQ hosts, so no planning model is deployed. An agent writes the cited answer over MCP.
  - Retriever 1 is not available in Sweden Central, where the lab-10 search service lives, so `r1-search.bicep` deploys a second Basic search service in North Europe with the standard knowledge retrieval plan and the role assignments the notebook and the project need.
  - `azure-search-documents` is now `>=12.2.0b1`, the first release with the Retriever 1 model class and the `2026-11-01-preview` API version.
  - `iq_helpers.create_mcp_connection` takes an optional `api_version` for the MCP endpoint.
- Lab 08-13, long-running conversations for a newsletter. One Foundry conversation per edition of the fictional Contoso Daily Brief contains the edition's articles and has the edition id in its metadata.
  - 08-13-01 creates `newsletter-agent`, a prompt agent with no tools, and one conversation per edition, then asks a first question in each.
  - 08-13-02 starts from a fresh kernel with no stored ids: it lists the conversations on the agent endpoint, finds one by edition id, reads its history back, resumes it by conversation id and updates its metadata.
  - 08-13-03 repeats the flow on `newsletter-hosted-agent`, a hosted agent deployed from source with `create_version_from_code`: the conversation calls are the same, and the edition seeded into the conversation reaches the model through the agent's own code.
  - The five editions are in `assets/contoso-daily-brief-dataset/`, so the lab needs no news API key.

## [0.11.0] - 2026-11-12

Two new agent labs, and the existing labs move off retiring models and the hosted-agent preview. Lab 08-05c gives each user of one agent their own access to a third-party MCP server through Entra user delegation, and lab 08-12 deploys a hosted agent from source code and manages its sessions. `o3-deep-research` and `gpt-4.1-mini` are replaced before they retire, and the 08-06 agent evaluators produce scores for the first time.

### Added

- Lab 08-05c, per-user access to an MCP server you do not own ([#54](https://github.com/corticalstack/awesome-foundry-nextgen/issues/54)). One `news-desk-agent` serves two users whose news categories are Entra app roles; Foundry calls the GNews MCP server on each user's behalf (`AgentOnBehalfOfUser` under the `AgentBlueprint` endpoint scheme), and an enforcement point reads the user's roles from the token.
  - Track A (08-05c-02) is a FastMCP wrapper on Container Apps that filters `tools/list` per user and denies any other call.
  - Track B (08-05c-03) is an MCP pass-through API with an inbound policy on the core APIM gateway.
  - 08-05c-02 ends by revoking one of user B's roles, and 08-05c-04 gives it back for another run of both tracks ([#57](https://github.com/corticalstack/awesome-foundry-nextgen/issues/57)).
  - `docs/diagrams/` has a diagram of each track and `08-05c-ticket-flow.html`, an animated walk-through of the sign-in, the on-behalf-of token exchange and the gateway's checks.
- The MCP guide (08-05-00, section 6) lists Microsoft Entra user delegation as a sixth authentication method.
- Lab 08-12, a hosted agent deployed from source code, and its sessions ([#50](https://github.com/corticalstack/awesome-foundry-nextgen/issues/50)). `contoso-rm-notes-agent` is a meeting-notes assistant on `project-alpha` whose four tools read and write under `$HOME`, so every session operation is visible.
  - 08-12-01 zips the agent and registers it with `create_version_from_code`, with no container build. It compares `remote_build` (the service runs pip from `requirements.txt`) with `bundled` (wheels shipped in `packages/`), verifies the deployed zip by its SHA-256, and finds the idle timeouts the service accepts: 120 to 3,600 seconds.
  - 08-12-02 covers platform-created and explicit sessions, `$HOME` isolation between sessions, file upload and read-back, idle timeout and resume, `stop_session` (keeps the files) and `delete_session` (removes them).

### Changed

- Lab 12 moves from `o3-deep-research`, which retires on 2026-11-19, to `gpt-5.6-sol`, deployed on the research hub as `deep-research` ([#46](https://github.com/corticalstack/awesome-foundry-nextgen/issues/46)). The research loop moves to the Responses API, because `gpt-5.6-sol` rejects reasoning together with function tools on Chat Completions. A new APIM policy on the `responses` operation routes the model to the research hub.
- `CHAT_MODEL` moves from `gpt-4.1-mini`, now deprecated, to `gpt-5.4-mini`. Model names are updated across Bicep, notebooks, helpers and docs, including the model list on every APIM connection, which decides the models a prompt agent can reach. Lab 15 sends `max_completion_tokens`.
- 08-06 evaluates the agent through the Responses API. 08-06-01 calls the agent that way, and 08-06-03 scores the stored responses with cloud evaluation (`builtin.intent_resolution`, `builtin.tool_call_accuracy`, `builtin.task_adherence`). This replaces `AIAgentConverter`, which failed on `azure-ai-projects` 2.x.
- Hosted agents follow the general-availability API ([#48](https://github.com/corticalstack/awesome-foundry-nextgen/issues/48)):
  - Capability host creation is removed from 08-03-01 and 08-10b-01, where it also waited 2 to 5 minutes, and from the 08-10, 08-10c and 08-11 Bicep.
  - The `Foundry-Features: HostedAgents=V1Preview` header is removed from 08-10, 08-10b, 08-10c and 08-11.
  - The docs say the agent runs in a per-session sandbox on Microsoft-managed compute, not on a capability host.
- `scripts/scrub_notebooks.py` redacts the base64 subscription ID in Foundry portal links, and keeps each notebook's JSON layout when it rewrites one.

### Fixed

- 08-05 and 08-05b: the MCP Function apps stopped serving when a tenant policy turned off public network access on their storage accounts, while the apps still reported `Running` ([#51](https://github.com/corticalstack/awesome-foundry-nextgen/issues/51)). 08-05-01 and 08-05b-01 now tag the resource group and the storage account `SecurityControl=Ignore` at creation, and both lab overviews give the recovery steps.
- 08-06-05 passed with every model-graded metric empty. The prompty evaluators now set `is_reasoning_model=True`.
- 08-05-01 and 08-05b-01 reused the existing agent version, and its old model, when re-run with a new model. They now create a new version when the model changes.
- 08-04: a failed Memory API call now fails its cell.
- 08-10c: its committed outputs held 85 absolute local paths, now replaced with `<repo-root>`.
- The 08-05 and 08-05b unit test suites now pass in one pytest session.

### Removed

- `docs/gpt-4o-to-gpt-5.1-migration-research.md`, the research notes behind 07-02. The notebook no longer links to them.

## [0.10.0] - 2026-10-07

Every dependency on its current release, and automated checks that catch the next breaking one ([#31](https://github.com/corticalstack/awesome-foundry-nextgen/issues/31)). The core Foundry SDKs move to Agent Framework 1.20, `azure-ai-projects` 2.7 and `openai` 3; the hosted-agent containers move to the current Copilot SDK, Agent Framework and AgentServer releases; the fine-tune lab moves to torch 2.14. A weekly canary tests the newest releases offline, and a weekly live run executes the notebooks against Azure. Three labs were broken on `main` and are fixed: the lab 11 knowledge bases, the 08-05-03 tool catalog and the lab 15 GPU jobs.

### Added

- `scripts/check_imports.py` executes every distinct third-party import in the notebooks, helper modules and container sources, so `from pkg import Name` fails when a release removes `Name`. That is how `azure-ai-projects` 2.3.0 broke the hosted-agent notebooks while every unit test passed.
- `scripts/check_sdk_kwargs.py` compares the keyword arguments of every call to a generated model class from `azure-ai-projects`, `azure-search-documents`, `azure-ai-agents` and `azure-ai-evaluation` with the fields the installed class defines. It catches removed fields, such as `HostedAgentDefinition`'s `image` in 2.7, which import checks miss.
- `scripts/run_notebooks.py` runs notebooks headless from the ordered manifest `scripts/notebooks.txt` (tags `weekly`, `deploy`, `ingest`, `long`, `manual`, plus scripted `input()` answers). It prints only what is safe for public logs: notebook, status, seconds, failing cell and exception type. The kernel's own stdout and stderr are discarded unless `--verbose`.
- GitHub Actions:
  - `offline-checks.yml` on pull requests and `main`: lock check, imports, SDK keyword arguments, the pytest suites, every hosted-agent image build with an import check inside it, and every MCP Function app install.
  - `dependency-canary.yml`, Mondays 05:00 UTC: reruns the offline checks against the newest allowed releases on a throwaway checkout and opens a tracking issue on failure.
  - `live-notebooks.yml`, Mondays 07:00 UTC: runs the `weekly` notebooks against Azure through an OIDC federated credential (no stored Azure password). A notebook that fails is rerun on the committed lock to tell a package regression from Azure drift.
  - `azure-login-check.yml`: a manual check that the workflows can sign in to Azure.
- `CONTRIBUTING.md` "Automated checks" section describing the above and the manifest.

### Changed

- `uv.lock` is committed, so a fresh clone installs the versions the notebooks were last run with. `prerelease = "if-necessary-or-explicit"` stops alphas and release candidates of unrequested packages entering the lock.
- Core SDKs, which move together because each caps another:
  - `agent-framework-core` / `-openai` / `-foundry` 1.0.0rc6 to 1.20.0 / 1.15.0 / 1.14.0. `agent-framework-azure-ai`, abandoned at rc6, is dropped; `AzureAISearchContextProvider` now comes from `agent-framework-azure-ai-search`.
  - `azure-ai-projects` 2.1.0 to 2.7.0, `openai` 2.38.0 to 3.24.0, and `azure-search-documents` 11.7.0b2 to 12.1.0b2 (the preview line, which the Agent Framework search provider needs for answer synthesis).
  - `azure-ai-agents`, `azure-ai-evaluation` and `azure-identity` to their current releases. `azure-ai-agents` is now declared (08-06-01 imports it); `azure-mgmt-cognitiveservices` and `rich` are dropped, since nothing imports them.
  - API migrations: hosted agents register with `protocol_versions` and `container_configuration=ContainerConfiguration(image=...)` (08-03, 08-10, 08-10b, 08-10c, 08-11); the knowledge-base output-mode and reasoning-effort classes moved to `azure.search.documents.knowledgebases.models` (10-03, 11-03); lab 11's `WorkflowBuilder` uses `output_from`.
- Hosted-agent containers and MCP Function apps keep their intent in `requirements.in` and exact pins in a compiled `requirements.txt` (the compile command is in each header). Container base images are pinned by tag. The deploy notebooks build from the committed files instead of regenerating them.
- 08-10, 08-10b and 08-10c: `github-copilot-sdk` 0.3.0 to 1.0.16 and `azure-ai-agentserver-invocations` 1.1.0 to 1.2.0. `CopilotClient` takes keyword options in 1.x, and time to first token arrives as a `timedelta`; `tracing.py` still records milliseconds.
- 08-03: Agent Framework 1.20 and `azure-ai-agentserver-responses` 2.2.0, built on `agent-framework-core` rather than the meta-package, which pulled in about 20 pre-release integrations `main.py` never imports. The agent registers Responses protocol version 2.0.0, because the new hosting package rejects requests that lack the per-request user and call IDs the platform only sends on 2.0.0.
- 08-11: `azure-ai-agentserver-invocations` 1.2.0 and `claude-agent-sdk` 0.2.164 (verified offline only; the lab's Claude deployment is still blocked by Marketplace policy).
- 15: torch 2.14.1 and peft 0.21.2 locally, with transformers held at 4.53.3 for Phi-4-mini's remote code. The ACA GPU jobs pin their image to tag 58 instead of `:latest` and pin accelerate, datasets, peft and olive-ai to the lock.
- 14-01 and 14-02 no longer open with an unpinned `%pip install`.
- 05-01 and `.env.example` no longer list `contoso-pmo-project`, retired in May.
- Notebook outputs refreshed on the upgraded SDKs.

### Fixed

- Fresh clones could not run the hosted-agent notebooks: with `uv.lock` gitignored, a new clone resolved `azure-ai-projects` 2.4.0, which had removed `AgentProtocol`.
- 11: Azure AI Search rejects APIM endpoints in knowledge base model configurations, so 11-03, 11-04 and 11-05 failed. The knowledge base model now calls the core account, and `core-search-rbac.bicep` grants the search service's managed identity access to it (the same fix lab 10 got in 0.9.0).
- 08-05-03 used `contoso-pmo-project`, which no longer exists, so every run failed with `ResourceNotFound`. It now uses the admin project, and its catalog listing masks the Function key embedded in connection targets.
- 08-03:
  - It stopped with a `NameError` on `CORE_CONNECTION` before registering the agent.
  - Re-running it never rolled out a rebuilt image: `create_version` returns the existing version when the definition is unchanged, and the image was referenced by `:latest`. It now registers the build by digest.
  - `ask()` printed HTTP 500s and failed responses and carried on, so the notebook passed with no answers. It now raises, and Step 7 waits for the new role assignments itself.
- 08-10c stopped with `KeyError: 'image'` on versions registered with the new definition shape, and the health summaries in 08-10, 08-10b and 08-11 would have reported the image as `None`.
- 15: Microsoft rebuilt the GPU jobs' base image, and `pip install` failed on it (`Permission denied` removing the image's own packages) before training started. The jobs now install into a venv layered on the image. 15-02 and 15-03 also passed when their GPU job failed; they now raise.

## [0.9.0] - 2026-09-22

Three new labs plus repo-wide fixes. Two labs were broken on `main`: the Foundry IQ knowledge bases stopped answering after Azure AI Search began rejecting APIM endpoints for knowledge base models, and the hosted Copilot SDK containers no longer started when rebuilt. Both are fixed and re-verified end to end against Azure.

### Added

- New `07-model-inference/07-02-migrate-gpt-4o-to-gpt-5.ipynb`: a live migration of a GPT-4o workload to the `gpt-5-mini` reasoning model through the same APIM gateway as 07-01. Walks the six gotchas the model-class change introduces - sampling parameters rejected with HTTP 400, `max_tokens` renamed to `max_completion_tokens`, hidden reasoning tokens inside the output budget, the empty-answer trap, reasoning effort versus latency, and `system` versus `developer` role - then the Chat Completions to Responses shift with `previous_response_id`, verbosity and typed streaming events. `docs/gpt-4o-to-gpt-5.1-migration-research.md` carries the source research. The README already linked this lab; the notebook it pointed at was missing.
- New `08-agents/08-11-hosted-claude-agent-sdk-agent` section: the Claude counterpart to 08-10. A Claude Agent SDK container (`ClaudeSDKClient` behind `azure-ai-agentserver-invocations`) deployed as a Foundry hosted agent, with inference from a Foundry-deployed `claude-sonnet-4-6` over `/anthropic/v1/messages` using the per-agent managed identity (`CLAUDE_CODE_USE_FOUNDRY=1` + `ANTHROPIC_FOUNDRY_RESOURCE`). **Not validated end to end**: the notebook has no outputs because Claude deployments subscribe to an Anthropic Marketplace offer, which the lab subscription's tenant policy blocks (`Marketplace Subscription purchase eligibility check failed`) even with Claude quota available. The overview lists that as a prerequisite.
- New `08-agents/08-10c-hosted-copilot-sdk-agent-runtime-model` section: answers whether a chat UI can switch a hosted agent's model or reasoning effort mid-conversation, and what telemetry a hosted agent produces out of the box. Runtime switching belongs to the container, not the platform: an agent version is immutable, but the invocations protocol hands the request body over untouched, so `main.py` reads optional `model` / `reasoning_effort` fields, validates them against `AZURE_AI_ALLOWED_MODELS`, and calls `session.set_model()` on the live Copilot session, which preserves the conversation history. Verified both with a logging proxy on the outgoing `/openai/v1/responses` calls and hosted: all model calls matched the UI selection, `gpt-5.4` used 163 reasoning tokens at `high` versus 26 at `low`, and the agent kept one version with the same image digest. Self-contained: its own Bicep provisions the resource group, Foundry account and project, capability host, registry, Application Insights and the three model deployments the UI switches between.
- Telemetry walk-through in 08-10c separating the three layers: the platform's `invoke_agent` record (no code), the injected `FOUNDRY_*` environment variables plus the per-session container log stream and exported Python logs (no code), and the per-model-call `chat <model>` spans with reasoning effort and token usage (`tracing.py`). Notes that the platform marks an invocation successful even when the container returns HTTP 400.

### Changed

- Every notebook now declares the repo's own `.venv` kernel. 29 of the 51 notebooks named a `foundry-samples` kernel that runs the interpreter of an older `foundry-nextgen` checkout; the rest used mixed display names. Metadata only.
- `08-agents/08-00-what-is-an-agent.md` chapter index: added the rows missing for `08-09`, `08-10` and `08-10b`, then `08-11` and `08-10c`. The README agents row said "eleven sub-labs" while its table listed thirteen; it now reads fifteen.
- `presentation.html` is no longer tracked. The talk deck is personal presentation material rather than lab content, and nothing in the repo linked to it.
- `13-guardrails/13-03-demo-guardrails.ipynb` gained a `model_refusal` category: the harmful-content and protected-material prompts sit below the content filters' severity thresholds, so the request reaches the model and the model declines it. That is defence in depth rather than a guardrail block, and the notebook now says so instead of scoring it as a failure.
- `.lycheeignore` excludes `api.applicationinsights.io`, used as an auth scope and REST endpoint in 08-10c rather than a browseable page.

### Fixed

- `10-foundry-iq`: Azure AI Search now rejects APIM and custom domain endpoints in knowledge base model configurations (`InvalidRequestParameter`), on create **and** on retrieve, so `arxiv-nlp-kb` failed on every query and took 10-05's `kb_standard` tool with it. The knowledge base model now points at the core account with no API key, and a new `core-search-rbac.bicep` module grants the search service managed identity Cognitive Services User on `aif-core-{suffix}` from `main.bicep`. Query-time embeddings (the integrated vectorizer) and the agent's own model calls still go through APIM; both were verified working. 10-03 and 10-05 rerun end to end.
- `08-10` and `08-10b` container images failed to start when rebuilt, for two independent reasons: `azure-ai-agentserver-invocations==1.0.0b4` declared `azure-ai-agentserver-core>=2.0.0b4` with no upper bound and now resolves core `2.2.0b1`, which removed `CHAT_ISOLATION_KEY`; and `github-copilot-sdk>=0.2.0` now resolves `1.0.14`, which removed `SubprocessConfig`. Pinned to `azure-ai-agentserver-invocations==1.1.0` (caps core below 2.2.0) and `github-copilot-sdk==0.3.0` (the version the deployed images run). Both notebooks rerun end to end on rebuilt images.
- `13-guardrails`: `13-01` left `customBlocklists` empty because attaching a blocklist used to break the Responses API with HTTP 500 on happy-path calls. That service bug is fixed, and the notebook had drifted from the live policy, so re-running it would have detached the blocklist, deleted the portal-added financial-data protection filters and cut the deployment from 1306K to 30K TPM. The RAI policy now attaches `bank-demo-blocklist` on prompt and completion, includes the financial-data filters, and the deployment cell keeps a higher existing capacity. 13-03 scores 24/24.
- `07-model-inference/07-01`: the committed outputs showed Teams Beta, Delta and Gamma failing with `Connection 'core-<team>' not found`. Their APIM connections had been deleted from the projects on `aif-spoke-multi` (the 05-04 redeploy troubleshooting cell removes them). Recreated with each team's `foundry-gateway-<team>` key and the notebook rerun, so all four teams answer through the gateway.

## [0.8.12] - 2026-06-01

A new `08-agents` lab: the 08-10 Copilot SDK container rehosted on the shared 1:N multi account, taking its inference from the APIM core gateway.

### Added

- New `08-agents/08-10b-hosted-copilot-sdk-agent-multi` section: the "B" variant of 08-10 that rehosts the **identical** Copilot SDK container on the existing shared `aif-spoke-multi` (1:N) account from 05-04, with inference from the APIM core gateway instead of a local model deployment. The lab is **self-contained** - it ships its own copy of the container source (`src/github-copilot-invocations/`) and demo data (`data/`), with no dependency on 08-10. The `08-10b-01` notebook mints a dedicated `foundry-gateway-copilot-sdk` APIM subscription, deploys a `gpt-5-mini` reasoning model on the gateway backend (`aif-core`), deploys the project + ACR Bicep, enables the account-level capability host (idempotent REST `PUT`), builds the agent image, registers + role-grants the hosted agent in APIM-direct mode, then runs the smoke tests and the M365 analytics demo.
- 08-10b points the Copilot SDK container **directly at the APIM gateway** (`base_url = <apim>/openai`, the subscription key in the `api-key` header, bare reasoning model `gpt-5-mini`), bypassing the Foundry project connection. Reason: Foundry's connection model-gateway (bring-your-own-model via an `ApiManagement` connection) is [supported only for *prompt* agents](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/ai-gateway) - a hosted agent calling the Responses API through a `connection/deployment` model string forwards the qualified name upstream and fails with `DeploymentNotFound`. A *reasoning* model is required because the Copilot CLI's Responses protocol carries encrypted reasoning content (`gpt-4.1-mini` returns `Encrypted content is not supported`). `main.py` gained an additive, env-driven APIM-direct branch (active only when `APIM_BASE_URL` + `APIM_KEY` are set); the standalone 08-10 path is unaffected. The reasoning model is deployed on the core account (`aif-core`), so `rg-foundry-multi`'s `deny-model-deployments` policy is untouched; agent RBAC is AcrPull + Foundry User only (the gateway key, not the managed identity, pays for inference). Tradeoff: the gateway key lives in the container env var (Key Vault connection or managed-identity-to-APIM noted as hardening).
- `08-10b-00` documentation: the 1:N governance framing and the why-direct-not-connection rationale (with the prompt-agents-only citation, the reasoning-model requirement, and the api-key-in-env tradeoff).

### Changed

- README `08-agents` sub-lab table: added a row for `08-10b`.

## [0.8.11] - 2026-05-30

Two new `08-agents` labs: invoking a Foundry agent over raw REST, and deploying a GitHub Copilot SDK agent as a Foundry hosted agent.

### Added

- New `08-agents/08-09-invoke-agent-via-rest` section: three notebooks that invoke a Foundry agent over raw REST (the responses API) instead of the SDK - `08-09-01-rest-single-shot`, `08-09-02-rest-multi-turn`, and `08-09-03-rest-streaming` - plus an `08-09-00` overview. Closes the gap where the repo only demonstrated agent consumption through the SDK.
- New `08-agents/08-10-hosted-copilot-sdk-agent` section: deploys a GitHub Copilot SDK agent (`CopilotClient` plus the `azure-ai-agentserver-invocations` protocol) as a Microsoft Foundry hosted agent. The `08-10-01` notebook walks Bicep (`az deployment sub create`), `az acr build`, and `AIProjectClient.agents.create_version`, with a two-pass register and bootstrap-version delete, runtime role grants on the per-agent managed identity (AgentIdentity), a smoke test, and an M365 license-analytics demo.
- BYOK Foundry model path in 08-10: the Copilot SDK routes inference to a Foundry-deployed `gpt-5.4-mini` over the project endpoint (`<project>/openai/v1/`, token audience `ai.azure.com`) via Managed Identity, with a `GITHUB_TOKEN` Copilot-model fallback.
- M365 license-analytics demo (Step 7) with markdown tables rendered inline (a new `render=True` mode on the notebook's `invoke()` helper) and an agent-generated, downloadable cost-by-department chart: the agent renders the chart (matplotlib, pip-installed into its own session shell, with a dependency-free SVG fallback) into the session sandbox, and the notebook retrieves it with a new `download_session_file()` helper (the read counterpart to `upload_session_file()`).
- `08-10-00` documentation covering the two-layer agentic loop (the outer Foundry-protocol shell in `main.py` versus the inner Copilot CLI reason/act/observe loop), the BYOK wiring, and the agent permission model (`PermissionHandler.approve_all` as the yolo-equivalent, a four-layer "what the agent is allowed to do" table, and tool-call observability).
- OpenTelemetry tracing (`tracing.py`) mapping Copilot `SessionEvent`s to GenAI-semantic-convention spans (`invoke_agent` parent with `execute_tool` and `chat <model>` children), surfaced in the Foundry portal Tracing tab.

### Changed

- `pyproject.toml`: bumped `azure-ai-projects` from `>=2.0.0b1` to `>=2.1.0` (required for the hosted-agent `agents.create_version` API used by section 08-10).

### Removed

- `pyproject.toml`: dropped the unused `azure-ai-inference>=1.0.0` from the `finetune` dependency group. It had zero usages in the repo and its `>=1.0.0` floor conflicted with `agent-framework-azure-ai`'s `<1.0.0b10` pin, blocking `uv lock`.
- Deleted an accidentally-committed upstream `.git` directory and azd scaffolding (azure.yaml, agent.yaml, git hook samples, pack files) from the old `08-agents/08-09` path.

## [0.8.10] - 2026-05-27

End-to-end fixes for the section 15 fine-tuning pipeline. The pipeline failed at multiple points; this release fixes them in sequence.

### Fixed

- `15-fine-tune/15-01-data-preparation.ipynb` failed at cell 3 with `ModuleNotFoundError: No module named 'torch'`. Two underlying issues: (1) `torch`, `transformers`, `peft`, `matplotlib`, `azure-storage-blob`, and `azure-ai-inference` were never declared in `pyproject.toml`, and (2) cell 2's inline `%pip install` silently failed in the uv-managed `.venv` (which doesn't ship `pip`, so `%pip` prints `No module named pip`). Same import-failure pattern would have hit `15-04-local-inference.ipynb`, which depends on torch/transformers/peft but had no install cell at all.
- `15-fine-tune/15-01-data-preparation.ipynb` cell 8 then failed with `OpenAIError: Missing credentials` because `FINETUNE_GATEWAY_KEY` was missing from `.env`. The Bicep at `15-fine-tune/main.bicep` does not create a dedicated `foundry-gateway-finetune` APIM subscription (unlike 10-01 / 11-01 which provision their own), so this env var was never going to be set. The teacher-model call only needs any valid APIM key, so the cell now reuses `ALPHA_GATEWAY_KEY` (already in `.env` from the project-spoke deployment). This removes a phantom env variable and one redundant Azure resource.
- `15-fine-tune/15-02-fine-tune.ipynb` ACA job failed with `The specified resource name length is not within the permissible limits`. Container name `"ft"` violated Azure Storage's 3-63 character minimum. The container creation silently failed (because the helper used `check=False`), then the in-job blob download from `"ft"` errored visibly. Renamed to `"finetune"` in 15-02 / 15-03 / 15-04 cell-3 constants and in `15-fine-tune/main.bicep` (which had the same bug). `azure_infra.py` takes the name as a parameter so no source change there.
- `15-fine-tune/15-03-evaluate.ipynb` raised `NameError: name 'eval_dataset' is not defined` when run in a fresh kernel. It implicitly relied on `eval_dataset` / `reports_data` / `env_id` / `accuracy` being in memory from 15-01 + 15-02. Cell 3 now re-derives all four: `eval_dataset` via `iss_utils.get_evaluation_dataset()`, `reports_data` via NASA fetch (~30s), `env_id` via `az containerapp env show`, and fallback teacher/base accuracies with comments explaining how to override. Also added `import pandas as pd` and `from IPython.display import display` to the imports cell (previously caused `NameError: pd not defined` in the comparison cell) and fixed an outdated `"DeepSeek-V3.2 (Teacher)"` label in the summary table to match the actual teacher (`gpt-4.1-mini`) used throughout the chain.
- `15-fine-tune/15-04-local-inference.ipynb` failed with `ImportError: cannot import name 'LossKwargs' from transformers.utils`. Phi-4-mini's custom remote modeling code (`modeling_phi3.py` from the Hugging Face hub) imports symbols (`LossKwargs`, etc.) that were removed in transformers 5.x. The `[finetune]` dep group's `transformers>=4.40.0` constraint allowed 5.x to be pulled in. Tightened to `>=4.46.0,<5.0.0` with a comment explaining the upper bound; matches the `transformers==4.53.3` pin the ACA fine-tune job uses inline.
- `15-fine-tune/15-04-local-inference.ipynb` `generate()` emitted a "The attention mask is not set and cannot be inferred" warning because `apply_chat_template` returned just the input_ids tensor and Phi-4-mini has `pad_token == eos_token`. Reworked to use `apply_chat_template(..., return_dict=True)` and pass `**inputs` to `generate()` so both `input_ids` and `attention_mask` are present.

### Added

- New `[dependency-groups] finetune` entry in `pyproject.toml` declaring the heavy ML dependencies needed for section 15 (`torch>=2.0.0`, `transformers>=4.46.0,<5.0.0`, `peft>=0.10.0`, `matplotlib>=3.7.0`, `azure-storage-blob>=12.20.0`, `azure-ai-inference>=1.0.0`). Users run `uv sync --group finetune` once before opening section 15. Base install stays lean for everyone else (~3 GB saved when section 15 isn't needed). Matches the pattern used for `azure-ai-evaluation[redteam]` in section 14.
- Committed `15-fine-tune/data/train.jsonl` (100-example synthetic+real distillation training set generated against the gpt-4.1-mini teacher). Useful as a fixed artifact so 15-02 can be re-run without regenerating the data (saves ~200 teacher calls), and readers can inspect what the LoRA trains on. The `15-fine-tune/data/` directory remains gitignored - `train.jsonl` is tracked explicitly via `git add -f`.
- New entries in `.gitignore` for section 15 artifacts that should not be committed by accident: `15-fine-tune/data/` (regenerable training JSONL), `15-fine-tune/models/` (~350MB of LoRA adapter weights), `15-fine-tune/eval_job.json` and `15-fine-tune/job.json` (contain real subscription IDs when written by local runs).

### Changed

- Cell 2 of `15-01-data-preparation.ipynb` converted from a broken `%pip install` code cell to a markdown cell that points readers at the `uv sync --group finetune` command and explains why `%pip` doesn't work in this venv.
- Updated `15-00-fine-tune.md` prerequisites: step 4 now specifies `uv sync --group finetune`, with a note explaining what the group includes and why the base install was kept lean. Step 2's `.env` block now references `ALPHA_GATEWAY_KEY` (no separate `FINETUNE_GATEWAY_KEY`), step 5's `az deployment` command uses `$ALPHA_GATEWAY_KEY` as `apimSubscriptionKey`. A note above the block explains the rationale.
- Reduced default `TARGET_TOTAL` in `15-01-data-preparation.ipynb` from 500 to 100 (demo-sized, ~200 teacher calls), with a rationale block above the constant and an expanded markdown header pointing readers at the literature's 500-2000 sweet spot for narrow classification distillation and noting that cost / runtime scale linearly with the knob.

## [0.8.9] - 2026-05-27

### Added

- New [14-00-red-teaming.md](14-red-teaming/14-00-red-teaming.md) section overview: introduces the AI Red Teaming Agent (PyRIT), the region constraint, the two notebooks, the callback/APIM architecture, and links to the official Microsoft docs + PyRIT GitHub. Brings section 14 in line with every other section's `NN-00-*` intro page.
- Committed PyRIT scan output artifacts (`14-red-teaming/redteam_basic_output/` and `14-red-teaming/redteam_advanced_output/{strategies,multilang,custom}/`) so readers can see what the scans produce without running them. ~110KB total, no tenant identifiers.
- Added `14-red-teaming/custom_attack_prompts.json` as the source-of-truth seed file for the custom-objectives scan.
- Re-added the `[redteam]` extra to `azure-ai-evaluation` in `pyproject.toml` (pulls in PyRIT for section 14).

### Changed

- Renamed PyRIT `scan_name` arguments from the legacy `Lab16-*` form to descriptive `redteam-*` names (escaped the 0.8.0 "Lab N" cleanup): `Lab16-Basic` → `redteam-basic` in `14-01-red-team-basics.ipynb`; `Lab16-Advanced/MultiLang/Custom` → `redteam-advanced/multilang/custom` in `14-02-red-team-advanced.ipynb`. Updated in source cells and in cached outputs / committed scan JSON.
- Refreshed cached outputs in `13-02-create-bank-agent.ipynb` and `13-03-demo-guardrails.ipynb` from runs against the now-fixed `customBlocklists`-empty policy. Confirms the bank agent + 13-03 demo run cleanly via the agent_reference / Responses API path.

### Fixed

- Scrubbed absolute local paths (`/home/jp/...`) from cached outputs and stack traces in `14-01-red-team-basics.ipynb` (6 occurrences) and `14-02-red-team-advanced.ipynb` (80 occurrences), replaced with `<repo-root>` and `<uv-python>` placeholders per the notebook-output hygiene policy in `CONTRIBUTING.md`.

## [0.8.8] - 2026-05-27

### Fixed

- `13-guardrails/13-02-create-bank-agent.ipynb` (and the demo runner in `13-03`) returned `InternalServerError: 500` on every Responses API call. Root cause empirically isolated: when ANY `customBlocklists` entry is attached to the RAI policy (Prompt-side, Completion-side, or both), the Responses API runtime returns 500 on happy-path content while still correctly returning 400 `content_filter` on blocked content. Same policy works fine through Chat Completions. This is the service-side analogue of the Java SDK array-shape issue [#49196](https://github.com/Azure/azure-sdk-for-java/issues/49196).
- Fix applied in `13-01-configure-bank-guardrails.ipynb`: `customBlocklists` is now an empty list. The `bank-demo-blocklist` resource is still created (so it shows in the portal and can be re-attached with two lines once the service bug is fixed), but the attachment to the policy is removed. Standard content filters and Prompt Shields (Jailbreak / Indirect Attack / Protected Material) still work via the Responses API path used by all the other agent notebooks in this repo.

### Changed

- Updated the descriptions in `13-00-guardrails.md`, the top markdown of `13-01`, the architecture diagram, the portal-fallback steps, and `13-03-demo-guardrails.ipynb` to reflect the temporary limitation: PII-regex and custom-blocklist scenarios (codenames, competitors) will not block until the Responses API bug is fixed; Prompt Shields and standard filters continue to work.
- Added a detailed comment on the RAI policy cell in `13-01` explaining the bug, the empirical evidence, the workaround, and how to re-enable when Microsoft fixes the service.

## [0.8.7] - 2026-05-27

### Fixed

- `13-guardrails/13-00-guardrails.md` portal-fallback section referenced a hard-coded resource name `aif-core-6fe574`. Users following the doc against their own deployment will have a different suffix. Replaced with `aif-core-{suffix}` to match the placeholder convention used everywhere else in prose.

### Changed

- Normalised a stale older deployment suffix `6fe574` to the current canonical demonstration suffix `c2676f` across cached notebook outputs in `09-content-understanding-integration/09-01-deploy-setup.ipynb` (11 occurrences), `09-content-understanding-integration/09-02-cu-analyze.ipynb` (2), and `10-foundry-iq/10-03-knowledge-base-setup.ipynb` (2). The two suffixes co-existed in different files because the cached outputs were captured from two different deployment generations; readers now see a single consistent suffix.

## [0.8.6] - 2026-05-27

Tenant-identifier scrub of cached notebook outputs across sections 08 and 12, plus refreshed cached outputs for the deep-research notebooks.

### Changed

- Scrubbed nine tenant-specific UUIDs from cached notebook outputs to the conventional `00000000-0000-0000-0000-000000000000` placeholder. Per the notebook-output hygiene policy in `CONTRIBUTING.md`: deterministic resource-name suffixes (`c2676f`, `n5d3ja`) are kept; subscription IDs, Entra principal IDs, project managed-identity principals, eval-run IDs, and ACR build volume IDs are scrubbed.
  - `08-agents/08-03-hosted-agents/08-03-01-deploy-hosted-agent.ipynb` - Entra principal ID + ACR build volume ID
  - `08-agents/08-05-contoso-pmo-mcp/08-05-01-contoso-pmo-agent-setup.ipynb` - project MI principal
  - `08-agents/08-05b-contoso-private-banking-mcp/08-05b-01-private-banking-agent-setup.ipynb` - project MI principal
  - `08-agents/08-06-agent-offline-evaluation/08-06-05-results-and-portal.ipynb` - two eval-run IDs in portal URLs
  - `08-agents/08-07-agent-live-observability/08-07-01-deploy-observability-infra.ipynb` - Entra principal ID
  - `12-foundry-iq-deep-research/12-01-deploy-o3-backend.ipynb` - subscription ID + Entra principal ID
- Refreshed cached outputs in `12-foundry-iq-deep-research/12-01-deploy-o3-backend.ipynb` and `12-foundry-iq-deep-research/12-02-deep-research-loop.ipynb` from a successful end-to-end run after the v0.8.4 / v0.8.5 fixes landed.

### Kept (false positive flagged for completeness)

- `08-agents/08-03-hosted-agents/08-03-01-deploy-hosted-agent.ipynb` references `53ca6127-db72-4b80-b1b0-d745d6d5456d` as `FOUNDRY_USER_ROLE_ID`. This is the public Azure built-in role-definition ID for "Foundry User", identical across all Azure tenants - not personal data.

## [0.8.5] - 2026-05-27

### Fixed

- Raised the `o3-deep-research` model deployment capacity from 10 (10K TPM) to 200 (200K TPM) in both `05-foundry-project-pattern-setup/05-02-deploy-foundry-core-gateway/main.bicep` and `12-foundry-iq-deep-research/main.bicep`. The original 10K cap throttled multi-step deep-research runs with 429 errors before completion. 200K stays well under the Norway East `o3-DeepResearch` subscription quota (3000). Existing live deployments must be updated separately (`az cognitiveservices account deployment update --sku-capacity 200`) or via a fresh Bicep apply.

## [0.8.4] - 2026-05-27

### Fixed

- `12-foundry-iq-deep-research/12-01-deploy-o3-backend.ipynb` failed on Step 5 with `'subscription' is misspelled or not recognized` because it used `az apim subscription list-secrets`, which requires the `apim` Azure CLI extension. Same issue affected Step 3's `az apim backend show`. Both calls rewritten to use `az rest` against the ARM management endpoint, matching the pattern already used by `10-01-deploy-search-and-project.ipynb` and `11-01-deploy-setup.ipynb`. Step 2 now also resolves `SUB_ID` and an `APIM_BASE_URI` helper used by Steps 3 and 5. No new dependencies; works with the base Azure CLI.

## [0.8.3] - 2026-05-27

Two leftovers from prior cleanup passes: residual "Lab N" pointers in repo-root files, and a repo-wide em/en dash sweep that had never been done.

### Changed

- Removed remaining `Lab N` cross-references from `README.md` (line 48 "Lab 05" → "project pattern setup", line 69 "Lab 08 sub-labs" → "Agents sub-labs") and the `.github/ISSUE_TEMPLATE/lab_proposal.md` example. The `Lab` column header in the README labs table is kept since it is a concept noun, not a section pointer.
- Replaced every em dash (`—`) and en dash (`–`) with a single hyphen across 22 prose files: `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, `.github/` templates, `04-01-foundry-enterprise-provisioning.md`, and 17 notebooks (markdown cells + cached cell outputs only - code cell sources left untouched to avoid altering string-literal behaviour). 139 character replacements in total. Per `CLAUDE.md` writing style: single hyphen only.

### Skipped (intentional)

- Simulated dataset JSON under `assets/contoso-*-dataset/` and `08-agents/08-05*/contoso-*-mcp/data/`: dashes there are authentic punctuation in mock meeting notes / research reports and removing them changes the dataset's character.
- `CHANGELOG.md`: historical release notes preserved as published.

## [0.8.2] - 2026-05-27

Repo-wide file-naming sweep: brought six off-convention files into the `NN-MM-NN-slug` pattern used by sibling sub-folders and updated all inbound cross-references.

### Changed

- Renamed five notebooks and one markdown stub:
  - `05-foundry-project-pattern-setup/05-02-deploy-foundry-core-gateway/deploy-foundry-core-gateway.ipynb` → `05-02-01-deploy-foundry-core-gateway.ipynb`
  - `05-foundry-project-pattern-setup/05-03-deploy-foundry-project-spoke/deploy-foundry-project-spoke.ipynb` → `05-03-01-deploy-foundry-project-spoke.ipynb`
  - `05-foundry-project-pattern-setup/05-04-deploy-foundry-multi-project/deploy-foundry-multi-project.ipynb` → `05-04-01-deploy-foundry-multi-project.ipynb`
  - `08-agents/08-03-hosted-agents/deploy-hosted-agent.ipynb` → `08-03-01-deploy-hosted-agent.ipynb`
  - `08-agents/08-04-agent-memory/deploy.ipynb` → `08-04-01-deploy-agent-memory.ipynb`
  - `08-agents/08-05-contoso-pmo-mcp/mcp-authentication-methods.md` → `08-05-04-mcp-authentication-methods.md`
- Updated all inbound cross-references: `04-00-control-plane.md` (2 links), `05-00-project-setup.md` (3 links), `05-01-architecture.md` (1 link), `08-03-00-hosted-agents.md` (2 links), `13-01-configure-bank-guardrails.ipynb` (2 links), `11-01-deploy-setup.ipynb` (1 prose mention), and `10-01-deploy-search-and-project.ipynb` (1 prose mention).

## [0.8.1] - 2026-05-27

Section 08 HITL lab cleanup: notebook rename, agent rename, and corrected guidance on MAF / Foundry approval mechanisms.

### Changed

- Renamed `08-agents/08-08-human-in-the-loop/hitl.ipynb` to `08-08-01-human-in-the-loop.ipynb` to match the `NN-MM-NN-slug` convention used by sibling sub-folders. Updated inbound references in `08-agents/08-00-what-is-an-agent.md` and the cross-reference in `08-agents/08-05b-contoso-private-banking-mcp/08-05b-02-private-banking-agent-queries.ipynb`.
- Renamed the demo agent from `08-06-hitl-agent` (wrong chapter prefix) to `payments-approval-agent`, matching the descriptive `{domain}-{role}-agent` naming used elsewhere in section 08.
- Replaced the "Future: MAF `approval_mode`" section in both the notebook and the overview with a "Related patterns" section that explains the three approval layers (MAF `@tool(approval_mode=...)`, Foundry `MCPTool(require_approval=...)`, manual interception) and when each applies.

### Fixed

- The MAF `approval_mode` guidance said "is developing" / "not yet available in published pip package". The feature has shipped in `agent-framework-core==1.0.0rc6` (the version this repo pins) and the decorator name in that release is `@tool`, not `@ai_function`. Text updated to reflect released status and corrected decorator name.
- The `extra_body` code sample in section 4 of the overview used the wrong key (`agent` instead of `agent_reference`), which would have failed if copy-pasted. Fixed both occurrences to match the working pattern in the notebook.

## [0.8.0] - 2026-05-22

Sections 13 (guardrails), 14 (red teaming), and 15 (fine-tuning) cleanup. This completes the systematic documentation pass over every section (00-15).

### Changed

- Cleaned up section 13 (guardrails), section 14 (red teaming), and section 15 (fine-tuning): sentence-case headings aligned with filenames and dropped `Lab NN` title prefixes.
- Replaced brittle `Lab N` cross-references with stable capability names (core gateway / project spoke deployments, the basic scan), keeping the correct link targets.
- RBAC role rename `Azure AI User` to `Foundry User` in notebook prose and Bicep comments.
- Scrubbed the real subscription ID from a guardrails notebook output to a placeholder.
- Added Next-page navigation links to the section overviews. The generated ARM template (`14-red-teaming/main.json`) was left untouched.

## [0.7.0] - 2026-05-22

The Foundry IQ family (sections 10-12) cleanup: single-agent IQ, multi-agent IQ, and deep research.

### Changed

- Cleaned up section 10 (Foundry IQ), section 11 (Foundry IQ multi-agent), and section 12 (Foundry IQ deep research) across overviews, notebooks, helper modules, Bicep, sample data, and tests: sentence-case headings aligned with filenames, dropped `Lab NN` title prefixes, and removed bare notebook section numbering.
- Replaced brittle `Lab N` cross-references with stable capability names throughout (core gateway / multi-project deployments, Foundry IQ, deploy steps), including the inconsistent `Lab 5C` / `Lab 1C` naming for the multi-project deployment and a wrong `Lab 04-05` label in Bicep.
- RBAC role rename `Azure AI User` to `Foundry User` in Bicep comments (role assignments already use role-definition IDs).
- Scrubbed environment identifiers from notebook outputs (subscription IDs, Entra principal/object IDs, local home paths) to placeholders, while keeping demonstration outputs and model-generated answers verbatim.
- Added Next-page navigation links to the three overviews.

## [0.6.0] - 2026-05-22

Section 09 (content understanding integration) cleanup.

### Changed

- Cleaned up section 09 across the overview, both notebooks, and the three Bicep files: sentence-case headings aligned with filenames, `Lab N` cross-references replaced with stable capability names, and a Next-page navigation link added.
- Scrubbed environment identifiers from the deploy-setup notebook outputs (subscription ID, Entra principal/object ID, APIM managed-identity object ID, and a local home path) to placeholders.

### Fixed

- Corrected the overview H1, which was mislabelled "08" (this is section 09), and dropped a wrong "Lab 10" label in the Bicep comments.
- Renamed `09-00-content-understanding-integation.md` to `09-00-content-understanding-integration.md` (filename typo; no inbound references).

## [0.5.1] - 2026-05-22

### Fixed

- Corrected a wrong-number cross-section reference in 07-01: the `.env` prerequisite pointed at `04-foundry-project-pattern-setup`, but the project pattern setup is section 05 (section 04 is the control plane). A word-boundary-guarded repo-wide audit confirmed this was the only genuine instance; other apparent matches were substrings of valid `NN-MM-slug` filenames.

## [0.5.0] - 2026-05-22

Section 08 (agents) cleanup - the largest section: versioned agents, code interpreter, hosted agents, agent memory, two MCP servers, offline evaluation, live observability, and human-in-the-loop.

### Changed

- Cleaned up all of section 08 across markdown, notebooks, Bicep, function apps, and helper modules: sentence-case headings aligned with filenames, demoted stray section-divider H1s to H2, and dropped broken/inconsistent section numbering from notebook headings. Numbered reference docs whose in-page tables of contents depend on the anchors kept their structure.
- Replaced brittle `Lab N` cross-references with stable capability names throughout.
- RBAC role rename `Azure AI User` to `Foundry User` in prose and Bicep comments. The one executable role assignment now uses the stable role-definition ID; the memory and observability Bicep already assigned by ID.
- Added the missing 08-05 and 08-05b rows to the section index.
- Scrubbed environment identifiers from committed notebook outputs and one generated data file (subscription IDs, Entra principal/object IDs, local home paths) to placeholders, while keeping demonstration outputs, synthetic example IDs, and model-generated agent answers verbatim.

### Fixed

- Corrected wrong-number titles and references: the tool-catalog notebook titled "Lab 09", the human-in-the-loop notebook titled "08-06" and its overview "08-07", and six notebooks that pointed at `04-foundry-project-pattern-setup` (the project pattern setup is section 05).
- Removed two links to a workshop-agenda document that is not present in the repository.

## [0.4.0] - 2026-05-22

Sections 06 (governance policy) and 07 (model inference) cleanup.

### Changed

- Cleaned up section 06 (governance policy) and section 07 (model inference) across both the markdown index pages and the notebooks: sentence-case headings aligned with filenames, "Directory Contents" renamed to "In this chapter", and Next-page navigation links added.
- Replaced brittle `Lab N` cross-references with stable capability names (core gateway / project spoke / multi-project deployments).
- Dropped an inconsistent numbered-section run in the model-inference notebook (un-numbered sections had broken the sequence).
- Scrubbed the real subscription ID from the governance-policy notebook outputs to a placeholder, while keeping the demonstration outputs and synthetic example IDs.

## [0.3.0] - 2026-05-22

Section 05 (project pattern setup) cleanup, plus repo-wide secret-scanning tooling.

### Added

- gitleaks pre-commit hook (`.pre-commit-config.yaml` + `.gitleaks.toml`) with a custom, context-scoped Azure subscription-ID rule on top of the default secret rules. Runs via Docker on staged changes only.
- Notebook output hygiene policy in `CONTRIBUTING.md`: keep outputs but scrub environment identifiers, plus local-setup steps and PR-checklist items.
- Next-page navigation links through section 05 (05-00 to 05-01 to 05-02).

### Changed

- Cleaned up section 05 across all files (05-00 through 05-04, both notebooks and Bicep): sentence-case headings aligned with filenames, with vestigial section numbering removed.
- Updated Foundry RBAC role names to the current naming (Foundry User / Project Manager / Account Owner / Owner) with a rename note and cross-reference to 04-01.
- Replaced brittle `Lab N` cross-references with stable capability names (Foundry IQ, Foundry IQ Multi-Agent, Contoso PMO KB, Agent Observability, Content Understanding, Memory API). This also corrected several that pointed at the wrong section (for example "Lab 09 Foundry IQ Multi-Agent" is actually section 11; "Lab 07-05 Agent Observability" is 08-07).
- Scrubbed environment identifiers from committed notebook outputs (subscription IDs, Entra principal/object IDs, local home paths) to placeholders, while keeping the demonstration outputs and the deterministic resource-name suffix.

### Fixed

- Architecture diagram (05-01): removed dead `H2`/`H4` node references from the mermaid `class` statement that broke stricter renderers.
- Corrected a wrong governance-policy notebook path in 05-01 (`06-01-deploy-governance-policy.ipynb`).

## [0.2.0] - 2026-05-20

Documentation pass over chapters 00-04 to improve consistency, navigability, and accuracy.

### Added

- Next-page navigation links across the entire reading flow (00 → 01 → 02 → 03 → 04), and through every chapter 04 subpage.
- "What is a control plane?" intro section in 04-00 for readers unfamiliar with the term.
- Side-by-side comparison table for the four built-in Foundry RBAC roles in 04-01, with a separate role-definition-ID lookup table.
- Cross-references from every page that mentions RBAC roles back to the canonical definitions in 04-01.
- Disclaimer and placeholder reference table in 04-09 so deep-link templates are usable from any reader's deployment.

### Changed

- Aligned H1/H2 sentence-case headings with filename slugs across all chapter index pages and chapter 04 subpages. Proper nouns and acronyms preserved.
- Updated Foundry RBAC role names from the legacy `Azure AI X` form to the current `Foundry X` form (User, Owner, Account Owner, Project Manager) to match Microsoft's recent platform-wide rename.
- Restructured 04-00 control-plane page: dropped opaque "Section 5X" numbering and reordered reference sections to match the four-pillar narrative.
- Restructured 04-04 cost page: introduced a proper H1, demoted stale `#` section dividers to `##`, folded orphan intro prose into a coherent intro paragraph.
- Consolidated "Related Resources" sections across chapter 04 into "Resources" with a uniform shape (primary-source link folded in as the first bullet).
- Bumped SDK package versions in 04-03 to current registry releases: Python `azure-ai-projects` 2.1.0 stable, JS `@azure/ai-projects` 2.1.1 stable, .NET `Azure.AI.Projects` 2.0.1 stable (`Azure.AI.Projects.OpenAI` 2.0.0-beta.1 preview), Java `azure-ai-projects` 2.1.0-beta.1.
- Templated 04-09 cheat sheet URLs: replaced personal deployment IDs with placeholder markers (`{tenant}`, `{rg}`, `{resource}`, `{project}`, etc.).
- Updated 04-02 to link to canonical sources: Azure OpenAI model availability list and Azure OpenAI quota increase request form.

### Renamed

- `04-foundry-control-plane/04-06-publish-agents.md` → `04-06-publish-agents-teams-m365-copilot.md` to reflect the file's scope. Cross-references in 04-00 and 04-05 updated.

### Fixed

- Multiple broken or stale Microsoft Learn URLs across chapter 04 Resources sections (`?view=foundry-classic` URLs that resolve to classic-only content; 404s removed).
- Locale-missing Pricing reference URLs in 04-04 (`/pricing/details/search/` and `/pricing/calculator/`) - added the `/en-us/` segment so they resolve directly.
- Broken `main.ipynb` link in 04-00 Related examples (replaced with the existing `14-01-red-team-basics.ipynb`).
- Typo `tooll` → `tool` in 04-09 cheat sheet.

### Removed

- Deprecated Prompt Flow / Azure ML compute row from the 04-04 Storage and compute table.
- Classic-only Microsoft Learn articles from 04-01 Resources (the three articles that explicitly state "applies only to Foundry classic portal").

## [0.1.0] — 2026-05-15

Initial public release of the **Awesome Foundry Nextgen** lab series.

### Added

- 16 hands-on labs covering Microsoft Foundry end-to-end:
  - **00–04** — Foundry concepts, portal tour (Home, Discover, Build), and the
    control plane.
  - **05** — Hub/spoke project pattern setup with Bicep (core gateway, single-
    project spoke, multi-project spoke).
  - **06** — Azure Policy that denies model deployments in spokes.
  - **07** — Model inference paths behind the APIM gateway.
  - **08** — Nine agent sub-labs: versioned agents, code interpreter, hosted
    agents, agent memory, MCP servers (Contoso PMO + private banking), offline
    evaluation, live observability, and human-in-the-loop.
  - **09** — Azure AI Content Understanding behind the APIM gateway.
  - **10–12** — Foundry IQ knowledge bases (single agent, multi-agent
    router-and-specialists, and deep research with `o3-deep-research`).
  - **13** — Three-layer guardrails (Prompt Shields, PII detection, custom
    blocklist) on a bank customer-service agent.
  - **14** — AI Red Teaming (PyRIT) basic and advanced scans.
  - **15** — Fine-tuning via knowledge distillation (`gpt-4.1-mini` teacher →
    `Phi-4-mini` student) with Olive + PEFT (LoRA).
- Shared `.env.example` and `pyproject.toml` driven by `uv`.
- `DefaultAzureCredential`-based auth throughout — no admin keys in notebooks.
- Contributor docs: [README.md](README.md), [CONTRIBUTING.md](CONTRIBUTING.md),
  [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [SECURITY.md](SECURITY.md).

[0.8.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.8.0
[0.7.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.7.0
[0.6.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.6.0
[0.5.1]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.5.1
[0.5.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.5.0
[0.4.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.4.0
[0.3.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.3.0
[0.2.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.2.0
[0.1.0]: https://github.com/corticalstack/awesome-foundry-nextgen/releases/tag/v0.1.0
