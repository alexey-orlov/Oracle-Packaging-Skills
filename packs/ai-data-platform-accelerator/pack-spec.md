---
slug: ai-data-platform-accelerator
status: signing-off
spec_version: '1'
generated_with: { roadmap_version: '2026-09-22', catalog_version: '2026-10-01' }
---

# AI Data Platform accelerator

- **Site:** AI Data Platform accelerator
- **Internal slide:** AI Data Platform accelerator
- **External:** AI Data Platform accelerator
- **External subheading:** Built by SoftServe
- **Note:** The team's internal name stays internal: the platform's abbreviation and the version suffix never appear in anything partners or customers read (catalog naming rules). The channel rule's 'App' suffix and sentence case do not apply to an accelerator named after the platform it builds.
- **Source:** pawel-deck slide 1; story A, user:2026-12-10
- **Roadmap note:** No roadmap item: a platform accelerator that starts any AI Data Platform engagement, not a use case.
- **Source of the name:** user:2026-12-10
- **Eyebrow:** Oracle AI & Data Solutions

## One-liner

- **Full:** A ready Oracle AI Data Platform in the customer's own OCI tenancy in under an hour: one form and one unattended run instead of about a working day of console setup.
- **Short:** AI Data Platform ready in under an hour, not a working day.
- **Banned words checked:** yes
- **Source:** user:2026-12-10

## Problem and solution

### Problem

Before a data or AI team can start on Oracle AI Data Platform, a cloud engineer spends about a working day in the OCI console and the Workbench, building the access, the database, the platform and the team's tools step by step. Every demo and every project pays that day again, and a step done differently surfaces later as an access error, an exposed password or compute left running.

### Solution

A SoftServe engineer checks the tenancy, fills in one form and starts one run in OCI Resource Manager. About 40 minutes later the whole environment stands in one isolated compartment, with the Workbench set up for the team, secrets in a vault and a budget alert on. The engineer's part takes about 15 minutes, the whole setup under an hour, and the team starts the same day.

- **Problem points:**
  - **A day before day one:** 6–8 hours of console steps, by SoftServe's estimate, before any data work starts.
  - **Different every time:** a setup done by hand is hard to repeat in the next tenancy or region.
  - **Risks surface later:** a missed policy, a password in a script, compute left running.
  - **Leftovers on exit:** the platform creates storage and logs of its own that a manual delete leaves behind.
- **Sub-problems:**
  - **A day before day one:** Compartment, team group, policies, budget, vault, database, platform, workspace, then the Workbench's role, catalog and cluster: 6–8 hours by hand (SoftServe estimate), each step waiting on the last.
  - **Different every time:** Each customer, region or test environment is clicked together again, so no two come out the same.
  - **Risks surface later:** A missed policy shows up as an access error, a password typed into a script stays there, and compute nobody stops keeps billing.
  - **Leftovers on exit:** Deleting the platform leaves the storage buckets and log groups it created itself.
- **Outcome chips:** Time to a ready platform ↓; Hands-on time ↓; Time to a live demo ↓
- **Outcomes:** A ready platform in under an hour; About 15 minutes of an engineer's time; A live demo in the customer's tenancy within a day (planned)
- **Reframe:** Start on day one, not after a day of setup
- **Reframe question:** How soon can the team start building?
- **Today:** An engineer builds the environment by hand in the OCI console and the Workbench, step by step: 6–8 hours, by SoftServe's estimate.
- **Tomorrow:** The engineer fills in one form and starts one run; about 40 minutes later the team signs in to a ready Workbench.
- **Note:** Written for the engineering team by the owner's brief: the value is time to go live with the platform, not a business outcome.
- **Source:** pawel-deck slides 2-3 and notes; user:2026-12-10

## Who buys it

Cloud and data platform engineering leads who need a working Oracle AI Data Platform for a demo, a proof of value or a project

