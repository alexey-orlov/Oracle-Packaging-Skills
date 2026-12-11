---
slug: application-management-agents
status: confirmed
spec_version: 1
generated_with: { roadmap_version: '2026-09-22', catalog_version: '2026-12-10' }
roadmap_item_id: automated-incident-rca
roadmap_block: Monitoring & incident response
---

# Application management agents

- **Site:** Application management agents
- **Internal slide:** Application management agents App
- **External:** Application management agents
- **External subheading:** Accelerator App by SoftServe
- **Note:** The site writes every string in sentence case since its rebrand; the internal slide adds App.
- **Source:** naming-and-clearance §2; name check of 2026-12-10 (passed every rule; 'application management' also names monitoring tools, so the one-liner names the apps and the change work)
- **Source of the name:** user:2026-12-10
- **Eyebrow:** Oracle AI & Data Solutions
- **Roadmap note:** Not one to one. No roadmap item fits, so the pack points at the closest: automated-incident-rca (finding the root cause of IT incidents), which covers its investigation half but not its change half (build tasks, fixes, tests). A new item is proposed to the roadmap owner (see the open questions).

## One-liner

- **Full:** Business changes delivered sooner by the team that runs the customer-service and sales apps: agents trace each failure and draft the fix, tests and build tasks for approval.
- **Short:** Business changes sooner: agents trace each failure and draft the fix for the team to approve.
- **Banned words checked:** yes
- **Source:** user:2026-12-10

## Problem and solution

### Problem

The team that runs a company's customer-service and sales apps loses days chasing failures across them by hand, so the changes the business asked for arrive late and cost more.

### Solution

Engineers review and approve instead of searching: agents in their existing AI tool check every app and draft each fix or build task, so the same team delivers more changes.

- **Sub-problems:**
  - **Rework after release:** vague requests are built as written and come back after release.
  - **AI that can't see the apps:** engineers paste chat answers into code, because the AI tool has no access to the apps.
  - **The same failures return:** a fix closes the ticket, not the cause behind it.
- **Problem points:**
  - **Rework after release:** vague requests are built as written.
  - **AI that can't see the apps:** chat answers pasted into code by hand.
  - **The same failures return:** fixes close tickets, not causes.
- **Outcome chips:** Time to resolve ↓; Rework ↓; Changes delivered ↑
- **Reframe:** Approve the fix, don't hunt for it
- **Reframe question:** What broke, and what is the fix?
- **Today:** Engineers check each app by hand for every failure, write tickets from vague requests and paste chat answers into code, while business changes wait.
- **Tomorrow:** Agents in the team's AI tool gather the evidence across the apps and draft the fix, the build tasks and the tests; engineers review and approve each change, and spend the time saved on the changes the business asked for.
- **Note:** The owner's pick of 2026-12-10, B of three (the incident-only and the integration-only stories were each one slice of the job). The problem was reworded on the owner's direction: readable with no prior context, at the breadth of the whole job, not one demo scenario.
- **Source:** user:2026-12-10

## Who buys it

Heads of customer applications whose one team runs and changes them.

- **Buyer roles:** Head of customer applications; CRM or customer-experience platform owner; IT director for customer systems; Apps delivery manager
- **Buyer roles, operator:** Support engineer; Developer; Business analyst; Product owner
- **Buyer roles, payer:** Head of customer applications; IT director for customer systems
- **Buyer by industry:**
  - **Utilities:** Head of customer applications or CRM at the network operator or energy supplier
  - **Public sector:** Head of digital services or the case-management platform owner at the agency
  - **Telecoms and media:** Head of CRM or customer systems at the operator
  - **Financial services and insurance:** Head of customer platforms at the insurer or bank
- **Qualifying signals:**
  - Runs Oracle B2C Service with at least one of Oracle CPQ, Oracle Intelligent Advisor or Oracle Fusion Customer Data Management, joined by Oracle Integration
  - One team, in-house or a support provider's, supports and changes these apps from a backlog on Azure DevOps or Jira
  - Already licenses an AI tool: Microsoft Copilot, OpenAI's ChatGPT or Codex, or Oracle AI Agent Studio
  - Business change requests wait behind incidents, or rework after release is a known complaint
- **Disqualifiers:**
  - Security will not approve read-only API access to the apps, even on test sites
  - Only one of these apps, with no integrations between them
  - No AI tool licensed and no plan to license one
- **Note:** Buyer roles, signals and disqualifiers are internal. The line is the feature list's 'For …' and the site's 'Where it applies'.
- **Source:** user:2026-12-10

## Industries

### Utilities

- **Site label:** Utilities
- **Framing:**
  - **Problem:** At an energy network, an energy supplier or a water company, the apps team chases each stuck customer request through the service, quoting and customer-data apps by hand, while storms and outages flood the queue. Causes get fixed after the complaints arrive.
  - **Solution:** Agents trace each stuck request to its cause across the apps and draft the fix; the team approves it and clears the cause before the next outage peak.
  - **Entities:** service requests, customer accounts, premises and meters, customers who need priority support
- **Status:** plausible
- **What matters here:** Outages set which request comes first; priority-support customers stay hidden from the AI tool; the data steward approves each merge of customer records.
- **How the entities differ:** Customers tied to premises and meters, priority-support flags that must stay masked, and outage peaks as the clock; most utilities connect only some of these apps.
- **Note:** The source proposal's industry. No other utility was found on Oracle B2C Service, so the standing rests on the proposal and Oracle's own utilities offer.
- **Source:** research-brief: The industries; user:2026-12-10
- **Icon:**
  - **File:** visuals/vertical-0-bolt-ink.png
  - **Name:** bolt
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/bolt
  - **File, white:** visuals/vertical-0-bolt-white.png

### Public sector

- **Site label:** Public sector
- **Framing:**
  - **Problem:** A benefits, tax or local-government agency answers citizens from eligibility rules written from legislation. When an answer comes out wrong, its apps team traces it rule by rule through the service and rules apps by hand, and policy changes reach the rules late.
  - **Solution:** Agents trace each wrong outcome to the rule and the record behind it and draft the rule change with its tests, dated to the policy start, for the policy owner to approve.
  - **Entities:** citizens, benefit claims, eligibility rules, cases
- **Status:** plausible
- **What matters here:** Rule changes dated to the policy start; the policy owner signs off; government hosting can limit how agents connect.
- **How the entities differ:** Citizens, claims and rules written from legislation instead of customers, quotes and premises; the rules app carries most of the work.
- **Note:** The strongest base for the rules app: most published users of Oracle Intelligent Advisor are government bodies.
- **Source:** research-brief: The industries; user:2026-12-10
- **Icon:**
  - **File:** visuals/vertical-1-building-community-ink.png
  - **Name:** building-community
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/building-community
  - **File, white:** visuals/vertical-1-building-community-white.png

