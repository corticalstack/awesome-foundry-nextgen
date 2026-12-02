# Microsoft Foundry: What's New at Ignite 2026

*Microsoft Ignite 2026, 17–20 November 2026. Compiled 1 December 2026.*

This document lists the Microsoft Foundry features announced at Ignite 2026, grouped by area. Each entry gives:

- the release status at announcement
- a short description of what the feature offers
- links to the relevant Microsoft Learn documentation
- the announcement it comes from

**Status key**

| Status | Meaning |
|---|---|
| **GA** | Generally available and supported for production use |
| **Public preview** / **Preview** | Open to all customers, no SLA, may change before GA |
| **Private preview** / **Limited preview** / **Limited-access preview** | Access by request or sign-up only |

**Announcement sources**

- **[Foundry round-up]** – [What's new in Microsoft Foundry | Ignite 2026](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/) (Microsoft Foundry Blog, 24 Nov 2026)
- **[Agent Service round-up]** – [What's new in Foundry Agent Service at Ignite 2026](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/) (Microsoft Foundry Blog, 18 Nov 2026)
- **[VS Magazine]** – [Microsoft Foundry Ships Dev Pack, Adds Agent Network Controls at Ignite](https://visualstudiomagazine.com/articles/2026/11/19/whats-new-in-microsoft-foundry-at-ignite-2026.aspx?p=1) (Visual Studio Magazine, 19 Nov 2026)
- **[Book of News]** – [Microsoft Ignite 2026 Book of News](https://news.microsoft.com/events/ignite/2026/book-of-news/)

> **Note:** Statuses are taken from the announcements as at the dates above. Preview features change quickly, so check the linked documentation for current availability, regions and limits. Prices and quotas are the list figures Microsoft published at announcement, and some are promotional. They are not a quote, so confirm current pricing before budgeting. Where no dedicated Microsoft Learn page was found for a feature, the closest related page is linked and this is stated.

> **How this was compiled:** this list was compiled with AI assistance from the public announcements and Microsoft Learn pages linked in each entry, then spot-checked against those sources. It can still contain errors or omissions, and it is not an official Microsoft document. The linked sources are authoritative, so confirm anything you rely on there.

---

## Contents

1. [Continuous improvement (observe, evaluate, optimise, train)](#1-continuous-improvement-observe-evaluate-optimise-train)
2. [Agents and Foundry Agent Service](#2-agents-and-foundry-agent-service)
3. [Developer tools](#3-developer-tools)
4. [Models](#4-models)
5. [Enterprise context (Microsoft IQ and Foundry IQ)](#5-enterprise-context-microsoft-iq-and-foundry-iq)
6. [Governance, safety and cost](#6-governance-safety-and-cost)
7. [Foundry on AKS](#7-foundry-on-aks)
8. [Mentioned at Ignite but not new](#8-mentioned-at-ignite-but-not-new)

---

## 1. Continuous improvement (observe, evaluate, optimise, train)

The theme for this area is a closed improvement loop:

1. Define what a good answer looks like.
2. Find recurring failures in production traces.
3. Generate and test candidate fixes.
4. Decide what to ship.

Microsoft stresses that nothing changes a production agent automatically. A person always approves the next version.

### Insights (production signals)
**Status:** GA

Insights groups production traces into actionable findings: where an agent is failing, which tools it misuses, and where cost is concentrated. Each finding comes with supporting evidence and likely causes. You can run scans in the portal, review and validate findings, and pull insights into a local coding agent to work on a fix. Coverage also extends to agents built with LangGraph, LangChain and CrewAI, provided they send OpenTelemetry traces to the project's Application Insights resource.

- Docs: [Find recurring issues with insights](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/agent-insights)
- Docs: [Set up tracing in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/trace-agent-setup)
- Docs: [Configure tracing for AI agent frameworks](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/trace-agent-framework)
- Docs: [Trace LangChain and LangGraph apps with Foundry and Azure Monitor](https://learn.microsoft.com/en-us/azure/foundry/how-to/develop/langchain-traces)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

### Multi-turn evaluation
**Status:** GA

Multi-turn evaluation scores a whole conversation rather than individual responses. That matters because most real agent failures only show up across several turns, such as losing context or failing to complete a task. It works alongside the existing continuous evaluation features:

- sampling of live traffic
- scheduled re-runs of golden datasets
- scheduled red-team scans

- Docs: [Evaluate conversation datasets with the Microsoft Foundry SDK](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-conversations)
- Docs: [Evaluation in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-overview)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Human annotation on traces and evaluation datasets
**Status:** Public preview

Domain experts and reviewers can attach ratings, tags, comments and expected outputs directly to traces. Foundry then turns those annotations into evaluation datasets, generating a rubric for each test case. Expert judgement becomes a reusable regression test for future agent versions. End-user feedback can also be logged as trace annotations and queried in Application Insights.

In Microsoft's testing, alignment with human judgement rose from 65% to 81%.

Annotated traces can contain sensitive production content, so plan access and retention before you start.

- Docs: [Annotate traces for evaluation (preview)](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/human-in-the-loop-annotate)
- Docs: [Create evaluation datasets from annotations (preview)](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/human-in-the-loop-create-datasets)
- Docs: [Annotate traces with human feedback](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/trace-annotations)
- Docs: [Convert agent traces into evaluation datasets](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/traces-to-dataset)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Rubric evaluators (quality, safety and task-level)
**Status:** Preview

Rubric evaluators make your quality bar explicit and inspectable, instead of burying it in a judge prompt.

- **Quality rubrics:** support Likert or pass/fail scoring with weights from 1 to 10. You can review, edit, regenerate and version rubrics, and use them in continuous evaluation.
- **Safety rubric evaluators:** report two independent metrics, one for disallowed behaviour and one for allowed behaviour that was wrongly refused. Over-refusal therefore shows up as a failure rather than hiding behind a "safe" score. They run on Microsoft-hosted models, so you don't need your own judge deployment.
- **Task-level rubric evaluator** (`builtin.task_level_rubric`): generates criteria tailored to each test case.

- Docs: [Rubric evaluators](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/rubric-evaluators)
- Docs: [Safety rubric evaluators (preview)](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/safety-rubric-evaluators)
- Docs: [Task-level rubric evaluator (preview)](https://learn.microsoft.com/en-us/azure/foundry/concepts/evaluation-evaluators/task-level-rubric-evaluator)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Microsoft-Decision-1 as an evaluation judge
**Status:** Public preview

This is a low-cost alternative to general LLM-as-judge evaluation at production volume. Instead of generating written explanations, the decision model returns probabilities over fixed answers. Microsoft reports a median latency of about 0.6 seconds and a cost of roughly $0.12 per 1,000 evaluator calls. You point supported built-in evaluators at a Decision deployment.

Trade-offs to be aware of:

- There is no written rationale, so Agent Optimizer receives scores without explanations.
- A small share of verdicts change on re-runs.
- It does not support safety, audio, image or task-level rubric evaluators, or network-isolated projects.

Calibrate it against your current judge before switching. This preview uses Decision-1, not the GA Decision-1.1 model.

- Docs: [Use a decision model as an evaluation judge (preview)](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/decision-model-judge)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Audio evaluation for voice agents
**Status:** Not stated in the announcement

Four conversation-level evaluators grade the audio recording of a voice interaction directly, so no transcript is required:

- Task Completion Audio
- Groundedness Audio
- Customer Satisfaction Audio
- Coherence Audio

Tool calls and results can be included. You set the evaluation scope to full conversations and use a supported `gpt-realtime` judge deployment. This catches problems that a clean-looking transcript can hide, such as tone or interruptions.

- Docs: [Evaluate recorded voice conversations with the Microsoft Foundry SDK](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-audio-conversations)
- Docs: [Voice agent tracing, monitoring, and evaluation](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/voice-agent-observability)
- Docs: [How to evaluate Voice Live agents](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/how-to-voice-live-evaluate)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Insights to Agent Optimizer
**Status:** Preview

This connects the observe and optimise steps. You send a recurring production finding from Insights straight into an Agent Optimizer run. The optimizer then generates candidate fixes and tests them against your evaluation dataset. Depending on agent type, candidates can change instructions, tool descriptions or model selection. You compare each candidate with the current baseline and choose whether to promote it.

Prompt agents without the Copilot harness use the portal workflow; hosted agents need optimizer-ready integration. Optimization runs can execute your agent's tools, so use read-only permissions or isolated test resources.

- Docs: [Fix insights with agent optimizer (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/optimize-agents-from-insights)
- Docs: [What is the agent optimizer?](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/agent-optimizer-overview)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

### Skill optimization
**Status:** Public preview

Skill optimization reads recent Application Insights traces and the agent's existing skills. From mistakes, borderline passes and reviewer feedback, it proposes new or improved plain-text Agent Skills. It does not modify model weights, tools or the system prompt.

Before a skill is accepted:

- Candidates pass quality checks and a static security scan.
- Accepted skills are immutable and versioned, so you can reuse them or roll back.

In Microsoft's internal benchmarks, skills improved scores by an average of 9.2 points. Microsoft says results will vary, and a skill cannot fix a broken tool, missing data access or an under-powered model.

- Docs: [Optimize skills in Microsoft Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/optimize-skills-from-traces)
- Docs: [Use skills in Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/skills)
- Docs: [Optimize agent instructions, skills, tools, and models](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/optimize-agent-targets)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Cost optimization
**Status:** Public preview

Cost optimization looks for cheaper agent configurations that still meet your quality bar, for example a smaller model. Candidates are evaluated against the same dataset before anything ships. This is a design-time decision about the configuration you deploy. Model router, by contrast, decides at run time which model answers each request.

- Docs: [Optimize agent instructions, skills, tools, and models](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/optimize-agent-targets)
- Docs: [Cost optimization overview for Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/optimize-costs)
- Docs: [Agent optimizer cost and token usage overview](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/agent-optimizer-costs) (the cost of running the optimizer itself)
- Announcement: [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/); [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Programmed Training
**Status:** Public preview (request access)

Use Programmed Training when an improvement belongs in the model weights rather than in instructions or skills, and a managed recipe doesn't give enough control. Typical cases are custom reinforcement learning or multi-turn tool use. You write a Python training driver that decides which responses to generate, how to score them and when to update the model. Foundry runs the GPUs.

- **SDK:** the Fine-Tuning Sessions SDK exposes a small set of operations: sample, forward/backward, optimiser step, and save weights.
- **Billing:** training runs on serverless GPUs billed by tokens processed.
- **Launch models:** Qwen3.8-27B, Qwen3.6-35B-A3B, gpt-oss-120b and Muse-Glimmer-30B, all with LoRA training.
- **Naming:** managed fine-tuning has been renamed Managed Training.

- Docs: [What is Programmed Training (preview)?](https://learn.microsoft.com/en-us/azure/foundry/fine-tuning/programmed-training/overview)
- Docs: [Key concepts for Programmed Training](https://learn.microsoft.com/en-us/azure/foundry/fine-tuning/programmed-training/concepts)
- Docs: [Get started with Programmed Training](https://learn.microsoft.com/en-us/azure/foundry/fine-tuning/programmed-training/quickstart)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### RL Environments
**Status:** Private preview (separate sign-up)

RL Environments adds managed sandboxes and graders for training agents on tool-using tasks. Each attempt returns an execution trace and a reward, so your training loop can learn from whether the agent actually completed the task, not just from its final answer. Programmed Training can also use your own environments instead.

- Docs: no dedicated Microsoft Learn page found. The closest is [What is Programmed Training? – How an RL loop works](https://learn.microsoft.com/en-us/azure/foundry/fine-tuning/programmed-training/overview).
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

---

## 2. Agents and Foundry Agent Service

### Voice agents
**Status:** GA

Real-time voice is now a full Foundry Agent Service workload. You can add voice to existing agents without rewriting them. Conversations feel natural: users can interrupt, pause and change direction.

- **Platform features:** voice agents share the platform features of text agents, including Foundry IQ grounding, server-side MCP, client-side function calling, guardrails, private networking, tracing and evaluation.
- **Channels:** web, Teams Phone, Twilio, Genesys or native SIP.
- **Templates:** more than 40 industry templates are available.
- **Scope of GA:** GA covers the voice agent platform, not every model or avatar it can use.

- Docs: [How to build a voice agent](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/how-to-voice-agent-integration)
- Docs: [Quickstart: Voice Live with Foundry Agent Service](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/voice-live-agents-quickstart)
- Docs: [Voice Live API for real-time voice agents](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/voice-live)
- Docs: [Pricing for voice-based agents](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/voice-agent-pricing)
- Announcement: [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/); [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Speech-to-text updates
**Status:** GA

The speech stack behind voice agents was updated. It includes real-time transcription in 50+ languages, with latency of roughly 100 ms in selected regions.

- Docs: [What is speech to text?](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/speech-to-text)
- Docs: [What's new in Azure Speech in Foundry Tools](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/releasenotes)
- Docs: [Transcribe audio with Voice Live](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/how-to-voice-live-realtime-transcription)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Microsoft Realtime Flash 1, Partner Voices and VASA-2 Photo Avatar
**Status:** Public preview

These are new models and voice options for voice agents:

- **Microsoft Realtime Flash 1:** a speech model priced at Voice Live Lite rates.
- **Partner Voices:** voices from third-party providers, usable through Azure Speech.
- **VASA-2 Photo Avatar:** generates a talking avatar from a photo.

- Docs: [How to use the Voice Live API – supported models](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/voice-live-how-to)
- Docs: [Partner Voices in Azure Speech (preview)](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/partner-voices)
- Docs: [How to create a custom photo avatar](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/text-to-speech-avatar/custom-photo-avatar-create)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### External-agent registration
**Status:** GA

You can register agents built and run outside Foundry, whether on another cloud, on-premises or on your own infrastructure. Once their OpenTelemetry traces go to the project's connected Application Insights resource, they get Foundry's trace view, Agent Insights and continuous evaluation. Foundry only stores registration metadata; it doesn't host, proxy or invoke the agent. Because Foundry can't change an external agent's code, Insights gives guidance rather than applying fixes.

Requirements:

- The top-level `invoke_agent` span must carry a `gen_ai.agent.id` attribute.
- You need the Foundry User role, plus Monitoring Reader on the Application Insights resource.

- Docs: [Register external agents for observability and evaluation](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/register-external-agent)
- Docs: [Migrate custom agents to external agents](https://learn.microsoft.com/en-us/azure/foundry/control-plane/migrate-custom-to-external-agent)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Computer use
**Status:** GA

The computer use tool lets agents operate application user interfaces when no API is available.

- Docs: [Use the computer use tool in Microsoft Foundry Agent Service](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/computer-use)
- Announcement: [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

### Browser Automation – new GA capabilities
**Status:** GA

These additions build on the core Browser Automation tool, which went GA on 19 October:

- **Action batching:** fewer repeated tool calls.
- **Live View and Take control:** a person can watch the agent's browser session and step in.
- **Session recording:** opt-in recording to storage you own, for debugging and audit.

Live viewing, human takeover and session recording run through the tool backed by Azure Playwright Workspaces.

- Docs: [What is the Browser Automation tool?](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/browser-automation)
- Docs: [Quickstart: Use Browser Automation with the Copilot harness](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/browser-automation-copilot-harness-quickstart)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [VS Magazine](https://visualstudiomagazine.com/articles/2026/11/19/whats-new-in-microsoft-foundry-at-ignite-2026.aspx?p=1)

### Browser Automation – enterprise previews
**Status:** Public preview

These previews extend browser agents to enterprise apps:

- **Private apps:** VNet injection and your own proxy let agents reach applications on private networks.
- **Azure Key Vault secrets:** agents can use credentials without exposing them to the model, and secrets can be limited to approved domains.
- **Web Bot Auth:** participating websites can verify that requests come from your agent. It does not bypass CAPTCHA protections.

Reusing browser profiles between sessions is listed as coming soon.

- Docs: [What is the Browser Automation tool? – Supported scenarios and security](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/browser-automation)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [VS Magazine](https://visualstudiomagazine.com/articles/2026/11/19/whats-new-in-microsoft-foundry-at-ignite-2026.aspx?p=1)

### Hosted agents – shared subnet IPs, configurable idle timeouts and network egress controls
**Status:** GA

Hosted agents let you bring your own code and orchestration to a managed runtime. Three capabilities went GA:

- **Shared subnet IPs:** sessions share subnet IP addresses while each keeps its own VM-isolated sandbox. This reduces pressure on private IP space. Default quotas are 1,000–2,000 concurrent sessions per subscription and region, with increases on request.
- **Configurable idle timeout:** set per agent version, from 2 minutes to 4 hours (default 15 minutes). When a session goes idle its compute is released and its state saved, so the next request picks up where it left off.
- **Network egress controls:** define which destinations an agent may reach, enforced outside the agent's sandbox. Start in Audit mode to see what would be blocked and build an allowlist, then switch to Enforce.

- Docs: [What are hosted agents?](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/hosted-agents)
- Docs: [Deep dive into Foundry Agent Service networking](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/agents-networking-deep-dive) (subnet sizing and IP allocation)
- Docs: [Manage hosted agent sessions](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/manage-hosted-sessions) (session idleness)
- Announcement: [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/); [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Hosted agents – transform rules, private CA trust, Azure Policy egress governance and memory snapshots
**Status:** Public preview

- **Transform rules:** add or replace headers on outbound requests from the agent.
- **Private CA trust:** call internal APIs, MCP servers and model gateways that use your organisation's own certificates, without turning off certificate or hostname validation. You register the CA at the Foundry resource level.
- **Azure Policy egress governance:** administrators can require compliant egress settings across subscriptions or resource groups, either auditing non-compliant settings or blocking them. Available in supported preview regions.
- **Memory snapshots:** reduce cold starts by restoring an already-initialised agent state instead of reloading libraries and data. Enabled per agent version. Session memory and local files don't survive idle periods, so keep any needed state externally.

- Docs: [Connect agents to services that use a private certificate authority](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/private-certificate-authority)
- Docs: [Govern hosted agent egress with Azure Policy (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/govern-hosted-agent-egress-azure-policy)
- Docs: [Enable memory snapshots for hosted agents](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/use-hosted-agent-memory-snapshots)
- Docs (related to outbound headers): [Inject secret-backed headers for hosted agents (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/configure-hosted-agent-secret-references)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

### Agent2Agent (A2A) tool and endpoints
**Status:** GA (tool, and endpoints on prompt agents). Hosted-agent endpoints are coming soon in public preview.

- **A2A tool:** a Foundry agent can delegate work to other Foundry agents or to any external A2A-compatible agent.
- **Incoming A2A endpoints:** prompt agents can expose an endpoint so other agents can call them.

- Docs: [Connect to an A2A agent endpoint from Foundry Agent Service](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/agent-to-agent)
- Docs: [Enable incoming A2A on a Foundry agent](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/enable-agent-to-agent-endpoint)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

### Web Search powered by Web IQ
**Status:** GA for prompt agents (Toolbox support coming soon)

Prompt agents can ground their answers in current public web information, with citations, through Web IQ. Web IQ is now open to every Azure customer with no waitlist. Pricing starts at $1 per 1,000 calls.

- Docs: [Web search tool in Foundry Agent Service](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/web-search)
- Docs: [Web search with the Responses API](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/web-search)
- Docs: [Microsoft Web IQ documentation](https://learn.microsoft.com/en-us/web-iq/)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Skills through Shell
**Status:** Public preview (GA for the Skills CRUD API is coming soon)

Prompt agents can reuse packaged instructions ("skills") and run code through the managed Shell tool, for example to analyse a spreadsheet. Skills are attached through a Toolbox and can include uploaded files or inline skill definitions.

- Docs: [Use skills with the shell tool in prompt agents (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/skills-shell-tool)
- Docs: [Use skills with the Responses API](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/skills)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Work IQ and Fabric IQ integrations
**Status:** Preview

- **Work IQ:** brings Microsoft 365 work context into agent workflows through an MCP endpoint.
- **Fabric IQ:** connects agents to Fabric semantic models and data agents.

- Docs: [Connect agents to Microsoft 365 with Work IQ (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/work-iq)
- Docs: [Connect agents to Microsoft Fabric with Fabric IQ (preview)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/fabric-iq)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

### Tool policy
**Status:** Public preview

Administrators can centrally set which tool types, MCP endpoints and connectors are approved for agent and Toolbox configurations. Enforcement combines Azure Policy with project-level tool controls.

- Docs: [Govern tools in Microsoft Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/control-plane/govern-tools)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Toolbox monitoring dashboard and new catalog tools
**Status:** Not stated in the announcement

A Toolbox groups tools into a versioned collection behind a single MCP endpoint, so many agents can reuse the same integrations. The Ignite additions are:

- **Monitoring dashboard:** shows which tools agents use and where calls fail.
- **New catalog tools:** Snowflake, MongoDB and Databricks.

- Docs: [Create and manage a toolbox in Foundry](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/toolbox)
- Docs: [Monitor toolbox usage in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/monitor-toolbox)
- Docs: [Connect agents to Model Context Protocol servers](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/model-context-protocol)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Autonomous agents and Microsoft 365 accounts for agents
**Status:** Preview

Autonomous agents can take on ongoing team work, such as tracking release commitments and chasing open items. Each agent gets a Microsoft Entra agent user account, so it can act as itself in Microsoft 365 even with no one signed in. It has its own:

- mailbox
- calendar
- OneDrive
- Teams presence and place in the org chart

How it works:

1. You build the behaviour and tools once as a hosted-agent blueprint.
2. After admin approval, teams create instances, each with its own identity and permissions.

A named manager is accountable for each instance, and actions are attributed to the agent. Tenant-admin approval is required, and Frontier enrolment and licensing requirements apply.

- Docs: [Quickstart: Build your first autopilot](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/agent-365)
- Docs: [Set up agent blueprint (Microsoft Agent 365)](https://learn.microsoft.com/en-us/microsoft-agent-365/developer/registration)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

---

## 3. Developer tools

### Foundry Dev Pack
**Status:** GA

A single installer for Foundry agent development. It includes:

- the Foundry CLI (`azd ai`)
- the Microsoft Foundry Skill (works in GitHub Copilot and other compatible coding-agent hosts)
- the Foundry Toolkit for VS Code, including Agent Inspector for viewing requests, responses and tool activity
- the Foundry plugin for the GitHub Copilot app

All the tools work from the same project files, so you can move between terminal, editor, coding agent and CI without rebuilding your setup. Install with winget on Windows, Homebrew on macOS, or a script on Linux.

- Docs: [Prepare your development environment – Install Foundry DevPack](https://learn.microsoft.com/en-us/azure/foundry/how-to/develop/install-cli-sdk)
- Docs: [Debug agents with Agent Inspector in Microsoft Foundry Toolkit](https://learn.microsoft.com/en-us/azure/foundry/how-to/develop/vs-code-agent-inspector)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [VS Magazine](https://visualstudiomagazine.com/articles/2026/11/19/whats-new-in-microsoft-foundry-at-ignite-2026.aspx?p=1)

### Foundry CLI (`azd ai`)
**Status:** GA (reached GA earlier in November)

The CLI covers the agent lifecycle from source-controlled configuration:

1. Scaffold a project from a template.
2. Provision Azure resources.
3. Run and invoke the agent locally.
4. Deploy it as a hosted agent.
5. Stream logs and diagnose setup problems.
6. Configure CI/CD.

Infrastructure can be customised with Bicep or Terraform. The CLI also supports non-interactive, JSON-output use by coding agents and scripts.

- Docs: [Agent development with the Azure Developer CLI](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/cli-agent-development)
- Docs: [Microsoft Foundry agent extension overview (azd)](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/extensions/azure-ai-foundry-extension)
- Docs: [Use azd ai with coding agents and scripts](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/use-cli-with-coding-agents)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [VS Magazine](https://visualstudiomagazine.com/articles/2026/11/19/whats-new-in-microsoft-foundry-at-ignite-2026.aspx?p=1)

---

## 4. Models

The Foundry model catalog now holds more than 11,000 models.

### Microsoft-Decision-1.1
**Status:** GA

A specialised, low-cost decision model for routing, classification, prioritisation, verification and workflow control.

- **What's new:** it now accepts image inputs and is more than twice as fast as Decision-1.
- **Pricing:** charged per input token (from $0.042 per million on Global Standard), with output tokens included.
- **Availability:** also available through OpenRouter and Vercel.
- **Suggested pattern:** send the frequent, high-volume choices in an agent loop to the decision model, and keep larger generative models for reasoning and writing.
- **Thresholds:** treat confidence thresholds as application policy and calibrate them on labelled data.

- Docs: [Deploy and use Microsoft-Decision-1.1 in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/how-to/use-foundry-models-microsoft-decision)
- Docs: [Use the Azure OpenAI Decisions API](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/decisions)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Microsoft Source – Ignite 2026](https://news.microsoft.com/source/2026/11/17/microsoft-ignite-2026-empowering-human-ambition-intelligence-and-trust/)

### Managed Compute
**Status:** GA

Managed Compute serves open models from the catalog's Hugging Face collection on dedicated GPUs. Microsoft runs the serving runtime, containers and security patching.

- **Pricing:** you pay hourly per accelerator while the deployment runs, so cost depends on GPUs and uptime rather than request volume.
- **Deploying:** choose from 150+ models and a deployment template that sets context length, runtime and GPUs.
- **Quota:** counted in GPUs and separate from VM quota.
- **Clients:** OpenAI-compatible runtimes let you reuse your existing OpenAI client.
- **Deployment regions:** Global and US or EU Data Zone deployments are supported.

- Docs: [Deploy open-source models with managed compute](https://learn.microsoft.com/en-us/azure/foundry/how-to/deploy-models-managed)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### LoRA adapters and Bring Your Own Weights on Managed Compute
**Status:** LoRA adapters – Preview. Bring Your Own Weights – Limited public preview.

You can serve LoRA adapters produced by Foundry post-training on Managed Compute. You can also bring your own model weights.

- Docs: [Deploy open-source models with managed compute](https://learn.microsoft.com/en-us/azure/foundry/how-to/deploy-models-managed)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Model router – Auto
**Status:** Preview

Set `model="auto"` to have requests routed to a suitable model without deploying model router yourself. Auto works in all 32 model router regions, and each response names the model that answered. Deploy your own router instead when you need any of these:

- dedicated rate limits
- your own routing mode or model subset
- Data Zone Standard processing

- Docs: [Quickstart: Get started with model router](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/model-router)
- Docs: [Deploy and configure model router – Choose Auto or your own deployment](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/model-router-configure)
- Docs: [Model router concepts](https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-router)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Model router – more APIs, larger pool, routing control and inspection
**Status:** Preview (for the items marked preview in the announcement)

- **More APIs:** call the router through the Responses API (preview), Chat Completions, or the Messages API (preview) for Claude models you deploy. GitHub Copilot CLI can also run on the router.
- **Larger routing pool:** 45 models from seven providers. Deployments that use the full pool pick up new models automatically (preview).
- **Routing control (preview):**
  - override the routing mode or model list for a single request
  - keep long conversations on one model while its prompt cache is warm
  - serve routed requests from your existing deployments first
- **Evaluation and inspection:** compare the router with a single-model baseline on your own data. See why each request was routed where it was (preview).
- **Governance:** model router honours Azure Policy model restrictions.

- Docs: [Call model router with Responses, Chat Completions, or Messages](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/model-router-apis)
- Docs: [Deploy and configure model router](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/model-router-configure)
- Docs: [Govern model router with Azure Policy](https://learn.microsoft.com/en-us/azure/foundry/how-to/model-router-policy)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### AI Gateway (and model router inside AI Gateway)
**Status:** AI Gateway – GA. Automatic model selection with model router inside AI Gateway – Preview.

AI Gateway gives applications and agents a central entry point for AI models and MCP tools, with governance applied at the gateway. Model router can now select models automatically inside the gateway.

- Docs: [AI Gateway documentation](https://learn.microsoft.com/en-us/azure/ai-gateway/)
- Docs: [Quickstart: Create an AI Gateway](https://learn.microsoft.com/en-us/azure/ai-gateway/quickstart-create-ai-gateway)
- Docs: [Configure Azure AI Gateway in your Foundry resources](https://learn.microsoft.com/en-us/azure/foundry/configuration/enable-ai-api-management-gateway-portal)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### MAI-Image-2.7 and MAI-Image-2.7-Flash
**Status:** Public preview

These are Microsoft AI image models for text-to-image generation and image-to-image editing.

| Model | Best for | Approx. cost per 1,000 images |
|---|---|---|
| MAI-Image-2.7-Flash | High-volume work, such as generating product colour variants | ~$10 |
| MAI-Image-2.7 | Harder edits, such as changing a fabric while preserving stitching and labels | ~$35 |

- Docs: [Deploy and use MAI image models in Microsoft Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/how-to/use-foundry-models-mai-image)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### MAI-Code-2-Flash
**Status:** Limited-access preview

A fast Microsoft AI coding model for targeted edits and routine fixes. In MAI's launch benchmarks it averaged a 61% pass rate at about 5 cents per task on promotional pricing. The larger MAI-Code-2, for multi-file work such as complex refactors, is coming soon.

- Docs: no dedicated Microsoft Learn page found. For the related MAI model family, see [Deploy and use MAI image models](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/how-to/use-foundry-models-mai-image) and [Deploy and use MAI-Thinking-1](https://learn.microsoft.com/en-us/azure/foundry/foundry-models/how-to/use-foundry-models-mai-thinking).
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### fal video models (Kling, LTX, MiniMax)
**Status:** Preview

Third-party video generation models from fal, available in Foundry through video generation APIs.

- Docs: [Fal models on Microsoft Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/how-to/fal-ai-models/enable-fal-models)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Baseten on Foundry
**Status:** Public preview (request access)

Baseten-served models run in Foundry as serverless, pay-as-you-go deployments, either globally or in the US Data Zone, through the Chat Completions API.

- Docs: [Use Baseten on Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/how-to/baseten/enable-and-deploy-models)
- Docs: [Baseten model catalog, deployment types, and regions](https://learn.microsoft.com/en-us/azure/foundry/how-to/baseten/baseten-model-catalog)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

---

## 5. Enterprise context (Microsoft IQ and Foundry IQ)

### Microsoft IQ
**Status:** GA

Microsoft IQ is a shared enterprise context layer, so business context is reused across agents rather than rebuilt for each application. It brings together four sources:

- **Work IQ:** collaboration context
- **Fabric IQ:** business data
- **Foundry IQ:** organisational knowledge
- **Web IQ:** current web information

It offers 350+ connectors, and Foundry accesses it through MCP. Web IQ is now open to all Azure customers with no waitlist. Its new **Auto** mode handles multi-source retrieval, including new Places and Weather sources, in one call. **Auto Advanced** refines queries and retrieves again for harder questions.

- Docs: [Microsoft IQ documentation](https://learn.microsoft.com/en-us/microsoft-iq/)
- Docs: [Microsoft Web IQ documentation](https://learn.microsoft.com/en-us/web-iq/)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Microsoft Source – Ignite 2026](https://news.microsoft.com/source/2026/11/17/microsoft-ignite-2026-empowering-human-ambition-intelligence-and-trust/)

### Foundry IQ knowledge sources – SharePoint (indexed), Azure SQL and file upload
**Status:** GA

These knowledge sources bring more enterprise content into permission-aware agentic retrieval:

- **SharePoint indexed:** retrieves libraries, lists and pages while honouring supported user, Entra group and site-group permissions. Permissions are captured at indexing, so changes to inherited permissions can require a resync.
- **Azure SQL:** indexes database content.
- **File upload:** lets you upload curated files without first provisioning Azure Storage.

- Docs: [Create an indexed SharePoint knowledge source](https://learn.microsoft.com/en-us/azure/search/agentic-knowledge-source-how-to-sharepoint-indexed)
- Docs: [Create an indexed Azure SQL knowledge source](https://learn.microsoft.com/en-us/azure/search/agentic-knowledge-source-how-to-azure-sql)
- Docs: [Create a file knowledge source](https://learn.microsoft.com/en-us/azure/search/agentic-knowledge-source-how-to-file)
- Docs: [What is a knowledge source?](https://learn.microsoft.com/en-us/azure/search/agentic-knowledge-source-overview)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Semantic chunking and image descriptions
**Status:** GA

- **Semantic chunking:** splits documents along meaningful boundaries rather than fixed lengths, which improves retrieval quality.
- **Image descriptions:** make charts and diagrams inside documents useful for retrieval.

Both are delivered through the Azure Content Understanding skill.

- Docs: [Chunk and vectorize content with the Azure Content Understanding skill](https://learn.microsoft.com/en-us/azure/search/search-how-to-semantic-chunking-content-understanding)
- Docs: [Azure Content Understanding skill](https://learn.microsoft.com/en-us/azure/search/cognitive-search-skill-content-understanding)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Knowledge graphs (entity graphs and topic graphs)
**Status:** Public preview

- **Entity graphs:** connect facts across documents using your own ontology or an existing graph. They support natural-language and GQL queries, with citations back to the sources. Best for precise questions about relationships.
- **Topic graphs:** automatically organise content into a browsable hierarchy without needing an ontology. Best for broader questions, such as recurring themes across project retrospectives.

- Docs: [Knowledge graph features overview](https://learn.microsoft.com/en-us/azure/search/knowledge-graph-features-overview)
- Docs: [Create and query an entity graph](https://learn.microsoft.com/en-us/azure/search/agentic-knowledge-source-how-to-entity-graph)
- Docs: [Azure skill for Foundry IQ (Foundry IQ plugin)](https://learn.microsoft.com/en-us/azure/developer/azure-skills/plugins/foundry-iq/foundry-iq)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Microsoft-Retriever-1
**Status:** Public preview

A specialised retrieval model that handles query planning and repeated searches over your existing index, with no reindexing required. In auto mode it can escalate harder queries to a larger model. In Microsoft's agent evaluation, delegating retrieval to it used 32% fewer input tokens than BM25-only search, with higher cited recall and answer correctness.

- Docs: [Use Microsoft Retriever 1 in Foundry IQ](https://learn.microsoft.com/en-us/azure/search/agentic-retrieval-how-to-use-microsoft-retriever)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Fabric IQ semantic models, OneLake shortcuts and mirrored items as knowledge sources
**Status:** Public preview

Foundry IQ retrieval can now draw on more of your Microsoft Fabric estate: semantic models, OneLake shortcuts and mirrored items.

- Docs: [Create an indexed OneLake knowledge source](https://learn.microsoft.com/en-us/azure/search/agentic-knowledge-source-how-to-onelake)
- Docs: [Use OneLake files in Microsoft Foundry](https://learn.microsoft.com/en-us/fabric/onelake/onelake-foundry-knowledge)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### OneLake item-level permissions and Purview sensitivity labels
**Status:** Public preview

Source access permissions and Microsoft Purview sensitivity policies are enforced at retrieval time, including when retrieval runs over MCP. Purview checks fail closed: if a policy can't be verified, the content isn't returned.

- Docs: [Preserve OneLake permissions in Foundry IQ (preview)](https://learn.microsoft.com/en-us/azure/search/search-indexer-onelake-permissions)
- Docs: [Ingest Microsoft Purview sensitivity labels and enforce document-level security (preview)](https://learn.microsoft.com/en-us/azure/search/search-indexer-sensitivity-labels)
- Docs: [Document-level access control in Foundry IQ](https://learn.microsoft.com/en-us/azure/search/search-document-level-access-overview)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Managed Foundry IQ setup
**Status:** Limited preview (by request). Rollout to all projects is targeted for December 2026.

Foundry provisions the underlying search resource for you, so you can start with a knowledge base directly in your Foundry project.

- Docs: [What is Foundry IQ?](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/what-is-foundry-iq)
- Docs: [Create a knowledge base in Foundry IQ](https://learn.microsoft.com/en-us/azure/search/agentic-retrieval-how-to-create-knowledge-base)
- Docs: [Quickstart: Add a Foundry IQ knowledge base to a hosted agent with a toolbox](https://learn.microsoft.com/en-us/azure/foundry/agents/quickstarts/quickstart-foundry-iq-hosted-agent)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

---

## 6. Governance, safety and cost

### Fleet and Operations (the Manage experience)
**Status:** Public preview

The new Manage experience gives platform teams a view across projects, instead of inspecting agents one by one.

- **Fleet:** shows the activity, health and cost of agents and models across a subscription.
- **Operations:** shows trends over time, so you can spot error or latency spikes and narrow down from subscription to the project that needs attention.

- Docs: [Monitor your agent fleet in Microsoft Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/control-plane/monitor-fleet)
- Docs: [Monitor agent and model operations in Foundry (preview)](https://learn.microsoft.com/en-us/azure/foundry/control-plane/monitor-operations)
- Docs: [Microsoft Foundry governance](https://learn.microsoft.com/en-us/azure/foundry/control-plane/overview)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Compliance view and Azure Policy coverage
**Status:** Not stated separately in the announcement. It was announced with the public-preview Manage experience; individual policy areas vary, for example tool and egress governance are in preview.

- **Compliance view:** links policies to the agents, model deployments and toolboxes that violate them. It shows these alongside Defender for Cloud recommendations and Purview insights.
- **Azure Policy:** covers approved models, agent types and container images, tools and MCP endpoints, hosted-agent egress, and safety protections.
  - **Audit** flags violations.
  - **Deny** blocks supported non-compliant create or update operations.
  - Existing violations still need remediation.

- Docs: [Monitor AI governance and compliance in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/control-plane/how-to-manage-compliance-security)
- Docs: [Built-in policies for model deployment](https://learn.microsoft.com/en-us/azure/foundry/how-to/model-deployment-policy)
- Docs: [Govern agent kinds and hosted agent container images](https://learn.microsoft.com/en-us/azure/foundry/how-to/agent-deployment-policy)
- Docs: [Create custom policies for Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/how-to/custom-policy-definition)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Agent controls
**Status:** Public preview

A managed Azure service that evaluates an agent's proposed actions while it runs. It combines deterministic rules, safety classifiers and LLM judges. For example, a rule can reject a funds transfer above an approved limit before the tool executes. It is built on the open-source Agent Control Specification (ACS). The service returns a decision, and your agent host is responsible for enforcing it.

- Docs: [What are agent controls? (preview)](https://learn.microsoft.com/en-us/azure/foundry/agent-controls/overview)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Foundry guardrails with custom rules
**Status:** Private preview (request access)

You can configure and assign your own business rules alongside Foundry's built-in safety protections. Rules are enforced at run time at supported intervention points. For example, you can block a named tool before it runs without adding separate enforcement code to the agent.

Microsoft suggests pairing these controls with AI Red Teaming and the safety rubric evaluators, so you test for both unsafe behaviour and unnecessary refusals.

- Docs: [Guardrails and controls overview in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/guardrails/guardrails-overview)
- Docs: [How to configure guardrails and controls in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/guardrails/how-to-create-guardrails)
- Docs: [AI Red Teaming Agent](https://learn.microsoft.com/en-us/azure/foundry/concepts/ai-red-teaming-agent)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Cost views
**Status:** Public preview

Break down subscription spend by project, agent and model, using Azure Cost Management data that includes your negotiated prices. Usage appears within minutes. Priced cost data typically follows in 8–24 hours, or up to 72 hours for pay-as-you-go.

- Docs: [View project, agent, and model costs (preview)](https://learn.microsoft.com/en-us/azure/foundry/how-to/view-project-costs)
- Docs: [Cost and FinOps in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/manage-costs)
- Docs: [Analyze Microsoft Foundry costs in Azure Cost Management](https://learn.microsoft.com/en-us/azure/foundry/how-to/analyze-costs-cost-management)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Cost controls (budgets)
**Status:** Public preview

Set dollar or token budgets on a resource, project, model deployment, agent or hosted-agent session. Controls count usage as requests run rather than waiting for billing data. For example, you can send an alert through Event Grid at 80% of a budget and block new requests at 100%.

Limitations:

- Coverage is currently limited to supported GPT and o-series model tokens. It excludes tool charges, hosted-agent compute and provisioned throughput, and model router isn't fully covered.
- Budgets are not a guaranteed invoice cap.
- Blocked non-streaming requests return HTTP 429 with a budget-exceeded cause. Treat this as a budget issue, not a transient rate limit to retry.

- Docs: [Cost controls overview (preview)](https://learn.microsoft.com/en-us/azure/foundry/concepts/cost-controls)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

### Caller attribution
**Status:** Private preview (request access)

Tag requests by application, cost centre or team, then see model costs broken down by those tags. It starts with Azure OpenAI in Foundry Models.

- Docs: no dedicated Microsoft Learn page found. See the related [Cost and FinOps in Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/manage-costs) and [Billing concepts for Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/billing-concepts).
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/)

---

## 7. Foundry on AKS

AKS AI Manager for Foundry is for teams that already run Azure Kubernetes Service, or that need AI workloads inside a network or compliance boundary they manage themselves.

### Open-weight models on your own AKS clusters
**Status:** Limited preview

Select a model in Foundry and serve it on your own cluster's GPU node pools. Your team chooses GPUs and regions based on cost, latency and data residency, while Foundry handles the deployment setup.

- Docs: [AI Manager concepts (preview)](https://learn.microsoft.com/en-us/azure/aks/ai-manager/concepts)
- Docs: [Quickstart: Deploy a model with AI Manager (preview)](https://learn.microsoft.com/en-us/azure/aks/ai-manager/quickstart)
- Docs: [Manage model deployments with AI Manager (preview)](https://learn.microsoft.com/en-us/azure/aks/ai-manager/manage-deployments)
- Docs: [AI Manager resource reference (preview)](https://learn.microsoft.com/en-us/azure/aks/ai-manager/reference)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Book of News](https://news.microsoft.com/events/ignite/2026/book-of-news/)

### Hosted agents on your own AKS clusters
**Status:** Limited preview (request access). Public preview targeted for early December 2026.

Keep the Foundry APIs, the `azd` deployment flow and the endpoints, while the agent runtime runs on your own cluster. Each session runs in its own pod inside a lightweight VM for isolation.

- **Foundry manages:** the hosted-agent lifecycle and integration components.
- **Your platform team operates:** the cluster, node pools, networking, container registry and storage.

- Docs: [What are hosted agents?](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/hosted-agents)
- Docs: [Foundry Hosted Agents (Microsoft Agent Framework)](https://learn.microsoft.com/en-us/agent-framework/hosting/foundry-hosted-agent)
- Announcement: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/)

---

## 8. Mentioned at Ignite but not new

### Already available before Ignite

| Feature | Status | Documentation |
|---|---|---|
| Agent Optimizer | GA since October 2026 | [What is the agent optimizer?](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/agent-optimizer-overview) |
| Browser Automation (core tool) | GA since 19 October 2026 | [What is the Browser Automation tool?](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/browser-automation) |
| Resilient execution / long-running recovery for hosted agents | GA since October 2026 | [What are hosted agents?](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/hosted-agents) |
| Microsoft Copilot harness for prompt agents | Public preview (introduced October 2026) | [Use the Microsoft Copilot harness with prompt agents](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/use-tools-skills-copilot-harness); [Prompt agents in Foundry Agent Service](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/prompt-agents) |

**Agent Optimizer:** automatically improves prompt agents and hosted agents by evaluating their behaviour and generating candidate improvements.

**Resilient execution:** lets opted-in agents recover long jobs after crashes, restarts or redeployments. Recovery re-runs the handler, so side effects must be idempotent.

**Microsoft Copilot harness:** Microsoft runs the agent loop and sandbox. You supply knowledge, skills and tools.

### Announced as "coming soon"

| Feature | Expected | Documentation |
|---|---|---|
| A2A endpoints for hosted agents | Public preview, coming soon | [Enable incoming A2A on a Foundry agent](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/enable-agent-to-agent-endpoint) |
| Web IQ-powered Web Search for Toolboxes | Coming soon | [Web search tool](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/web-search) |
| Browser Automation profile reuse | Preview, coming soon | [Browser Automation tool](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/browser-automation) |
| Skills CRUD API | GA, coming soon | [Use skills in Foundry](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/skills) |
| Foundry IQ Serverless (scale-to-zero, usage-based billing) | GA per the Learn release notes for November 2026 (the round-up said GA was planned for December 2026) | [Optimize costs for the Foundry IQ Serverless service](https://learn.microsoft.com/en-us/azure/search/serverless-cost-optimization); [What's new in Foundry IQ (Azure AI Search)](https://learn.microsoft.com/en-us/azure/search/whats-new) |
| Hermes Enterprise on Foundry | Coming soon | No Learn page found |
| MAI-Code-2 | Coming soon | No Learn page found |
| Meta Muse Wonder, Muse Spark 1.3 and Muse Ember | Coming soon | No Learn page found |

Source for all items in this section: [Foundry round-up](https://devblogs.microsoft.com/foundry/whats-new-in-microsoft-foundry-ignite-2026/); [Agent Service round-up](https://devblogs.microsoft.com/foundry/whats-new-in-foundry-agent-service-at-ignite-2026/); [VS Magazine](https://visualstudiomagazine.com/articles/2026/11/19/whats-new-in-microsoft-foundry-at-ignite-2026.aspx?p=1)

---

## Further viewing (Ignite 2026 sessions referenced in the announcements)

Links are the ones Microsoft gives in the announcements. Each entry links the Ignite session page, the YouTube recording, or both.

- **BRK240:** [Build and scale the next generation of AI agents in Microsoft Foundry](https://ignite.microsoft.com/en-US/sessions/1787856609563001Ep0b-1791588070636001Coui?source=sessions) ([YouTube](https://www.youtube.com/watch?v=_1ZEr5BSi3s))
- **BRK242:** [Build your self-improving AI Platform with Microsoft Foundry](https://ignite.microsoft.com/en-US/sessions/1787856609892001EgHv-1791588100232001CFk6?source=sessions) ([YouTube](https://www.youtube.com/watch?v=kpqnUaS5438))
- **BRK243:** [How much should you own? Choosing the right agent architecture](https://ignite.microsoft.com/en-US/sessions/1787856610049001EgNH-1791588175331001CupD?source=sessions) ([YouTube](https://www.youtube.com/watch?v=7XIe7PRR4fc))
- **BRK249:** [From traces to better agents: The Foundry improvement loop](https://ignite.microsoft.com/en-US/sessions/1787856610944001ErzW-1791588218863001CWHQ?source=sessions)
- **BRK251:** [Agents in production: From issue detection to continuous improvement](https://ignite.microsoft.com/en-US/sessions/1787856611240001E5kl-1791588219313001COjb?source=sessions)
- **BRK254:** [Turn enterprise data into a durable advantage with Microsoft AI models](https://www.youtube.com/watch?v=tsWjDjFLlng) (YouTube)
- **BRK297:** [The shift from RAG to context: Grounding agents with Foundry IQ](https://www.youtube.com/watch?v=7SwSQuxOpqA) (YouTube)
- **Agent oversight, governance and safety:**
  - **BRK312:** [The trust foundation for the next era of intelligence](https://www.youtube.com/watch?v=eVo9ZpSFq-o) (YouTube)
  - **BRK248:** [Trust at scale: Governance lessons from Microsoft](https://www.youtube.com/watch?v=IeD44V-_mzU) (YouTube)
  - **BRK250:** [Govern AI everywhere: From open frameworks to enterprise control](https://www.youtube.com/watch?v=zF5gEcN5BZQ) (YouTube)
- **BRK422:** [Run open-weight models, post-training, and agents on AKS](https://ignite.microsoft.com/en-US/sessions/1787856637461001ETKM-1791588350040001CQCY?source=sessions)
- **INV641:** [Harnessing Your IQ with a continuously improving agent platform](https://www.youtube.com/watch?v=USCPjmePxpM) (YouTube, Jay Parikh and Arun Ulagaratchagan)