- **Buyer roles:** Head of data platform; Cloud or platform engineering lead; Data engineering lead; Enterprise or solution architect
- **Buyer roles, operator:** SoftServe cloud engineer, who runs it; The customer's data engineers, analysts and AI developers, who use it
- **Buyer roles, payer:** The leader who funds the AI Data Platform demo, proof of value or project
- **Qualifying signals:**
  - Plans a demo, a proof of value or a project on Oracle AI Data Platform
  - Has an OCI tenancy, or is setting one up
  - An Oracle team runs an AI Data Platform campaign at the account
  - Needs more than one environment: test and project, or several regions
- **Disqualifiers:** No OCI tenancy and no plan for one; Private endpoints required from day one (the next version); No one can grant the engineer administrator rights for the run
- **Note:** The same for every industry, so the pack lists none (owner's brief).
- **Source:** pawel-note; pawel-deck slide 2; user:2026-12-10

## Capabilities

### Check and deploy

- **Stage:** Deploy
- **Customization in this area:**
  - Set in the form: region, names, team, budget, sizes, tags

| Category | Feature | Status | Note | Source |
|---|---|---|---|---|
| Before the run | Tenancy checked first, read-only: home region, administrator rights, quotas, name clashes | available | Answers GO or NO-GO and changes nothing. | pawel-deck slide 4 |
| Before the run | Check and day-2 scripts run from OCI Cloud Shell, with nothing to install | available |  | pawel-deck slide 4 |
| One form, one run | One form in OCI Resource Manager: 37 inputs, smallest sizes by default | available |  | pawel-deck slide 4 |
| One form, one run | One run builds and sets up everything; any error fails the run | available |  | pawel-deck slides 3-4 |
| Tested stack | Terraform stack tested offline: plan tests with mocked providers | available |  | pawel-deck slide 4 |

### Build the platform

- **Stage:** Build
- **Customization in this area:**
  - Region and parent compartment
  - Database size
  - Landing bucket on or off
  - IP allow-list on or off

| Category | Feature | Status | Note | Oracle product | Source |
|---|---|---|---|---|---|
| Access | One isolated compartment, every resource tagged | available |  | oci | pawel-deck slide 4 |
| Access | Team group, new with its members or existing, with access limited to one compartment | available |  | oci | pawel-deck slide 4 |
| Platform | Oracle AI Data Platform with its workspace, AI features on | available |  | oracle-ai-data-platform | pawel-deck slides 3-4 |
| Data and AI | Oracle Autonomous AI Lakehouse, with Oracle APEX and SQL Developer Web | available |  | oracle-autonomous-ai-lakehouse | pawel-deck slides 3-4 |
| Data and AI | OCI Generative AI chat and embedding models, nothing to deploy | available |  | oci-generative-ai | pawel-deck slides 3-4 |
| Data and AI | Landing bucket for files arriving from outside | available |  | oci-object-storage | pawel-deck slides 3-4 |
| Network | Public endpoints behind mutual TLS and OCI sign-in, optional IP allow-list | available |  |  | pawel-deck slide 4 |
| Network | Private networking | roadmap | Planned for the next version. |  | pawel-deck slide 4 |

### Set up the Workbench

- **Stage:** Configure
- **Customization in this area:**
  - Cluster size and idle timeout

| Category | Feature | Status | Source |
|---|---|---|---|
| Ready for the team | Team given the Workbench administrator role | available | pawel-deck slides 3-4 |
| Ready for the team | Database connected to the Workbench as a catalog | available | pawel-deck slides 3-4 |
| Ready for the team | Spark notebook cluster that stops after 15 idle minutes | available | pawel-deck slides 3-4 |

### Guardrails

- **Stage:** Guard
- **Customization in this area:**
  - Budget amount, alert threshold and owner's email
  - Database stop and start schedule

| Category | Feature | Status | Note | Oracle product | Source |
|---|---|---|---|---|---|
| Security | Database password kept only in OCI Vault, never in logs or outputs | available |  | oci | pawel-deck slides 3-4 |
| Cost | Monthly budget with an email alert from day one | available |  |  | pawel-deck slides 2-4 |
| Cost | Notebook cluster stops when idle; optional database schedule | available | The platform's own catalog compute stays on, and is billed, until the teardown. |  | pawel-deck slides 3-4 |
| Drift | Tags from one input; a re-run changes nothing unless an input does | available |  |  | pawel-deck slide 4 |

### Hand over, run and exit

- **Stage:** Operate
- **Customization in this area:**
  - Used as is

| Category | Feature | Status | Source |
|---|---|---|---|
| Handover | Links, IDs and next steps as run outputs, and a handover for the team generated from them | available | pawel-deck slide 4; pawel-note |
| Handover | Smoke test, run as a team member, proves the team's rights | available | pawel-deck slide 4 |
| Day 2 | Start and stop the notebook cluster and the database | available | pawel-deck slide 4 |
| Day 2 | Read-only inventory of the environment, secrets masked | available | pawel-deck slide 4 |
| Exit | Teardown removes everything the run created, including what the platform creates itself | available | pawel-deck slides 3-4 |

## Workflow

### Inputs

| System | Detail | Data |
|---|---|---|
| OCI tenancy | the customer's own, subscribed to the region where the platform runs | administrator rights for the run; quotas for the database and the platform |
| One form | in OCI Resource Manager | region, names, the team and its members, budget and sizes: 37 inputs |

### Outputs

| System | Detail | Data |
|---|---|---|
| Project team | data engineers, analysts, AI developers | a ready Workbench: notebooks, the database catalog, AI models |
| Budget owner | by email | an alert when spend crosses the threshold |

### Notes

- **Not ours:**
  - **Loading the customer's data; building pipelines, dashboards or agents:** the project's work, done on the environment
  - **Connecting source systems such as ERP or HR:** project work; files can land in the bucket from day one
  - **Creating the OCI tenancy:** the customer's; the run needs one
  - **Private networking:** the next version
- **Source:** pawel-deck slides 3-4 and notes

## Architecture

### Inputs

| System | Detail | Data |
|---|---|---|
| SoftServe engineer | administrator rights in the customer's tenancy | one form: project name, region, team, budget |

### Stack, top to bottom

#### Set up by the accelerator

- **Name:** Workbench ready for the team
- **Vendor:** SoftServe
- **Items:** Team administrator role; Database catalog; Spark notebook cluster, stops when idle
- **Summary:** set up through the platform's own interface, inside the run

#### Platform

- **Name:** Oracle AI Data Platform
- **Vendor:** Oracle
- **Items:** Workspace; AI features on
- **Summary:** one workbench for data engineering, analytics and AI

#### Data and AI services

- **Name:** Data and AI services
- **Vendor:** Oracle
- **Items:** Oracle Autonomous AI Lakehouse; OCI Generative AI; OCI Object Storage landing bucket
- **Summary:** business data and vector search, AI models, files from outside

#### Guardrails

- **Name:** Built-in guardrails
- **Vendor:** SoftServe
- **Items:**
  - Isolated compartment, team access limited to it
  - Password only in OCI Vault
  - Budget alert from day one
  - Auto-stop for compute and the database
  - Tagged resources, scripted teardown
- **Summary:** safe to hand over

#### Runs in

- **Name:** OCI Resource Manager
- **Vendor:** Oracle
- **Items:** Terraform stack; One run, about 40 minutes
- **Summary:** in the customer's own OCI tenancy

### Outputs

| System | Detail | Data |
|---|---|---|
| Project team | data engineers, analysts, AI developers | signs in and starts building: pipelines, dashboards, AI assistants |

### Notes

- **Note:** A deployment flow, not the packs' source → app → destination strip: Deploy → Built in the customer's tenancy → Use (owner, 2026-12-10).
- **Source:** pawel-deck slides 3-4

## Oracle products

| Id | Name | Role | Why | Source |
|---|---|---|---|---|
| oci | Oracle Cloud Infrastructure | required | The customer's own tenancy: OCI Resource Manager runs the stack; OCI Identity and Access Management holds the compartment, team group and policies; OCI Vault holds the database password; a budget sends the alert | pawel-deck slide 4 |
| oracle-ai-data-platform | Oracle AI Data Platform | required | The platform the accelerator builds and sets up | pawel-deck slide 3 |
| oracle-autonomous-ai-lakehouse | Oracle Autonomous AI Lakehouse | required | The database it builds and connects to the Workbench: business data, vector search, low-code apps | pawel-deck slides 3-4 |
| oci-generative-ai | OCI Generative AI | optional | Chat and embedding models the team reaches through the platform; nothing to deploy | pawel-deck slides 3-4 |
| oci-object-storage | OCI Object Storage | optional | Landing bucket for files from outside, on or off in the form | pawel-deck slide 4 |

## Metrics

- **Kpis note:** One set, from the accelerator author's deck (slide 2): two time measures and the demo turnaround, all for the engineering team. Time to a ready platform is the engineer's part (about 15 minutes, estimate) followed by the unattended run (about 40 minutes, measured): under an hour, as the author says (slide 1 notes). '0 manual console steps after the run' stays a capability, not a metric.

### Time to a ready platform

- **Kind:** business
- **Signed off by:** Head of data platform
- **Formula:** Time from the tenancy check to a ready Workbench (the engineer's part, then the unattended run), against the same scope built by hand
- **Baseline:** 6–8 hours by hand in the OCI console and the Workbench (SoftServe estimate)
- **Figure:** 1 hour
- **Figure prefix:** under
- **Figure status:** modeled
- **Direction:** down
- **Label:** Time to a ready platform, from 6–8 hours by hand (estimate)
- **Chip:** Time to a ready platform ↓
- **Caveat:** About 15 minutes hands-on (estimate), then one run of about 40 minutes, measured in SoftServe test deployments, December 2026; the by-hand time is SoftServe's estimate.
- **Attribution:**
  - **Named when allowed:** SoftServe test deployments, December 2026
  - **Otherwise:** SoftServe test deployments, December 2026
- **Source:** pawel-deck slide 2 and notes

### Engineer's hands-on time per environment

- **Kind:** business
- **Signed off by:** SoftServe delivery manager
- **Formula:** An engineer's working time per environment: the check, the form and the start, against building it by hand
- **Baseline:** About a working day by hand (SoftServe estimate)
- **Figure:** 15 min
- **Figure prefix:** about
- **Figure status:** modeled
- **Direction:** down
- **Label:** Engineer's hands-on time, from about a working day (estimate)
- **Chip:** Hands-on time ↓
- **Caveat:** SoftServe estimate; it comes before the run, which is unattended.
- **Note:** About 95% less effort per environment (slide 2).
- **Attribution:**
  - **Named when allowed:** SoftServe estimate
  - **Otherwise:** SoftServe estimate
- **Source:** pawel-deck slide 2 and notes

### From request to a live demo in the customer's tenancy

- **Kind:** business
- **Signed off by:** Oracle or SoftServe seller
- **Formula:** Working days from the customer's request to a demo on their own tenancy
- **Baseline:** No timed baseline
- **Figure:** 1 day
- **Figure status:** target
- **Direction:** down
- **Label:** From request to a live demo in the customer's tenancy (planned)
- **Chip:** Time to a live demo ↓
- **Caveat:** Planned: deploy in the morning, load sample data, walk the customer through it in the afternoon.
- **Attribution:**
  - **Named when allowed:** SoftServe plan
  - **Otherwise:** SoftServe plan
- **Source:** pawel-deck slide 2 notes; pawel-note

## Open questions

### pricing

- **Question:** Is the accelerator priced on its own, or only inside SoftServe's AI Data Platform work?
- **Why:** No price or tier is on record.
- **Blocks:** `'Any price or package table on the deck, the one-pager or the site.'`

### by-hand-baseline

- **Question:** The 6–8 hours by hand is SoftServe's estimate, not a timed run.
- **Why:** Only the accelerator's own run time was measured.
- **Blocks:** `Printing the comparison as measured.`

### first-demo

- **Question:** The one-day demo is planned, not yet run with a customer.
- **Why:** The first live demo on it is scheduled, not done.
- **Blocks:** `Printing the one-day turnaround as proven.`

### regions

- **Question:** In which OCI regions has the run been tested?
- **Why:** The deck says any tenancy and region; the test runs used a default region.
- **Blocks:** `Claiming every region where the platform is offered.`

### private-networking

- **Question:** When does private networking come?
- **Why:** It is the next version, with no date.
- **Blocks:** `Offering the accelerator where private endpoints are required on day one.`

## Settings

### Clearance

| Channel | Customer may be named |
|---|---|
| Internal | no |
| Partner print | no |
| Customer site | no |
| Demo | no |

- **Anonymized descriptor:** No customer: the figures come from SoftServe's own test deployments
- **Internal-only facts:** the team's internal name and its repository's name; the test tenancy; the partner call where the first live demo is planned
- **Approvals:** `No customer in this pack; nothing to clear.`
- **Source:** user:2026-12-10

### Build

- **Artifacts:** feature-list; deck; one-pager; listing; demo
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
  - **Note:** Pack owner. The accelerator's author and the site's product lead: Pawel Domal, Associate Cloud Architect (lead user:2026-12-10; title from the SoftServe directory).
- **Source:** naming-and-clearance §3; user:2026-12-10

### Provenance

- **Inputs:**
  - **Id:** pawel-deck
    - **Path:** Projects/Oracle/Packs/AIDP accelerator/AIDP-Accelerator-overview v.1.0.pptx
    - **Kind:** deck
    - **Read:** `'2026-12-10'`
    - **Note:** the accelerator author's overview, December 2026: four slides with speaker notes and two architecture pictures
    - **Supplies:** `'scope, numbers, architecture, guardrails, day-2 scripts'`
  - **Id:** pawel-note
    - **Path:** Teams post by the accelerator's author, 2026-12-09, pasted by the owner
    - **Kind:** call-note
    - **Read:** `'2026-12-10'`
    - **Note:** the release note: what it builds, what it needs, how the team will use it
    - **Supplies:** `'the two uses (Oracle campaigns, client work), the prerequisite (a working OCI tenancy), the generated handover'`
- **Research brief:** research-brief.md

## Other fields

```yaml
accelerator:
  kind: technical accelerator
  why_different: 'A deployment accelerator, not a business application (owner''s brief, 2026-12-10): written
    for the engineering team, no industries, no customer case, no priced tiers, a deployment picture instead
    of the data-flow strip, a short deck.'
  industries_note: The same stack for every customer, so no industries are listed.
  proof_note: No customer case yet; nothing is printed as proven.
  pricing_note: Not priced on its own; it comes inside SoftServe's AI Data Platform work (owner to confirm).
  manual_steps_claim: '0 manual console steps after the run starts: access, database and notebooks set
    up by the run.'
  ways_we_use_it:
  - name: A live demo in the customer's tenancy
    when: 1 day, planned
    text: SoftServe builds the platform in the morning, loads sample data and walks the customer through
      the Workbench in the afternoon.
  - name: The first environment of a project
    text: A proof of value or a project starts on an environment that is already isolated, with secrets
      in a vault and a budget alert from day one, and grows into the project without a rebuild.
  prerequisites:
  - An OCI tenancy subscribed to the region where the platform will run
  - Administrator rights for the engineer who runs it
  - Quotas for the database and the platform, checked before the run
  handed_over:
  - 'Handover: links, IDs and next steps from the run, and a document for the team generated from them'
  - 'Smoke test: run as a team member, it proves the team''s rights'
  - 'Day-2 scripts: start and stop the cluster and the database, list what exists, tear down everything
    the run created'
  not_included:
  - 'Loading data and building pipelines, dashboards or agents: the project''s work'
  - 'Connecting source systems such as ERP or HR: project work; files can land in the bucket'
  for_oracle_teams:
  - label: A demo within a day
    text: planned, live in the customer's own tenancy.
  - label: Ready for campaigns
    text: the same run for every account an AI Data Platform campaign targets.
  - label: A governed start
    text: an isolated environment with secrets in a vault and a budget alert, which the project keeps.
  cta: See it build a ready AI Data Platform in under an hour
  cover_audience: Engineering leads who need Oracle AI Data Platform running for a demo or a project.
  deploy_diagram:
    note: 'One model for the deck, the one-pager and the site: Deploy → Built in the customer''s tenancy
      → Use, after the author''s high-level picture (slide 3).'
    deploy:
      title: Deploy
      who: A SoftServe engineer, about 15 minutes hands-on
      steps:
      - name: Check the tenancy
        sub: read-only GO or NO-GO
      - name: Fill in one form
        sub: project name, region, team, budget
      - name: Start one run
        sub: about 40 minutes, unattended
        strong: true
    built:
      title: Built in the customer's own OCI tenancy
      sub: one isolated compartment
      platform:
        name: Oracle AI Data Platform
        sub: one workbench for data engineering, analytics and AI
        ready: 'Ready on delivery: team role · database catalog · notebook cluster that stops when idle'
      services:
      - name: Oracle Autonomous AI Lakehouse
        sub: business data, vector search, low-code apps
      - name: OCI Generative AI
        sub: chat and embedding models
      - name: OCI Object Storage
        sub: landing bucket for files from outside
        optional: true
      guardrails_title: Built-in guardrails
      guardrails:
      - name: Team access
        sub: limited to one compartment
      - name: Secrets in a vault
        sub: no passwords in code or logs
      - name: Budget alert
        sub: spend watched from day one
      - name: Auto-stop
        sub: idle notebooks; optional database schedule
      - name: Clean exit
        sub: tagged resources, scripted teardown
    use:
      title: Use
      team:
        name: Project team
        sub: data engineers, analysts, AI developers
      outcome:
        name: Starts building on day one
        sub: pipelines, dashboards, AI assistants
      outside:
        name: Source systems
        sub: 'ERP, HR, files: connected by the project'
        arrow: data in
        to: OCI Object Storage
  deck_slides:
  - Cover
  - The problem and what changes
  - Time to a ready platform
  - What it builds
  - How SoftServe uses it
  source: pawel-deck slides 2-4; pawel-note; user:2026-12-10
workflow.steps:
- n: '1'
  name: Check the tenancy
  actor: engineer
  description: 'A read-only check in OCI Cloud Shell answers GO or NO-GO: home region, administrator rights,
    database and platform quotas, name clashes.'
  failure_path: A NO-GO stops before anything is built.
  source: pawel-deck slide 4
- n: '2'
  name: Fill in one form
  actor: engineer
  description: Region, names, the team and its members, budget and sizes in one OCI Resource Manager form;
    sizes start at the smallest.
  source: pawel-deck slides 3-4
- n: '3'
  name: Build the platform
  actor: system
  description: One run creates the compartment, the team group and its policies, the budget alert, the
    vault and the database password, the Autonomous AI Lakehouse, an optional landing bucket, Generative
    AI access and the AI Data Platform with its workspace.
  failure_path: Any error fails the run, so a half-built setup never passes as ready.
  source: pawel-deck slides 3-4
- n: '4'
  name: Set up the Workbench
  actor: system
  description: 'Inside the same run: the team''s administrator role, the database connected as a catalog
    and a Spark notebook cluster that stops after 15 idle minutes.'
  source: pawel-deck slides 3-4
- n: '5'
  name: Hand over
  actor: engineer
  description: Links, IDs and next steps come back as run outputs; a handover for the team is generated
    from them, and a smoke test run as a team member proves the team's rights.
  source: pawel-deck slide 4; pawel-note
- n: '6'
  name: Run and exit
  actor: team
  description: Scripts start and stop the cluster and the database and list what exists; one teardown
    removes everything the run created, including what the platform creates itself.
  source: pawel-deck slide 4
```