### Telecoms and media

- **Site label:** Telecoms and media
- **Framing:**
  - **Problem:** An operator's apps team starts each day sifting the night's failed orders by hand, while customers wait on orders that never reached billing, and frequent price changes come back as rework.
  - **Solution:** The team starts on failures already sorted by cause, each with the orders waiting on it and a fix to approve, and every price change arrives with its tests.
  - **Entities:** subscribers, orders, bundles and price plans, the billing system
- **Status:** plausible
- **What matters here:** Failures arrive in bulk; billing, outside these apps, has the final word on each order; each price change needs re-testing across bundles.
- **How the entities differ:** Subscribers, orders and bundles; the billing system sits outside these apps and is read as evidence, not changed.
- **Note:** The evidence that operators run Oracle B2C Service joined to billing is dated (stories from 2013 to 2019).
- **Source:** research-brief: The industries; user:2026-12-10
- **Icon:**
  - **File:** visuals/vertical-2-antenna-ink.png
  - **Name:** antenna
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/antenna
  - **File, white:** visuals/vertical-2-antenna-white.png

### Financial services and insurance

- **Site label:** Financial services and insurance
- **Framing:**
  - **Problem:** An insurer's or a bank's apps team must explain why a quote failed or a complaint case stalled, to the customer and to the regulator, and rebuilds the answer app by app while the complaint deadline runs.
  - **Solution:** Agents explain each case source by source and draft the fix; each change waits for the approvers the firm names, and every step is logged for the regulator's questions.
  - **Entities:** policies, claims, complaints, quotes
- **Status:** plausible
- **What matters here:** The complaint deadline sets priority; whoever makes a change never approves or releases it; health and financial data stay hidden from the AI tool.
- **How the entities differ:** Policies, claims and complaints instead of service requests and premises; quotes come from a quoting tool joined to the service app.
- **Note:** The closest analogue to the source found: an insurer that joined its service app to its quoting tool.
- **Source:** research-brief: The industries; user:2026-12-10
- **Icon:**
  - **File:** visuals/vertical-3-building-bank-ink.png
  - **Name:** building-bank
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/building-bank
  - **File, white:** visuals/vertical-3-building-bank-white.png

### Held out

- **Note:** Only one university was found running the service and rules apps together; kept for a named opportunity.
- **Candidates:** Higher education

### Rejected

| Name | Reason |
|---|---|
| Industrial and high-tech makers | They run quoting and integration beside Fusion Sales, not Oracle B2C Service; their B2C Service users are consumer-support desks, a different team. |

## Capabilities

### Connectors to the apps

- **Stage:** Connect
- **Customization in this area:**
  - Which apps connect, and the custom objects and fields each connector reads
  - The security team's sign-off for each connector
  - Azure DevOps or Jira as the work board

| Category | Feature | Status | From tier | Specificity | Oracle product | Source |
|---|---|---|---|---|---|---|
| Service and customer records | Service records, contacts and their history read | partial | integration | (none) | oracle-b2c-service | concept-app; proposal-deck slide 5 |
| Service and customer records | Customer records and suspected duplicates read | partial | integration | (none) | oracle-fusion-customer-data-management | concept-app; proposal-deck slides 5, 11 |
| Quotes, rules and integrations | Quotes, revisions, pricing rules and rate tables read | partial | integration | (none) | oracle-cpq | concept-app; proposal-deck slides 5, 10 |
| Quotes, rules and integrations | Rule decisions read for a case | partial | integration | (none) | oracle-intelligent-advisor | concept-app; proposal-deck slides 5, 11; reading rule documents through an API is open question rules-api |
| Quotes, rules and integrations | Integration runs and their errors read | partial | integration | (none) | oracle-integration | concept-app; proposal-deck slides 5, 11 |
| Work board | Work board items read and created | partial | integration | (none) |  | concept-app; proposal-deck slide 5; research-brief: The workflow, generalized |

### Investigation

- **Stage:** Investigate
- **Customization in this area:**
  - The map of which integration serves which record, and what each custom error code means
  - The customer's own rule, rate-table and status names

| Category | Feature | Status | From tier | Customization | Specificity | Oracle product | Source |
|---|---|---|---|---|---|---|---|
| Evidence across the apps | Failed request traced across the apps | partial | pov | Built per engagement from the map of which integration serves which record | customer |  | concept-app; proposal-video; proposal-deck slide 9 |
| Evidence across the apps | Quote price explained line by line | partial | pov | The customer's rule and rate-table names | customer | oracle-cpq | concept-app; proposal-deck slide 10; whether every quoting site shows which rule priced each line is open question cpq-rule-trace |
| Evidence across the apps | Failed integration runs grouped by cause | partial | pov | Built per engagement from the map of which integration serves which record | customer | oracle-integration | concept-app; proposal-video; proposal-deck slide 11 |
| Evidence across the apps | Investigation started by a failure alert | roadmap | scaling |  | (none) |  | research-brief: What the other vendors ship; user:2026-12-10 |
| Cause and pattern | Cause stated, a source per claim, past cases | partial | pov |  | (none) |  | concept-app; proposal-video |
| Cause and pattern | Problem record drafted when a cause recurs | partial | pov |  | (none) |  | concept-app; user:2026-12-10 |

### Change drafting

- **Stage:** Draft
- **Customization in this area:**
  - The team's template for build tasks (user stories with acceptance criteria) and its checklist for when a build task is ready to build
  - Which integration runs are safe to retry, per integration
  - The team's coding and test conventions

| Category | Feature | Status | From tier | Customization | Specificity | Note | Oracle product | Source |
|---|---|---|---|---|---|---|---|---|
| Fixes | Proposed changes, each with its reason | partial | pov |  | (none) |  |  | concept-app; proposal-video |
| Fixes | Failed runs marked safe, retried on approval | partial | pov | Retry rules set per integration with the customer | customer | Proof of value recommends retries only; retries on approval come with Integration. | oracle-integration | concept-app; research-brief: What happens when things go wrong; user:2026-12-10; note shortened for the feature list's footnote |
| Fixes | Custom code and rule changes drafted | roadmap | integration |  | (none) |  |  | proposal-deck slides 7, 9-11 |
| Build tasks and tests | Request turned into build tasks with acceptance criteria | partial | pov |  | (none) |  |  | concept-app; proposal-video; proposal-deck slide 9 |
| Build tasks and tests | Test cases for every drafted change | roadmap | pov |  | (none) |  |  | proposal-deck slides 4, 9; user:2026-12-10 |
| Build tasks and tests | Quarterly Oracle update checked on the test site | roadmap | scaling |  | (none) |  |  | research-brief: The workflow, generalized; user:2026-12-10 |

### Approvals and guardrails

- **Stage:** Approve
- **Customization in this area:**
  - Which fields are masked, per kind of record
  - Who approves which kind of change
  - Where the audit log is kept and linked to the customer's change records

| Category | Feature | Status | From tier | Specificity | Note | Oracle product | Source |
|---|---|---|---|---|---|---|---|
| Approval | Every change waits for a named person's approval | partial | pov | (none) |  |  | concept-app; proposal-deck slide 13 |
| Approval | Approval routed by role, never to the requester | roadmap | integration | (none) |  |  | research-brief: What happens when things go wrong; user:2026-12-10 |
| Approval | Record merges only as data-steward requests | roadmap | integration | (none) |  | oracle-fusion-customer-data-management | research-brief: What happens when things go wrong; user:2026-12-10 |
| Data protection and audit log | Personal data masked before the AI tool | partial | pov | (none) | Free text masked in the proof of value; test sites masked from Integration. |  | concept-app; proposal-deck slide 13; research-brief: What happens when things go wrong; note shortened for the feature list's footnote |
| Data protection and audit log | Every step logged against person and ticket | partial | pov | (none) |  |  | concept-app; proposal-video; proposal-deck slide 13 |
| Data protection and audit log | Test sites first, read-only first, through Oracle Integration | roadmap | integration | (none) |  | oracle-integration | proposal-deck slides 5, 11, 13; concept-app |

### Agent setup and adoption

- **Stage:** Adopt
- **Customization in this area:**
  - The team's own AI tool: Microsoft Copilot, OpenAI Codex or Oracle AI Agent Studio for Fusion Applications
  - The team, its baseline and its internal AI champion

| Category | Feature | Status | From tier | Customization | Specificity | Source |
|---|---|---|---|---|---|---|
| Agent setup | Agents and instructions in the team's AI tool | roadmap | pov | Packaging the agents for the chosen AI tool: Microsoft Copilot, OpenAI Codex or Oracle AI Agent Studio for Fusion Applications | engine | proposal-deck slides 5, 8, 12, 15 |
| Adoption | Baseline, training, measurement on own tickets | roadmap | pov | The team's baseline and its champion | customer | proposal-deck slides 14, 15 |

## Workflow

### Inputs

| System | Detail | Data | Tier |
|---|---|---|---|
| Azure DevOps or Jira | the team's work board | tickets, past cases | export of the team's recent tickets in the proof of value; read-only API connector in the Integration package |
| Oracle B2C Service | the customer-service app | service records | records exported from a test site, personal data masked, in the proof of value; read-only API connector, test site then production, in the Integration package; business rules only where the API exposes them |
| Oracle Integration | the integration platform joining the apps | runs and their errors | exported error reports in the proof of value; read by API in the Integration package |
| Oracle CPQ | where the company quotes configured products; optional | quotes, pricing rules | quote and rule exports in the proof of value; read-only API connector in the Integration package |
| Oracle Intelligent Advisor | where eligibility rules live; optional | decisions, rule files | decision exports and rule project files in the proof of value; decisions through the decision service and rule project files exported by the team in the Integration package |
| Customer Data Management | the master record of each customer; optional | customer records | masked record exports in the proof of value; read-only API connector in the Integration package |

### 1. Take in the work

- **Actor:** human
- **Human in the loop:** yes
- **Role:** Engineer
- **Covers:** tickets from the work board, change requests from the business, the overnight report of failed integration runs, priority
- **Description:** An engineer on support duty takes a ticket, a change request from the business or the overnight report of failed integration runs, sets its priority and hands it to the agents in the team's AI tool.
- **If it fails:** Unknown record or out-of-scope request: the agent asks back, never guesses.
- **Vertical differences:**
  - **Utilities:** storms and outages flood the queue; outage severity decides which request comes first
  - **Public sector:** policy start dates bring bursts of rule-change requests
  - **Telecoms and media:** failed orders arrive in bulk as tickets
  - **Financial services and insurance:** the complaint deadline sets priority
- **Source:** proposal-deck slides 2, 5, 9; concept-app; research-brief: The workflow, generalized; research-brief: The industries

### 2. Investigate across the apps

- **Actor:** ai
- **Human in the loop:** no
- **Covers:** read-only reads of the record and everything linked to it in each connected app and on the work board; personal data masked before it reaches the AI tool; naming any source not read
- **Description:** The agents read the record and everything linked to it: the service record, the integration runs behind it, the master customer record, the rule decision, the quote and similar cases on the work board. Everything is read only, and personal data is masked before it reaches the AI tool.
- **If it fails:** A source refused or slowed: named in the answer, never implied complete.
- **Vertical differences:**
  - **Utilities:** customer accounts linked to premises and meters; priority-support flags stay masked
  - **Public sector:** citizen identifiers and claims; government hosting can limit how the agents connect
  - **Telecoms and media:** the billing system outside these apps holds the truth
  - **Financial services and insurance:** health and financial details masked before the AI tool sees them
- **Source:** proposal-deck slides 5, 13; concept-app; research-brief: What happens when things go wrong; research-brief: The industries

### 3. Find the cause and the pattern

- **Actor:** ai
- **Human in the loop:** no
- **Covers:** the cause stated first, a source for each claim, similar past cases on the work board, a problem record (the recurring cause logged once, so it gets fixed) when the cause recurs, problems found that were not asked about flagged apart
- **Description:** The answer states the cause first, then the evidence source by source, with similar past cases from the work board. When the cause recurs, a problem record is drafted so the cause, not only the ticket, gets fixed.
- **If it fails:** No cause, or two fit: says so, hands back to the engineer.
- **Vertical differences:**
  - **Public sector:** a wrong eligibility outcome explained rule by rule
  - **Telecoms and media:** a mismatch between the bundle sold and the service set up
  - **Financial services and insurance:** a failed quote or complaint explained in terms the customer and the regulator accept
- **Source:** concept-app; proposal-deck slide 9; user:2026-12-10 (problem records from the start); research-brief: The industries

### 4. Draft the fix, build tasks and tests

- **Actor:** ai
- **Human in the loop:** no
- **Covers:** proposed changes, each with its reason and whether it can be undone; build tasks (user stories with acceptance criteria); test cases for every drafted change; questions for the product owner; failed runs marked safe to retry or fix first
- **Description:** The agents draft what would fix the cause or deliver the request: proposed changes with their reasons, build tasks with their acceptance criteria, a test case for every change, and questions for the product owner where the request is unclear. For failed integration runs they recommend which look safe to retry, and why.
- **If it fails:** Vague request: questions for the product owner, not invented criteria.
- **Vertical differences:**
  - **Utilities:** price rules and rates change every year
  - **Public sector:** rule changes dated to the policy start
  - **Telecoms and media:** frequent catalogue and price changes, each tested across many bundles
  - **Financial services and insurance:** each rule change carries its approval and test evidence
- **Source:** concept-app; proposal-deck slides 7, 9-11; user:2026-12-10 (test cases from the start; retries recommended only in the proof of value); research-brief: The industries

### 5. Approve each change

- **Actor:** human
- **Human in the loop:** yes
- **Role:** Change owner
- **Covers:** one change at a time; each card shows its consequence and whether it can be undone; the owning role approves: the engineer, the data steward (the person who owns customer data) for record merges, the release manager for releases; the approver is never the requester; routing by role arrives in the Integration package
- **Description:** Each change waits for a named person, one at a time. The role that owns that kind of change approves it: an engineer, the data steward (the person who owns customer data) for customer-record merges, the release manager for releases, and never the person who asked for it. In the proof of value the engineer reviews every draft; routing by role comes with the Integration package.
- **If it fails:** If rejected, nothing changes in the apps.
- **Vertical differences:**
  - **Utilities:** merge requests for a priority-support customer's records go to the data steward
  - **Public sector:** changes to entitlement rules need the policy owner's sign-off
  - **Financial services and insurance:** the person who makes a change never approves it or releases it
- **Source:** concept-app; proposal-deck slide 13; research-brief: What happens when things go wrong; user:2026-12-10; research-brief: The industries

### 6. Apply, verify and record

- **Actor:** system
- **Human in the loop:** no
- **Covers:** test site first, production through the team's release; retries only after a check that a retry won't send the same record twice; customer-record merges only as merge requests for the data steward; an audit entry against the person and the ticket; the work board updated
- **Description:** An approved change is applied on a test site or through the team's normal release, and checked. Failed runs are retried only after a check that the target did not already receive them; customer records are merged only through a merge request the data steward reviews. Every read and write is logged against the person and the ticket. In the proof of value the team applies the approved drafts by hand.
- **If it fails:** Partly applied change: the chain stops and reports its state.
- **Vertical differences:**
  - **Utilities:** the audit trail supports reporting to the energy regulator
  - **Public sector:** records kept to public-records retention rules
  - **Financial services and insurance:** auditors test the change record directly, so it must carry the approval and the test evidence
- **Source:** concept-app; proposal-deck slide 13; research-brief: What happens when things go wrong; user:2026-12-10 (retries after a duplicate check; merges as requests); research-brief: The industries

### Outputs

| System | Detail | Data | Tier |
|---|---|---|---|
| Azure DevOps or Jira | the team's work board | tasks, tests, defects | drafts the team imports in the proof of value; created on approval through the connector in the Integration package |
| Oracle B2C Service | test site first | notes, status, templates | drafted for the team to apply by hand in the proof of value; written on approval through the connector in the Integration package |
| Oracle CPQ | test site | re-priced quotes | drafted for the team in the proof of value; re-priced on the test site on approval in the Integration package |
| Oracle Integration | the failed runs | retries of failed runs | recommended only in the proof of value; retried on approval, after a check that a retry won't send the same record twice, in the Integration package |
| Customer Data Management | the review queue of the data steward (the person who owns customer data) | merge requests | recommended only in the proof of value; raised on approval in the Integration package, never a one-click merge |

### Notes

- **Grouping note:** Seven practitioner steps (the standard support-and-change loop) grouped into six at the buyer's checkpoints: deciding which request comes first inside step 1; masking and naming unread sources inside step 2; the problem record inside step 3; applying, testing and recording joined in step 6.
- **Not ours:**
  - **Logging tickets and first routing to the team:** the service desk already does it
  - **Releasing to production:** the team's own release process; the pack hands changes to it
  - **Agents for business users:** a different buyer and job, inside the customer journey
  - **Detecting instructions planted in ticket or form text:** not detected; writes stay behind approval and scoped access
- **Integration by tier:**
  - **PoV:** Exports of the team's recent tickets, error reports, quotes and Oracle Intelligent Advisor rule project files in a test environment; drafts back as files and in the team's AI tool. Nothing connects to or writes into live systems.
  - **Integration:** Read-only API connectors to test, then production apps, through Oracle Integration; approved writes one action at a time; retries after a duplicate check; merge requests for the data steward; approval routing by role; approvals and the audit log built into the connectors.
  - **Scaling:** More teams and apps; the quarterly Oracle update check on the test site; starting on a failure alert.
- **Source:** proposal-deck slides 5, 7, 9-13, 15; concept-app; proposal-video; research-brief: The workflow, generalized; research-brief: What happens when things go wrong; user:2026-12-10

## Architecture

### Inputs

| System | Detail | Data | Tier |
|---|---|---|---|
| Azure DevOps or Jira | the team's work board | tickets, past cases | export of the team's recent tickets in the proof of value; read-only API connector in the Integration package |
| Oracle B2C Service | the customer-service app | service records | records exported from a test site, personal data masked, in the proof of value; read-only API connector, test site then production, in the Integration package; business rules only where the API exposes them |
| Oracle Integration | the integration platform joining the apps | runs and their errors | exported error reports in the proof of value; read by API in the Integration package |
| Oracle CPQ | where the company quotes configured products; optional | quotes, pricing rules | quote and rule exports in the proof of value; read-only API connector in the Integration package |
| Oracle Intelligent Advisor | where eligibility rules live; optional | decisions, rule files | decision exports and rule project files in the proof of value; decisions through the decision service and rule project files exported by the team in the Integration package |
| Customer Data Management | the master record of each customer; optional | customer records | masked record exports in the proof of value; read-only API connector in the Integration package |

### Stack, top to bottom

| Layer | Name | Vendor | Items | Summary | Label | Catalog id | Note |
|---|---|---|---|---|---|---|---|
| Application | Application management agents by SoftServe | SoftServe | Connectors to the apps; Agent instructions for investigation; Agent instructions for change drafting; Approvals and audit log | traces failures and drafts each change for approval | Reference design |  |  |
| AI tool | Microsoft Copilot · OpenAI Codex · Oracle AI Agent Studio for Fusion Applications | Customer's choice | Microsoft Copilot; OpenAI Codex; Oracle AI Agent Studio for Fusion Applications | whichever one the company already licenses |  | `oracle-ai-agent-studio` | One of the three, whichever the company licenses. Oracle AI Agent Studio for Fusion Applications fits a company on Fusion apps; Microsoft Copilot and OpenAI Codex are not Oracle products and have no catalog id. |
| Infrastructure | Oracle Cloud Infrastructure | Oracle | Oracle Integration; Identity and Access Management; Object Storage | runs the connectors, access control and file storage |  | `oci` |  |

### Outputs

| System | Detail | Data | Tier |
|---|---|---|---|
| Azure DevOps or Jira | the team's work board | tasks, tests, defects | drafts the team imports in the proof of value; created on approval through the connector in the Integration package |
| Oracle B2C Service | test site first | notes, status, templates | drafted for the team to apply by hand in the proof of value; written on approval through the connector in the Integration package |
| Oracle CPQ | test site | re-priced quotes | drafted for the team in the proof of value; re-priced on the test site on approval in the Integration package |
| Oracle Integration | the failed runs | retries of failed runs | recommended only in the proof of value; retried on approval, after a check that a retry won't send the same record twice, in the Integration package |
| Customer Data Management | the review queue of the data steward (the person who owns customer data) | merge requests | recommended only in the proof of value; raised on approval in the Integration package, never a one-click merge |

### Notes

- **Note:** Nothing changes in any app without a named person's approval, and every read and write is logged against that person and the ticket.
- **Platform overlap note:** Oracle's own AI explains one item at a time: Oracle Integration one failed run, Oracle Configure, Price, Quote (CPQ) one rule or quote; Oracle AI Agent Studio for Fusion Applications builds agents inside Fusion. This pack gathers the evidence across the apps and changes them only on a named approval.
- **Source:** proposal-deck slides 5, 8, 11-13; concept-app; research-brief: What the other vendors ship; research-brief: What is specific to the customer; infrastructure layer inferred from proposal-deck slides 11, 13 and the customer-specific research (approvals and audit built in the connector layer); the overlap positioning is ours, not yet agreed with Oracle

## Oracle products

| Id | Name | Role | Why | At PoV | At Integration | At Scaling | Source |
|---|---|---|---|---|---|---|---|
| oci | Oracle Cloud Infrastructure | required | Runs what the pack adds: the connectors the agents call, identity for their scoped service accounts, and storage for the approvals and the audit log. | Nothing: the proof runs on exports in the customer's test environment | The connectors, their identity and the approvals and audit store | The same, for more teams | inferred from proposal-deck slides 11, 13 and the customer-specific research (approvals and audit built in the connector layer) |
| oracle-integration | Oracle Integration | required | The controlled gateway every connector runs through, serving the apps to the AI tools as callable tools, and the source of the integration runs and errors the agents investigate. | Exported error reports of failed runs; retries recommended only | Connectors run through it; runs and errors read by API; retries on approval, after a check that a retry won't send the same record twice | Investigations started by a failure alert | proposal-deck slides 5, 11; concept-app; user:2026-12-10 |
| oracle-b2c-service | Oracle B2C Service | optional | The service app most failures surface in: the agents read the stuck request, its contact and its history, and write notes and status back on approval. | Records exported from a test site, personal data masked | API connector, test site then production: reads records; writes notes and status only on approval | API connector with usage and audit data, for more teams and sites | proposal-deck slides 2, 5, 7, 9; concept-app; user:2026-12-10 |
| oracle-cpq | Oracle Configure, Price, Quote (CPQ) | optional | Where the company quotes configured products: the agents explain why a quote priced as it did and draft the rule change behind a wrong price. | Quote, revision and pricing-rule exports | API connector: reads quotes and pricing rules; re-prices open quotes on the test site only on approval | API connector with usage and audit data; Oracle's quarterly CPQ updates checked on the test site | proposal-deck slides 7, 10; concept-app; user:2026-12-10 |
| oracle-intelligent-advisor | Oracle Intelligent Advisor | optional | Where eligibility rules live: the agents ask it for the decision on a case, so a wrong outcome is traced to its rule. | Rule project files and decision exports | Decision service API; rule project files read from the team's code repository | Decision service API with usage and audit data, across more rule projects | proposal-deck slides 7, 11; concept-app; user:2026-12-10; whether rule project files can be read through an API is open (research 5 row A7), so the Integration package reads them from the team's code repository |
| oracle-fusion-customer-data-management | Oracle Fusion Customer Data Management | optional | The single record of each customer shared across the apps: the agents find the duplicate customer records behind failed requests and raise merge requests for the data steward (the person who owns customer data) to approve. | Masked customer-record exports; merges recommended only | API connector: reads customer records; raises merge requests only on approval and never merges records itself | API connector with usage and audit data; duplicates linked to the failures they cause | proposal-deck slides 7, 11; concept-app; user:2026-12-10 |

## Metrics

- **Kpis note:** One set, built on the proposal's own measures (ticket throughput, rework, turnaround). Nothing is delivered and the proposal sets no baseline or target, so every figure is '-' and prints 'results to follow'; the proof of value records the baseline and the first result. The technical criteria are the proof's acceptance line only, never printed as results.

### Time to resolve an incident

- **Kind:** business
- **Signed off by:** Head of customer applications
- **Formula:** Hours from an incident ticket's opening to its resolution, median, on the team's own tickets: before the agents and with them
- **Baseline:** The team's own median over the last quarter, from its incident tickets
- **Figure:** -
- **Direction:** down
- **Label:** Time to resolve an incident
- **One-pager label:** Time to resolve an incident
- **Chip:** Time to resolve ↓
- **Source:** proposal-deck slides 2, 15; user:2026-12-10

### Changes delivered per month

- **Kind:** business
- **Signed off by:** Head of customer applications
- **Formula:** Business change requests released per month by the same team, before the agents and with them
- **Baseline:** The team's own monthly count over the last quarter, from its work board (Azure DevOps or Jira)
- **Figure:** -
- **Direction:** up
- **Label:** Changes delivered per month
- **One-pager label:** Changes delivered per month
- **Chip:** Changes delivered ↑
- **Note:** The proposal's 'ticket throughput', narrowed to business changes so that it measures capacity for change, not ticket volume.
- **Source:** proposal-deck slide 15; user:2026-12-10

### Changes reopened after release

- **Kind:** business
- **Signed off by:** CRM or customer-experience platform owner
- **Formula:** Released changes reopened or sent back within 30 days ÷ changes released, per month
- **Baseline:** The team's own share over the last quarter, from its work board
- **Figure:** -
- **Direction:** down
- **Label:** Changes reopened after release
- **One-pager label:** Rework after release
- **Chip:** Rework ↓
- **Note:** The proposal's 'rework'. The 30-day window is ours, agreed with each customer at the start of the proof.
- **Source:** proposal-deck slides 2, 15; user:2026-12-10

### Turnaround from request to release

- **Kind:** business
- **Signed off by:** Apps delivery manager
- **Formula:** Days from a change request's acceptance into the backlog to its release, median
- **Baseline:** The team's own median over the last quarter, from its work board
- **Figure:** -
- **Direction:** down
- **Label:** Turnaround from request to release
- **One-pager label:** Turnaround from request to release
- **Chip:** Turnaround ↓
- **Source:** proposal-deck slides 2, 15; user:2026-12-10

### Share of the team's work on changes

- **Kind:** leading
- **Signed off by:** Head of customer applications
- **Formula:** Change requests closed ÷ all items the team closes (change requests and incidents), per week, from its work board
- **Baseline:** The team's own share over the last quarter, from its work board
- **Figure:** -
- **Direction:** up
- **Label:** Share of the team's work on changes rather than support
- **Note:** Moves first and predicts changes delivered per month; prints only as a second line beneath it.
- **Source:** proposal-deck slide 2; user:2026-12-10

### engineers confirm the diagnoses

- **Kind:** technical
- **Formula:** Agent diagnoses the engineers accept as correct ÷ diagnoses reviewed, on the agreed cases
- **Figure:** -
- **Direction:** up
- **Note:** Proof acceptance only.
- **Source:** user:2026-12-10; agent-pick:2026-12-10 (worded as a clause, so the PoV line reads as one sentence: 'Proof accepted when a, b and c.')

### build tasks need no rewrite

- **Kind:** technical
- **Formula:** Drafted build tasks the product owner accepts with no rewrite of their acceptance criteria ÷ build tasks drafted, on the agreed requests
- **Figure:** -
- **Direction:** up
- **Note:** Proof acceptance only.
- **Source:** user:2026-12-10; agent-pick:2026-12-10 (worded as a clause, so the PoV line reads as one sentence)

### nothing skips approval

- **Kind:** technical
- **Formula:** Changes applied without a recorded, named approval; must be zero
- **Figure:** -
- **Direction:** down
- **Note:** Proof acceptance only.
- **Source:** proposal-deck slide 13; user:2026-12-10; agent-pick:2026-12-10 (worded as a clause, so the PoV line reads as one sentence)

## Packages

- **Status:** The proof of value's length and fee follow the owner's rule for a pack with no delivered project (user:2026-12-10); the Integration and Scaling packages are priced after the proof.
- **Anchor line:** Runs on the company's Oracle Integration, beside Oracle B2C Service and its other Oracle apps.
- **Value for Oracle and NVIDIA:** The agents reach the apps through Oracle Integration, the controlled gateway. The team gets more out of its Oracle customer-service and sales apps instead of replacing them.
- **Value for the client:** Engineers approve the cause and the fix instead of checking each app by hand. More of the team's week can then go to the changes the business asked for.
- **Legend:** ◐ partial · ● included · ●● advanced · — not in this package
- **Source:** user:2026-12-10 (proof length and fee; retries, merges, scope from the start); proposal-deck slides 5, 13, 15; research-brief: What happens when things go wrong; the Scaling cell of the Approvals and guardrails row is inferred

### PoV Jumpstart · S

- **Id:** pov
- **Scope:** Tested on past tickets.
- **Duration label:** 5 weeks
- **Duration note:** Indicative length for a pack with no delivered project; confirmed at scoping.
- **What you get:**
  - Agents in the team's own AI tool, run on its recent tickets and error reports, and on quotes and Oracle Intelligent Advisor rule project files where the team runs those apps
  - For each case: the cause with a source per claim, similar past cases, and a problem record (the recurring cause logged once, so it gets fixed) when it recurs
  - Drafted fixes, build tasks (user stories with acceptance criteria) and test cases, each for a named person to approve
  - Failed integration runs marked safe to retry or not, with the reason
  - A baseline and a measured result on the team's own work
  - The connector list with the security team's review under way, so the Integration package can start on approved connectors
- **Entry gate:**
  - Exports of the team's recent tickets and integration error reports, plus quotes and Oracle Intelligent Advisor rule project files where the team runs those apps, with personal data masked
  - The connector list with the security team from week 0, so its review runs alongside the proof
  - Access to the team's AI tool: Microsoft Copilot, OpenAI Codex or Oracle AI Agent Studio for Fusion Applications
  - Named engineers, a product owner and a data steward (the person who owns customer data) with time to review
  - The baseline measures agreed
- **In scope:**
  - Exported data in a test environment, with no connection to live systems
  - Personal data masked in records and in free text (ticket and note text) before it reaches the AI tool
  - Investigation, cause and pattern on the team's own recent cases
  - Drafted fixes, build tasks and test cases; failed runs recommended for retry, not retried
  - Baseline and measurement against it
  - Proof accepted when the engineers accept the agents' diagnoses on the agreed cases, the product owner accepts drafted build tasks without rewrite, and no change is applied without approval
- **Out of scope:**
  - Live API connectors and any write to the apps
  - Retrying failed integration runs: recommended only; retries after a check that a retry won't send the same record twice come in the Integration package
  - Merging customer records: offered only as merge requests for the data steward, in the Integration package
  - Approval routing by role
  - Undoing an applied change
  - Detecting instructions planted in ticket or form text: writes stay behind approval
  - The quarterly Oracle update check; starting on a failure alert
  - Agents for business users; logging tickets and first routing to the team
- **Source:** user:2026-12-10 (length, fee, retries, merges); proposal-deck slides 13, 15; research-brief: What happens when things go wrong; agent-pick:2026-12-10 (scope lines reworded to read cold, after the summary's editorial pass)
- **Duration:** 5–5 weeks (target 5, status indicative)
- **Services price:** €60K · indicative · Indicative, confirmed at scoping.
- **Infrastructure price per month:** to be defined · None expected: the proof runs in the customer's own test environment and AI tool.

### Integration · M

- **Id:** integration
- **Scope:** Read-only connectors to the apps through Oracle Integration, test sites first; approved changes written back one at a time.
- **Duration note:** About 3–5 months, the practice's standard; confirmed after the proof of value.
- **What you get:**
  - Read-only connectors to the team's apps and work board (Azure DevOps or Jira), test sites first, then production, through Oracle Integration
  - Approved changes written one action at a time
  - Failed runs retried on approval, after a duplicate check per integration
  - Customer-record merges raised as requests for the data steward
  - Approvals routed by role, never to the requester
  - Approvals and an audit log that work whichever AI tool the team uses
- **In scope:**
  - Read-only connectors to test, then production apps, through Oracle Integration as the gateway
  - Approved writes one action at a time
  - Retries after a duplicate check per integration
  - Merge requests for the data steward
  - Approval routing by role; the approver never the requester
  - Approvals and an audit log that work whichever AI tool the team uses
  - An undo plan per kind of change, or 'cannot be undone' shown before approval
  - Masking that holds on test sites and in live free text
  - Custom code added to the apps, and business-rule changes, drafted
- **Out of scope:**
  - One-click merges of customer records
  - More teams and apps
  - The quarterly Oracle update check; starting on a failure alert
  - Detecting instructions planted in ticket or form text
  - Agents for business users; logging tickets and first routing to the team
- **Source:** user:2026-12-10; research-brief: What happens when things go wrong; research-brief: What is specific to the customer; duration: the mini-site's shared delivery tiers, as in packs plan-vs-actual-investigation and project-history-insights; agent-pick:2026-12-10 (scope lines reworded to read cold, after the summary's editorial pass)
- **Duration:** 13–22 weeks (status indicative)
- **Services price:** to be defined · Priced after the proof of value.
- **Infrastructure price per month:** to be defined · To be confirmed after the proof of value.

### Scaling · L

- **Id:** scaling
- **Scope:** More teams and apps; each quarterly Oracle update checked on the test site; investigations started by a failure alert.
- **Duration note:** About 3–12 months, the practice's standard; confirmed after the proof of value.
- **What you get:**
  - More teams and apps on the same connectors and agent instructions
  - The quarterly Oracle update checked on the test site before it reaches production
  - Investigations started by a failure alert
  - Results tracked per team against its own baseline
- **In scope:**
  - More teams and apps on the same connectors and agent instructions
  - The quarterly Oracle update checked on the test site
  - Investigations started by a failure alert
  - Results tracked per team against its own baseline
- **Out of scope:**
  - Changes applied without a named approval
  - One-click merges of customer records
  - Detecting instructions planted in ticket or form text
  - Agents for business users; logging tickets and first routing to the team
- **Source:** user:2026-12-10; research-brief: What the other vendors ship; duration: the mini-site's shared delivery tiers, as in packs plan-vs-actual-investigation and project-history-insights; agent-pick:2026-12-10 (scope lines reworded to read cold, after the summary's editorial pass)
- **Duration:** 13–52 weeks (status indicative)
- **Services price:** to be defined · Priced after the proof of value.
- **Infrastructure price per month:** to be defined · To be confirmed after the proof of value.

### How each capability area is handled per tier

| Area | Feature areas | PoV | Integration | Scaling | Level at PoV | Level at Integration | Level at Scaling |
|---|---|---|---|---|---|---|---|
| Connectors to the apps | Connectors to the apps | Exports from the team's apps and work board (Azure DevOps or Jira); no live connection | Read-only connectors, test sites then production, through Oracle Integration | More apps on the same connectors | partial | included | advanced |
| Investigation | Investigation | Cause, evidence and past cases on the team's own recent cases | The same on live reads of the apps | Investigations started by a failure alert | included | included | advanced |
| Change drafting | Change drafting | Fixes, build tasks and test cases drafted; retries of failed runs recommended only | Custom code and business-rule changes drafted too | The quarterly Oracle update checked on the test site | partial | included | advanced |
| Approvals and guardrails | Approvals and guardrails | A named approval per draft, personal data masked, a log of each step | Approval routed by role, retries checked so no record is sent twice, customer-record merges sent to the data steward, a log of every step | The same approval rules for every team | partial | included | advanced |
| Agent setup and adoption | Agent setup and adoption | The team's own AI tool; baseline, training and measurement | Agent instructions and connectors handed to the team's champion | More teams, each against its own baseline | included | included | advanced |

### Why it sells for the partner

- **Oracle Integration at the centre:** every connector runs through the company's own Oracle Integration
- **The Oracle apps stay:** the team gets more out of Oracle B2C Service and its other Oracle apps instead of replacing them
- **A route for AI Agent Studio:** companies on Fusion apps can run the agents in Oracle AI Agent Studio for Fusion Applications
- **A contained start:** exported data only during the proof of value

### What each buyer gets

- **Operator:** Engineers, analysts and product owners stop checking each app by hand: each failure comes back with its cause and evidence, and each request with drafted build tasks and tests, for them to approve.
- **Payer:** The head of customer applications gets more business changes out of the same team, with every change approved by a named person and logged.

## Proof

- **Customer:** SSEN
- **Context:** An apps team keeps a company's customer-service and sales apps running and changes them. Chasing failures across the apps breaks up project work, vague requests come back as rework after release, and engineers paste chat answers into code by hand.
- **Delivered:** An engineer asks the agents why a customer's service request is stuck. They read the request, the record of each transfer between the apps behind it, the customer record and similar past cases, state the cause with a source for each claim, and draft the fix and its test. The engineer approves it, and every step is logged against the engineer and the ticket.
- **Divergence from the pack:** The source is a draft proposal to the source customer, dated 4 December 2026, with a concept app on simulated data: a scripted mock, not a working system. Nothing is built or delivered, no connector was approved and nothing was measured. The proposal covers one operator's five Oracle apps, one board and one AI tool, a six-week activation, and four scenarios written in its own industry's terms. The pack generalizes to any team that runs two or more of these apps joined by Oracle Integration, in four industries, on Azure DevOps or Jira and any of three AI tools. It adds what the proposal left out: approval routing by role, a duplicate check before any retry, merges only as requests for the data steward, test cases for every change and a problem record when a cause recurs; the quarterly update check and starting on a failure alert go to the roadmap. It leaves out the proposal's later agents for business users. On print, the site and the demo the proof is an illustrative case on simulated data, never the source customer.
- **Divergence line:** An illustrative case on simulated data; results come from the proof of value.
- **Source:** proposal-deck; proposal-video; concept-app; owner-note; user:2026-12-10
- **Proof headline:** Illustrative case: a stuck request traced across the apps and fixed on approval
- **Vertical case:** Case: the team that runs a company's customer-service and sales apps
- **Proof story, anonymized:** Illustrative case on simulated data: an engineer asks why a customer's service request is stuck. The agents trace it across the apps, state the cause with a source for each claim, and draft the fix and its test for the engineer to approve.

## Open questions

### rules-api

- **Question:** Can Oracle Intelligent Advisor's rule documents and Oracle B2C Service's business rules be read through an API?
- **Why:** None was found; the rule-reading steps of two scenarios rest on it. Cheapest check: one test site (the pack owner's architect).
- **Blocks:** `Claiming that the agents read rule documents or business rules.`

### approvals-audit-home

- **Question:** Where do approvals and the audit log live when the agents run in Microsoft Copilot, OpenAI Codex or Oracle AI Agent Studio for Fusion Applications?
- **Why:** None of the three was found to provide them, so the research puts them in the connectors; Agent Studio's tools also do not pass the user's identity on.
- **Blocks:** `'The architecture''s approval and audit claims, and the security statement.'`

### cpq-rule-trace

- **Question:** Can Oracle Configure, Price, Quote (CPQ) show which rule priced each quote line, on every site?
- **Why:** It depends on whether a site prices through pricing rules, scripts or both. Cheapest check: one CPQ test site.
- **Blocks:** `The 'quote price explained line by line' claim.`

### b2c-vs-fusion-service

- **Question:** Is Oracle moving Oracle B2C Service customers to Oracle Fusion Cloud Service, and should the pack add a connector for it?
- **Why:** Oracle B2C Service is a required product; Oracle's direction decides who the pack can be sold to. Ask Oracle's partner team.
- **Blocks:** `'Who the pack is sold to, and the timing of the Fusion Cloud Service connector.'`

### cdm-agent-claim

- **Question:** Does Oracle Fusion Customer Data Management ship its own agent in Oracle AI Agent Studio, as the proposal's slide on Agent Studio says?
- **Why:** None was found.
- **Blocks:** `Repeating the proposal's claim in any artifact.`

### merge-undo

- **Question:** Can a merge of two customer records in Oracle Fusion Customer Data Management be undone?
- **Why:** No undo is documented, and by default merges skip the data steward's review; merges are offered only as merge requests until this is answered.
- **Blocks:** `'Offering anything beyond merge requests, and calling a merge reversible.'`

### roadmap-item

- **Question:** No roadmap item fits this pack: a new item for application management (investigating failures across the apps and drafting the changes for approval) needs the roadmap owner's OK.
- **Why:** The closest, automated-incident-rca, covers the investigation half but not the change half (build tasks, fixes, tests).
- **Blocks:** `The roadmap reference.`

### what-exists-today

- **Question:** Which connectors or skills exist today, outside the concept demo?
- **Why:** Nothing in the inputs shows any built part, so no feature is marked available; every partial mark rests on the scripted demo.
- **Blocks:** `'Marking any feature available, and the first engagement''s build estimate.'`

### later-prices

- **Question:** What do Integration and Scaling cost?
- **Why:** Priced after the proof of value, by the owner's decision; no delivered project gives a basis.
- **Blocks:** `Any price beyond the proof of value on any artifact.`

## Settings

### Clearance

| Channel | Customer may be named |
|---|---|
| Internal | yes |
| Partner print | no |
| Customer site | no |
| Demo | no |

- **Anonymized descriptor:** Illustrative case on simulated data
- **Descriptor warning:** The source is a proposal to a UK electricity network operator: never present it as a customer, a result or a reference, and never print that industry beside the case. On print, the site and the demo the proof is an illustrative case on simulated data.
- **Internal-only facts:**
  - the source customer's apps, team size, boards and AI tool
  - that the source customer saw the proposal and the concept demo
  - the proposal's draft status and its six-week activation plan
  - the demo's scenarios as written: the register request, the power-cut text message, the quote for a named development
- **Forbidden strings:** SSEN; Scottish and Southern; SSE Networks; Kinloch Road; Priority Services Register; electricity network operator; distribution network operator; DNO
- **Approvals:** `'Oleksii Orlov (packaging lead): the source customer named for our own team only; not in print, on the site or in the demo, 2026-12-10'`
- **Source:** intake of 2026-12-10 (a proposal in progress, cleared for nothing outside our team)

### Build

- **Artifacts:** feature-list; deck; one-pager; exec-summary; listing; demo
- **Audience:** partner_print
- **Source:** user:2026-12-10

### Contacts

- **Partner print:**
  - **Name:** Karsten Tramborg
  - **Title:** Oracle Partnership Director
  - **Email:** ktram@softserveinc.com
- **Site:**
  - **Mailbox:** oracle@softserveinc.com
  - **Named:** Karsten Tramborg
- **Internal:**
  - **Name:** Oleksii Orlov
  - **Email:** RnDrequest@softserveinc.com
  - **Note:** Pack owner: Vlad Butenko, AI Product Manager.
- **Source:** naming-and-clearance §3; the sibling packs' contacts; the pack owner's note of 2026-12-07

### Deck

- **Images:**
  - **Today:**
    - **File:** visuals/today-B-woman-working.jpg
    - **Source:** Openverse / stocksnap
    - **Creator:** Kristin Hardwick
    - **Licence:** CC0 1.0
    - **Source URL:** https://stocksnap.io/photo/woman-working-N8RN8GIKZH
  - **Tomorrow:**
    - **File:** visuals/tomorrow-B-colleagues-meeting.jpg
    - **Source:** Openverse / stocksnap
    - **Creator:** Burst
    - **Licence:** CC0 1.0
    - **Source URL:** https://stocksnap.io/photo/colleagues-meeting-KPVOIKEPSG
- **Seller lead:** Why it sells for Oracle account teams.
- **Layers subtitle:** How Application management agents is layered: from Oracle infrastructure up to the agents.
- **Architecture subtitle:** The architecture from the Integration package; the proof of value runs on exports

### One-pager

- **Sub:** short
- **Sell heading:** Why it sells for Oracle account teams
- **Cta:**
  - **Question:** Ready to test the fit in one of your accounts?

### Executive summary

- **Capabilities left off:** Work board
- **Source:** agent-pick:2026-12-10 (owner delegated quality calls; the work board is the one non-Oracle connector on an Oracle slide, and every area keeps two rows)

### Provenance

- **Inputs:**
  - **Id:** proposal-deck
    - **Path:** Projects/Oracle/Customers/\<account>/… Oracle AI Apps.pptx
    - **Kind:** deck
    - **Read:** `'2026-12-10'`
    - **Note:** the proposal deck, a draft for discussion dated 4 December 2026; 16 slides
    - **Supplies:** `'the job, the pains, the apps and connectors, the guardrails, the tool options, the six-week activation'`
  - **Id:** proposal-video
    - **Path:** the same deck, slide 6
    - **Kind:** video
    - **Read:** `'2026-12-10'`
    - **Note:** a 101-second silent recording of the concept app
    - **Supplies:** `'three scenarios as run, the approvals and the audit log'`
  - **Id:** concept-app
    - **Path:** Projects/Oracle/Customers/\<account>/Customer Apps Assistant/index.html
    - **Kind:** feature-list
    - **Read:** `'2026-12-10'`
    - **Note:** the concept app the video was recorded in: one HTML file on simulated data
    - **Supplies:** `'four scenarios, the six connectors with their access, three guardrails'`
  - **Id:** owner-note
    - **Path:** Teams message from the pack owner, pasted by Alex (2026-12-07)
    - **Kind:** call-note
    - **Read:** `'2026-12-10'`
    - **Note:** the brief in the pack owner's words
    - **Supplies:** `'the pack''s intent: connect the Oracle apps to one agent through custom connectors'`
- **Research brief:** research-brief.md
- **Inventory:** `.scratch/inventory.md`
- **Research:** `.scratch/research/`
