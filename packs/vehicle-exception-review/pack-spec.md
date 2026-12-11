---
slug: vehicle-exception-review
status: confirmed
spec_version: 1
generated_with: { roadmap_version: '2026-09-22', catalog_version: '2026-10-01' }
roadmap_item_id: near-miss-detection
roadmap_block: Video & image intelligence
---

# Vehicle exception review

- **Site:** Vehicle exception review
- **Internal slide:** Vehicle exception review App
- **External:** Vehicle exception review
- **External subheading:** Accelerator App by SoftServe
- **Note:** Decided 10 Dec 2026 on Alex's instruction ("Evaluate objectively, and decide"). It borrows the loss-prevention term for video matched to till data ("exception-based reporting") and the fleet term "fuel card exception reports". The asset-neutral "Service exception review" was checked and not needed: the fit checks kept the pack to vehicles. No clash with a registered name found, by web search only; a register search is still open.
- **Source:** .scratch/research/name-check-2.md; .scratch/research/name-check-3.md
- **Roadmap note:** Not one to one. No roadmap item links camera events to the records a vehicle visit should produce, so it points at the closest: near-miss-detection, the live camera-alert item. A new item, camera-to-record alerts for vehicle visits, under Video & image intelligence, is proposed to the roadmap owner (see the open questions).
- **Eyebrow:** Oracle AI & Data Solutions
- **Source of the name:** user:2026-12-10

## One-liner

- **Full:** Site operators lose less money to drive-offs, misused cards and disputed charges: every vehicle visit to a pump, charger, wash or truck yard is checked against its records, and staff review only the exceptions, with the evidence.
- **Short:** Less revenue written off: staff review only the visits that don't match a payment, card or booking.
- **Banned words checked:** yes
- **Note:** Value first (less money lost) for a named role (site operators) and object of work (vehicle visits); the how is what staff now do. "Drive-offs" stays as the word fuel buyers search; pump, charger, wash and truck yard carry the breadth.
- **Source:** user:2026-12-10

## Problem and solution

### Problem

Managers of fuel stations, charging hubs, car washes and truck yards can't check each visit against its payment, card or booking, so unpaid visits and disputed charges are written off.

### Solution

Staff review one short list of the unmatched visits, each with its camera frames, and settle each before anyone is charged, so less revenue is written off and disputes close on evidence.

- **Problem points:**
  - **Drive-offs:** a car leaves the pump or charger without paying
  - **Misused cards and memberships:** used for a vehicle they don't cover
  - **Charges without proof:** fees and damage claims argued without images
- **Today:** Staff catch an unpaid visit or a misused card only if they see it happen, or when the day's takings don't add up; each case is pieced together by hand from the camera recorder and the till, and disputed charges are settled on someone's word.
- **Tomorrow:** Each vehicle is recognised on arrival and its visit is checked against the payment, card or booking it should have produced; only the exceptions reach staff, each with its frames and records, and a person decides before anyone is charged. Operations see losses, repeat offenders and false alerts per site.
- **Reframe:** Review the exceptions, not the cameras
- **Reframe question:** What if staff saw only the visits that don't add up?
- **Note:** Decided 10 Dec 2026 on Alex's instruction to widen to any serviced asset unless a solid argument says it does not fit, then decide. Fit checks: truck yards at distribution centres and 3PL sites fit (a gate visit checked against its dock appointment); aircraft stands, rental returns and service bays, and port or rail terminal gates do not (turnkey products already serve them, or the exception is new damage, which needs damage detection). "Booking" covers dock appointments at yards.
- **Source:** user:2026-12-10

## Who buys it

Operations and loss-prevention leads where every vehicle visit should be paid or booked

- **Buyer roles:** Head of loss prevention; Director of site or retail operations; Director of fleet services; Director of distribution or yard operations
- **Buyer by industry:**
  - **Fuel stations:** Head of loss prevention or of retail operations
  - **Truck stops:** Director of fuel and fleet services
  - **EV charging hubs:** Head of charging network operations
  - **Car washes:** Director of operations or of memberships
  - **Truck yards:** Director of distribution or yard operations
- **Qualifying signals:**
  - A network of sites with cameras over the pumps, bays, lanes or gates
  - A record per vehicle visit that can be exported: pump, charger or wash session, fleet card, membership or dock appointment
  - Losses or disputed charges that staff find by hand today
  - A site-software provider that will share its session and payment data
  - Drivers who pay after fuelling, by fleet card or by membership, or trucks that book dock appointments
- **Disqualifiers:**
  - Prepay-only sites with no cards or memberships to misuse: little left to catch
  - No cameras over the lanes and no budget to add them
  - Port and rail terminal gates: installed reading portals already check every truck against its booking
  - Rental returns and service bays: the exception there is new damage, which needs damage detection this pack does not have
- **Dual-buyer rule:** The network buys; its site-software provider opens the session and payment data, so both agree before the proof of value.
- **Why both:** The records each visit is checked against sit in the provider's software, and the pack works beside that software rather than replacing it.
- **Note:** Route picked by Alex on 10 Dec 2026: networks, through their site-software provider. At truck yards that provider is the yard, warehouse or transport software, Oracle's included.
- **Source:** user:2026-12-10

## Industries

### Fuel stations

- **Site label:** Fuel stations
- **Framing:**
  - **Problem:** Station managers learn of a drive-off only when staff notice and report it, and the fuel is written off.
  - **Solution:** Each car is tied to its pump session and its payment; staff review only the cars with no matching payment, with the frames, so fewer litres are written off.
  - **Entities:** cars, pump sessions, till payments, fleet cards
- **Status:** plausible
- **What matters here:** Cars that leave unpaid told apart from drivers who could not pay; prepaid amounts checked against fuel dispensed; copied plates checked by a person.
- **How the entities differ:** The pump session (pump and litres) is checked against the till sale, or against the amount prepaid; losses are reported by staff today.
- **Note:** Standing rests on a working demo on scripted data; nothing is delivered. In the US, prepay has cut drive-offs, so US sales lead with the other four site types.
- **Source:** research-brief: The industries; .scratch/research/industries.md; user:2026-12-10
- **Icon:**
  - **File:** visuals/vertical-0-gas-station-ink.png
  - **Name:** gas-station
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/gas-station
  - **File, white:** visuals/vertical-0-gas-station-white.png

### EV charging hubs

- **Site label:** EV charging hubs
- **Framing:**
  - **Problem:** Charging-hub operators lose charger time to cars left in the bay after charging and to petrol cars parked at chargers, and idle fees go unbilled without proof.
  - **Solution:** Each car is tied to its charging session, idle minutes are billed with the frames, and blocked bays are flagged, so each charger serves more sessions.
  - **Entities:** cars, chargers, charging sessions, app or card tokens
- **Status:** roadmap
- **What matters here:** A petrol car in the bay; a car left after charging; a charging card used on another car.
- **How the entities differ:** The session is the charge (kilowatt-hours and idle minutes), paid by an app or card token rather than at a till.
- **Source:** research-brief: The industries; .scratch/research/industries.md
- **Icon:**
  - **File:** visuals/vertical-2-charging-pile-ink.png
  - **Name:** charging-pile
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/charging-pile
  - **File, white:** visuals/vertical-2-charging-pile-white.png

### Car washes

- **Site label:** Car washes
- **Framing:**
  - **Problem:** Car-wash operators sell unlimited-wash plans tied to one plate, and can't see when one plan washes several cars or a damage claim arrives with no frames.
  - **Solution:** Each plate is checked against its plan at the gate, with entry and exit frames kept, so plan sharing stops and damage claims settle on evidence.
  - **Entities:** cars, wash tunnels, wash plans, wash sales
- **Status:** roadmap
- **What matters here:** A plate not on the wash membership; a second car following through the gate; frames kept for damage claims.
- **How the entities differ:** Most revenue comes from memberships, so the record is the plan tied to a plate, checked at the gate.
- **Source:** research-brief: The industries; .scratch/research/industries.md
- **Icon:**
  - **File:** visuals/vertical-3-droplets-ink.png
  - **Name:** droplets
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/droplets
  - **File, white:** visuals/vertical-3-droplets-white.png

### Truck yards

- **Site label:** Truck yards
- **Framing:**
  - **Problem:** Yard managers at distribution centres pay carriers' waiting-time bills and damage claims they can't contest, because gate times and trailer condition live in a clerk's notes.
  - **Solution:** Each truck is read at the gate and checked against its dock appointment, with timestamped frames from gate to dock, so waiting-time bills and damage claims are settled on evidence.
  - **Entities:** trucks, trailers, gate visits, dock appointments
- **Status:** roadmap
- **What matters here:** A truck with no appointment or the wrong trailer; waiting time the carrier bills once the free hours pass; frames at trailer hand-over.
- **How the entities differ:** The record is a dock appointment (a booked slot at a loading dock) in the yard or warehouse software, Oracle's included; the money is waiting-time and damage bills between companies.
- **Note:** Fit check of 10 Dec 2026: fits with changes. 3PL means third-party logistics providers, who run warehouses for other companies. Port and rail terminal gates are out: installed reading portals already make the check. Damage and seal detection stay out of the proof: no ready-made models.
- **Source:** research-brief: How far the pack stretches; .scratch/research/asset-logistics.md
- **Icon:**
  - **File:** visuals/vertical-4-building-warehouse-ink.png
  - **Name:** building-warehouse
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/building-warehouse
  - **File, white:** visuals/vertical-4-building-warehouse-white.png

### Truck stops

- **Site label:** Truck stops
- **Framing:**
  - **Problem:** Truck-stop fuel desks approve a fleet card before the pump starts, but can't see whether the truck that fuels is the one the card was issued to.
  - **Solution:** Each truck is tied to its fleet card and the fuel dispensed, so card misuse surfaces early and fleets get a record for their audit.
  - **Entities:** trucks and trailers, diesel lane sessions, fleet cards
- **Status:** roadmap
- **What matters here:** The truck against its card; the fuel dispensed against the sale; a record the fleet can audit.
- **How the entities differ:** Tractor and trailer are read together, and the fleet card is approved before fuelling, so the check is the truck, not the payment.
- **Source:** research-brief: The industries; .scratch/research/industries.md
- **Icon:**
  - **File:** visuals/vertical-1-truck-ink.png
  - **Name:** truck
  - **Source:** Tabler Icons
  - **Creator:** Tabler Icons
  - **Licence:** MIT
  - **Source URL:** https://tabler.io/icons/icon/truck
  - **File, white:** visuals/vertical-1-truck-white.png

### Held out

- **Note:** They fit, but parking operators already sell the plate-to-payment match, so the pack's case there is only the check before a charge. Named as also fitting.
- **Candidates:** Pay-on-exit car parks

### Rejected

| Name | Reason |
|---|---|
| Aircraft at the stand | Turnaround camera products already serve airports, one on NVIDIA's own edge devices; no ready-made model sees ground vehicles or hose connections; ground power and air are metered at the equipment. |
| Rental returns and service bays | The exception is new damage, not a missing record: charging for it needs damage detection no ready-made model provides, and drive-through scanners already sell it to rental firms. |
| Port and rail terminal gates | Installed reading portals tied to the terminal's own software already check each truck against its booking, and late fees are income for the terminal that owns the cameras. |
| Shop self-checkout | Items, not vehicles: a different pack. |

## Capabilities

### Seeing the site

- **Stage:** Recognize
- **Customization in this area:**
  - Camera zones mapped per site
  - A plate reader trained for each new country
  - The watch list's rules per network
  - Vehicle types trained per network

| Category | Feature | Status | From tier | Customization | Specificity | Note | Source |
|---|---|---|---|---|---|---|---|
| Vehicles and plates | Detect and track each vehicle, entry to exit | roadmap | pov | Reusable; camera zones set per site | (none) |  | console-demo; .scratch/research/specificity.md (A1, A3, A4) |
| Vehicles and plates | Read number plates in each country's format | roadmap | pov | Built per engagement: the plate reader trained for each new country | (none) | Each new country's plates need a reader trained on a labelled set. | console-demo; .scratch/research/specificity.md (A2) |
| Vehicles and plates | Keep full video on site; send only events | roadmap | pov | Reusable; the site device sized to its camera count | engine |  | architecture; explainer-video; .scratch/research/specificity.md (A5, A6) |
| Watch list | Alert staff when a watch-listed plate arrives | roadmap | pov | Reusable; the list's rules set per network | (none) |  | research-brief: What the other vendors ship |

### Visits and records

- **Stage:** Match
- **Customization in this area:**
  - A connector per site controller, till or yard system
  - The payment window and matching rules per site
  - Currency, units and language per country

| Category | Feature | Status | From tier | Customization | Specificity | Note | Source |
|---|---|---|---|---|---|---|---|
| Site records | Tie each vehicle to its service session | roadmap | pov | Reusable; a zone per pump, charger, bay or gate | (none) |  | console-demo; .scratch/research/specificity.md (B1) |
| Site records | Take in sessions, payments, cards and appointments | roadmap | pov | Built per engagement: a connector per site controller, till or yard system | (none) | File exports in the proof of value; live connectors in the Integration package. | .scratch/research/specificity.md (B2, B3) |
| Matching | Match each visit to its payment or record | roadmap | pov | Built per engagement: the matching rules per site | use_case |  | console-demo; explainer-video; .scratch/research/specificity.md (B4, B5, B6) |
| Matching | Know each session's payment mode | roadmap | pov | Reusable; the modes set per network | (none) |  | research-brief: What happens when things go wrong |

### Exceptions and review

- **Stage:** Review
- **Customization in this area:**
  - Alert thresholds per site
  - Escalation roles and the alert channel per network

| Category | Feature | Status | From tier | Customization | Specificity | Source |
|---|---|---|---|---|---|---|
| Alerts | Flag a visit with no matching record | partial | pov | Reusable | use_case | console-demo; .scratch/research/specificity.md (D1, D4) |
| Alerts | Clear an alert when a late payment arrives | partial | pov | Reusable | (none) | console-demo; .scratch/research/specificity.md (D2, D3) |
| Alerts | Measure and tune false alerts per site | roadmap | pov | Reusable; thresholds set per site | (none) | request-form; .scratch/research/specificity.md (D5) |
| Review | Review an alert with frames and payment re-check | partial | pov | Reusable; payment status comes through the site connector | (none) | console-demo; .scratch/research/specificity.md (E1, E2, E3) |
| Review | Record the outcome, unable-to-pay cases kept separate | partial | pov | Reusable; outcome codes set per network | (none) | console-demo; research-brief: What the other vendors ship |
| Review | Escalate to a manager or loss prevention | partial | pov | Reusable; roles set per network | (none) | console-demo; request-form; .scratch/research/specificity.md (E5, E9) |
| Review | Push alerts to staff devices and the till | roadmap | integration | Built per engagement: the site's alert channel | (none) | architecture; .scratch/research/specificity.md (E7) |

### Safety alerts

- **Stage:** Review
- **Customization in this area:**
  - The response steps for each incident type
  - A detection model per hazard

| Category | Feature | Status | From tier | Customization | Specificity | Note | Source |
|---|---|---|---|---|---|---|---|
| Site safety | Flag a blocked pump, charger or bay | roadmap | pov | Reusable; the waiting limit set per site | (none) |  | console-demo; .scratch/research/specificity.md (F3, F4) |
| Site safety | Flag a spill or smoke for staff | roadmap | integration | Built per engagement: a detection model per hazard | (none) | Needs a detection model per hazard; not a certified fire or spill detector. | console-demo; .scratch/research/specificity.md (F1, F2) |

### Evidence and recovery

- **Stage:** Recover
- **Customization in this area:**
  - Which events keep frames, and for how long
  - The recovery route per country

| Category | Feature | Status | From tier | Customization | Specificity | Source |
|---|---|---|---|---|---|---|
| Evidence | Keep each visit's frames, timeline and history | partial | pov | Reusable; which events keep frames set per site | (none) | console-demo; .scratch/research/specificity.md (C1, C2, C3, C4) |
| Evidence | Export an evidence pack per case | roadmap | pov | Reusable; the pack's contents set per country | (none) | research-brief: What the other vendors ship |
| Debt recovery | Hand escalated cases to the debt-recovery partner | roadmap | integration | Built per engagement: the route per country | (none) | .scratch/research/specificity.md (E8); research-brief: What the other vendors ship |

### Network view and model upkeep

- **Stage:** Learn
- **Customization in this area:**
  - The data region
  - Plate-data retention per country
  - How often models are retrained and released

| Category | Feature | Status | From tier | Customization | Specificity | Oracle product | Source |
|---|---|---|---|---|---|---|---|
| Network view | See losses, repeat offenders and false alerts | roadmap | integration | Reusable; views set per network | (none) | oracle-analytics-cloud | .scratch/research/specificity.md (G3); research-brief: What the other vendors ship |
| Network view | Bring every site's events and outcomes together | roadmap | pov | Built per engagement: each network's sources mapped | (none) | oracle-autonomous-ai-lakehouse | architecture; .scratch/research/specificity.md (G1, G6) |
| Model upkeep | Retrain models on the network's own outcomes | roadmap | integration | Reusable; labelling rules set per network | (none) | oci-data-science | architecture; .scratch/research/specificity.md (H1, H2, H3) |
| Model upkeep | Version models; stamp each alert's model | roadmap | integration | Reusable; acceptance thresholds set per network | (none) | oci-data-science | architecture; request-form; .scratch/research/specificity.md (H4, H5, H8) |
| Model upkeep | Release models in stages; watch for drift | roadmap | integration | Built per engagement: packaging and release for the site devices | engine |  | architecture; .scratch/research/specificity.md (H6, H7, H9) |
| Privacy | Keep plate data under each country's rules | roadmap | pov | Reusable; retention and redaction set per country | (none) |  | .scratch/research/specificity.md (G7, G8); research-brief: What happens when things go wrong |

## Workflow

### Inputs

#### Site device and cameras

- **Detail:** the cameras over the pumps, chargers, wash gates or yard gates, and the edge device that reads them
- **Data:** vehicle events and selected frames
- **Tier:** live from the proof of value

#### Tills, site controllers and booking systems

- **Detail:** the pump, charger, wash or gate controller; the till, payment app and fleet-card processor; the yard or warehouse software, from Oracle Fusion Cloud Supply Chain and Manufacturing (SCM) or another vendor; the network's watch list
- **Data:** sessions, payments, cards, bookings and flagged plates
- **Tier:** file exports in the proof of value; live connectors in the Integration package

### 1. Recognize the vehicle and check the watch list

- **Actor:** ai
- **Human in the loop:** yes
- **Covers:** vehicle detection, plate reading, tracking from entry to exit, the watch-list check
- **Description:** The site device spots each vehicle at the entrance, reads its plate and follows it to the pump, charger, wash bay or dock and out. A plate on the watch list alerts staff on arrival, and they serve or ask for payment first.
- **If it fails:** Unreadable or cloned plate: a person checks; registry lookup in Integration.
- **Vertical differences:**
  - **Truck stops:** the tractor's plate and the trailer's number are read together
  - **Truck yards:** the trailer number is read beside the tractor's plate
- **Source:** console-demo; explainer-video; research-brief: The workflow, generalized; research-brief: What the other vendors ship

### 2. Tie the vehicle to its service session

- **Actor:** system
- **Human in the loop:** no
- **Covers:** binding the vehicle to its pump, charger, wash or gate session; start, stop and quantity; frames saved at each event
- **Description:** Each vehicle is tied to the session it used: the pump and the litres, the charger and the kilowatt-hours, the wash, or the gate visit and its dock. The frames saved at each event become the visit record.
- **If it fails:** Pump change re-tied; camera outage flagged; no vehicle seen: not covered.
- **Vertical differences:**
  - **EV charging hubs:** idle minutes after the charge ends count as part of the session
  - **Truck yards:** the visit runs from gate-in to gate-out, through a dock
  - **Car washes:** a second car following through the wash gate on one session
- **Source:** console-demo; explainer-video; research-brief: What happens when things go wrong

### 3. Check the visit against its records

- **Actor:** system
- **Human in the loop:** no
- **Covers:** matching by service point, amount and time; each session's payment mode; the payment window per site
- **Description:** The visit is checked against the record it should have produced: the till payment, the fleet card, the wash plan or the dock appointment, within the site's payment window and knowing each session's payment mode.
- **If it fails:** Late or wrong-pump payment re-checked; split or account payments in Integration.
- **Vertical differences:**
  - **Fuel stations:** prepaid amount against fuel dispensed
  - **Truck stops:** the truck the fleet card was issued to against the truck that fuelled
  - **Car washes:** the plate against its wash plan
  - **Truck yards:** the truck against its dock appointment and the free waiting time
  - **EV charging hubs:** the charging session against the card or app account that started it
- **Source:** console-demo; research-brief: The industries; research-brief: What happens when things go wrong

### 4. Flag and classify the exception

- **Actor:** ai
- **Human in the loop:** no
- **Covers:** an alert with its kind of exception; clearing when a late payment arrives; false-alert measurement; blocked bays, and spills and smoke where a model is trained
- **Description:** A visit that doesn't match becomes an alert with its frames, its session and the kind of exception, or clears on its own when a late payment arrives. A vehicle blocking a pump, charger or bay joins the same queue; spills and smoke join once a model per hazard is trained, and none of it is a certified safety system.
- **If it fails:** Too many false alerts: measured and tuned per site.
- **Source:** console-demo; request-form; research-brief: What happens when things go wrong

### 5. Review and decide

- **Actor:** human
- **Human in the loop:** yes
- **Role:** Staff member
- **Covers:** the review screen, the payment re-check, the outcome, escalation by role
- **Description:** The operator opens the alert, re-checks the latest payment and records the outcome: paid late, unable to pay, drive-off or dismissed. Nothing is charged or reported until a person decides; a case goes to a manager or the loss-prevention team when it needs one.
- **If it fails:** Alert left unreviewed: review deadlines in the Integration package.
- **Source:** console-demo; request-form; research-brief: What the other vendors ship

### 6. Recover and settle disputes

- **Actor:** human
- **Human in the loop:** no
- **Covers:** the evidence pack, the hand-off to the debt-recovery partner, disputes over idle fees, damage and waiting time
- **Description:** The manager decides to pursue or write off a case; to pursue, they send an evidence pack (frames, timeline and records) to the network's debt-recovery partner or the police, or use it to settle a disputed idle fee, damage claim or waiting-time bill.
- **If it fails:** Debt collection itself: not covered, handed to the network's partner.
- **Source:** research-brief: What the other vendors ship; research-brief: The industries
- **Role:** Manager

### 7. Learn across the network

- **Actor:** system
- **Human in the loop:** no
- **Covers:** losses, repeat offenders and false alerts per site; retraining on outcomes; model versions; release to the site devices
- **Description:** Every site's events, frames and outcomes land in one store. Operations see losses, repeat offenders and false alerts per site; the outcomes become labels to retrain the vehicle and plate models, and the data team approves each model before it reaches the site devices.
- **If it fails:** A bad model release: staged release and rollback, Integration package.
- **Source:** architecture; research-brief: The workflow, generalized

### Outputs

| System | Detail | Data | Tier |
|---|---|---|---|
| Review screen, staff devices and the till | a back-office PC or tablet; staff phones and the till | alerts with their frames and records | review screen from the proof of value; staff devices and the till in the Integration package |
| Debt-recovery partner or police | and the other party in a dispute | evidence pack sent for each case pursued | from the proof of value |
| Oracle Analytics | where the network already reports in it (optional) | losses, repeat offenders and false alerts per site | Integration package |
| Site device and cameras | the edge device at each site | approved vehicle and plate models | installed by hand in the proof of value; staged release in the Integration package |

### Notes

- **Integration by tier:**
  - **PoV:** Sessions, payments, cards and dock appointments come in as file exports; the site device reads one pilot site's cameras live; outcomes and evidence packs go out as files. Nothing writes into the site's systems. Plate retention, redaction and an access log are set before cameras go live.
  - **Integration:** Live connectors to the site controllers, tills and yard or warehouse software; alerts pushed to staff devices and the till; the network view; retraining and staged model release.
  - **Scaling:** More countries and site types: a plate reader per country, rules per region, telemetry on alerts and losses.
- **Grouping note:** Seven steps at the buyer's checkpoints. Saving frames and closing the visit live inside steps 2 and 5; the safety side lane (blocked bays, and spills and smoke where a model is trained) joins step 4's queue rather than taking a step of its own.
- **Source:** research-brief: The workflow, generalized; console-demo; explainer-video; user:2026-12-10

## Architecture

### Inputs

#### Site device and cameras

- **Detail:** the cameras over the pumps, chargers, wash gates or yard gates, and the edge device that reads them
- **Data:** vehicle events and selected frames
- **Tier:** live from the proof of value

#### Tills, site controllers and booking systems

- **Detail:** the pump, charger, wash or gate controller; the till, payment app and fleet-card processor; the yard or warehouse software, from Oracle Fusion Cloud Supply Chain and Manufacturing (SCM) or another vendor; the network's watch list
- **Data:** sessions, payments, cards, bookings and flagged plates
- **Tier:** file exports in the proof of value; live connectors in the Integration package

### Stack, top to bottom

#### Application

- **Name:** Vehicle exception review by SoftServe
- **Vendor:** SoftServe
- **Summary:** checks each visit against its records; flags exceptions
- **Items:** Visit matching and rules per site; Review screen and outcomes; Evidence pack; Network view
- **Label:** Reusable across networks

#### Camera analysis on site

- **Name:** NVIDIA AI Enterprise
- **Vendor:** NVIDIA
- **Catalog id:** `nvidia-ai-enterprise`
- **Summary:** runs on site devices; models trained in OCI
- **Items:** NVIDIA AI Enterprise
- **Note:** Closest catalogued product. The site device (NVIDIA Jetson), its video pipeline (DeepStream) and the toolkit that trains the vehicle and plate models (TAO) have no catalog entry; a change request was filed on 10 Dec 2026. The models are trained in OCI and run on the site device; the drawing keeps the engine in the OCI box and says so in its line.

#### Infrastructure

- **Name:** Oracle Cloud Infrastructure
- **Vendor:** Oracle
- **Catalog id:** oci-compute; oci-gpu-instances; oci-object-storage; oracle-autonomous-ai-lakehouse; oci-data-integration; oci-data-science; oci-iam; oci-vcn
- **Summary:** runs the review app, keeps every site's events and outcomes in one store, retrains and versions the models; approved models go from OCI Data Science to the site devices
- **Items:** OCI Compute; OCI GPU Instances; OCI Object Storage; Oracle Autonomous AI Lakehouse; OCI Data Science

### Outputs

| System | Detail | Data | Tier |
|---|---|---|---|
| Review screen, staff devices and the till | a back-office PC or tablet; staff phones and the till | alerts with their frames and records | review screen from the proof of value; staff devices and the till in the Integration package |
| Debt-recovery partner or police | and the other party in a dispute | evidence pack sent for each case pursued | from the proof of value |

### Notes

- **Note:** Video is read on the site device and never leaves the site; only events, selected frames and outcomes reach OCI, in the data region the customer's jurisdiction requires.
- **Platform overlap note:** OCI Vision's live video analysis detects vehicles but reads no plates and tracks no vehicle, so the site device runs NVIDIA's models. NVIDIA's own plate-reading sample runs the same three models, so the pack's claim is the visit-to-record check and the review, not plate reading.
- **Source:** architecture; research-brief: Where the pack differs from what we built; .scratch/research/vendors.md

## Oracle products

| Id | Name | Role | Why | At PoV | At Integration | At Scaling | Name note | Inferred | Source |
|---|---|---|---|---|---|---|---|---|---|
| oci | Oracle Cloud Infrastructure | required | Runs the cloud half of the pack: Compute for the review app, GPU instances to retrain the vehicle and plate models, Object Storage for frames and training sets, Data Integration to load each site's records, and identity and networking for the site devices' uploads. | One pilot site's events and frames, and one retraining run | Every site of one network | Several countries, each in its own data region, with the health of every site device reported |  |  | architecture |
| oracle-autonomous-ai-lakehouse | Oracle Autonomous AI Lakehouse | required | Holds every site's visits, alerts and outcomes beside a copy of the session and payment records; the losses, repeat offenders and false alerts per site are read from it. | The pilot site's visits, alerts and outcomes, loaded from files | Every site's records, loaded through OCI Data Integration | Each country's data in its region, plus site-device and camera health from every site |  |  | architecture |
| oci-data-science | OCI Data Science | required | Retrains the vehicle and plate models on each network's own frames and outcomes, versions them with their training data, and holds each model until the data team approves it. | One retraining run for the pilot country's plates | Retraining on outcomes; every alert stamped with its model version; staged release and drift watch | A plate model per country; model performance reported back from every site device |  |  | architecture |
| oracle-fusion-cloud-scm | Oracle Fusion Cloud Supply Chain and Manufacturing (SCM) | optional | At truck yards, its Transportation Management and Warehouse Management modules hold the dock appointments each gate visit is checked against. | An export of the pilot weeks' dock appointments | Appointments read by API; gate and dock times written back | Every distribution centre, with gate and dock times sent as each truck moves |  | yes | .scratch/research/asset-logistics.md |
| oracle-analytics-cloud | Oracle Analytics | optional | Where a network already reports in Oracle Analytics, its dashboards read losses, repeat offenders and false alerts per site from the lakehouse. | The pilot site's results, loaded from a file export of the lakehouse | Dashboards for every site, read from the lakehouse | Views per country, with site-device and camera health | Written as Oracle Analytics: the catalog marks the product name unverified. | yes | research-brief: The workflow, generalized |

## Metrics

- **Kpis note:** One set. Nothing is delivered, so every figure is '-' and prints 'results to follow'; the proof records the baseline and the first result on the pilot site's own data. The request form's pilot measures (detection precision and recall, false alerts, the vehicle-session-payment match, time to alert, staff time) became the proof's acceptance criteria or the business metric they serve.

### Revenue written off to unpaid visits and misused cards

- **Kind:** business
- **Signed off by:** Head of loss prevention
- **Formula:** Value of unpaid or unmatched visits written off per site per month, before the pack and with it
- **Baseline:** The site's own write-off log for the months before the proof
- **Figure:** -
- **Direction:** down
- **Label:** Revenue written off
- **Chip:** Revenue written off ↓
- **Source:** request-form (outcomes: lower fuel losses); user:2026-12-10

### Charges lost in disputes

- **Kind:** business
- **Signed off by:** Director of site operations
- **Formula:** Value of disputed charges (drive-off claims, idle fees, damage claims, waiting-time bills) waived or lost ÷ value disputed, per month
- **Baseline:** The site's dispute log for the months before the proof
- **Figure:** -
- **Direction:** down
- **Label:** Charges lost in disputes
- **One-pager label:** Charges lost in disputes
- **Chip:** Charges lost in disputes ↓
- **Source:** research-brief: The industries; user:2026-12-10

### Staff time per incident

- **Kind:** business
- **Signed off by:** Director of site operations
- **Formula:** Staff minutes spent per incident, from first look to recorded outcome, median, timed the same way before the pack and with it
- **Baseline:** A timed sample of cases handled today
- **Figure:** -
- **Direction:** down
- **Label:** Staff time per incident
- **One-pager label:** Staff time per incident
- **Chip:** Staff time per incident ↓
- **Source:** request-form (proposed pilot measures: staff time); user:2026-12-10

### Unpaid visits caught before staff report them

- **Kind:** leading
- **Formula:** Unpaid visits the pack flagged before any staff report ÷ all unpaid visits confirmed in the period
- **Figure:** -
- **Direction:** up
- **Note:** Leading indicator, listed after the three business metrics so it takes none of their three slots on the deck and the one-pager.
- **Source:** request-form (earlier identification of unpaid departures)

### plates read right

- **Kind:** technical
- **Formula:** Plates read correctly ÷ plates seen, on a labelled set of the pilot country's plates
- **Figure:** -
- **Direction:** up
- **Note:** Proof acceptance only.
- **Source:** request-form (detection precision and recall)

### visits matched right

- **Kind:** technical
- **Formula:** Visits tied to the right session and to the right payment or appointment ÷ visits checked, on a labelled set
- **Figure:** -
- **Direction:** up
- **Note:** Proof acceptance only.
- **Source:** request-form (correct vehicle, session and payment association)

### false alerts kept low

- **Kind:** technical
- **Formula:** Alerts dismissed as false per 1,000 visits
- **Figure:** -
- **Direction:** down
- **Note:** Proof acceptance only; the level is agreed at scoping.
- **Source:** request-form (false alerts per 1,000 fuelling sessions)

### alerts on time

- **Kind:** technical
- **Formula:** Seconds from the vehicle leaving to the alert on the review screen, median
- **Figure:** -
- **Direction:** down
- **Note:** Proof acceptance only.
- **Source:** request-form (time from departure to alert)

## Packages

- **Value for Oracle and NVIDIA:** Every station network that {customer} brings would add OCI consumption: its visits and outcomes in Oracle Autonomous AI Lakehouse, its frames in OCI Object Storage, its model retraining on OCI GPU Instances. Every station would add an NVIDIA edge device running NVIDIA's vehicle and plate models.
- **Value for the client:** {Customer} would add the check to the station software it sells. Its stations would then review only the cars with no matching payment, each with its camera frames and pump session, instead of finding the cases by hand.
- **Anchor line:** Runs on OCI: site events and outcomes in Oracle Autonomous AI Lakehouse, models retrained in OCI Data Science; video stays on site.
- **Source:** user:2026-12-10 (6-week proof of value, price to be confirmed); research-brief; build: one-pager fit, 2026-12-10
- **Legend:** ◐ pilot scope · ● included · ●● across countries

### PoV Jumpstart · S

- **Id:** pov
- **Scope:** One pilot site, on file exports.
- **Duration:** 6–6 weeks (target 6)
- **Duration label:** 6 weeks
- **Duration note:** Set by the pack owner for a pack with no delivered project; confirmed at scoping.
- **Services price:** to be defined · To be confirmed with delivery.
- **Infrastructure price per month:** to be defined · To be confirmed: one site device and a small OCI footprint for the pilot.
- **What you get:**
  - Alerts for unpaid and unmatched visits at one pilot site, each with its frames and records
  - The review screen, with drivers unable to pay kept apart from drive-offs
  - Watch-list alerts on arrival
  - An evidence pack per case
  - The plate reader trained for the pilot country's plates
  - False alerts measured and tuned
  - A readout of the business metrics on the site's own data
- **Entry gate:**
  - Camera access at one pilot site and room for one site device
  - File exports of the pilot weeks' sessions and payments, or dock appointments
  - Plate-data rules agreed with the network's data-protection officer before the cameras go live
  - A labelled set of the pilot country's plates, or labelling time planned inside the proof
  - The baselines agreed: write-offs, recovery, disputes, staff time
- **In scope:**
  - One site type at one pilot site, in a test environment; the site's cameras are read, and nothing is written to or read live from its other systems
  - File export and import only
  - Payment modes, wrong-pump payments and late payments handled
  - A camera or device outage flagged on the review screen
  - Blocked pumps, chargers and bays flagged for staff
  - Plate-data retention, redaction and an access log
  - Proof accepted when plates are read and visits tied to the right session and record at the agreed rates on a labelled set, false alerts stay under the agreed level per 1,000 visits, and alerts reach the review screen within the agreed time
- **Out of scope:**
  - Live connectors and any write into the site's systems
  - Alerts pushed to staff devices and the till
  - Split and account payments, review deadlines, registry checks
  - The network view, retraining on outcomes, staged model release and rollback
  - Events held and resent after a site goes offline
  - Holding a pump for a flagged vehicle; an offender list shared across sites; a declaration form for drivers unable to pay
  - Debt collection: handed to the network's debt-recovery partner
  - Damage detection; video as a certified fire or spill detector
- **Source:** user:2026-12-10 (length; price to be confirmed); research-brief: What happens when things go wrong; research-brief: What the other vendors ship

### Integration · M

- **Id:** integration
- **Scope:** One network of sites live in one country: connectors, staff alerts, network view and model upkeep.
- **Duration:** to be defined
- **Duration label:** To be defined
- **Duration note:** Set after the proof of value.
- **Services price:** to be defined · Priced after the proof of value.
- **Infrastructure price per month:** to be defined · Priced after the proof of value.
- **What you get:**
  - Live connectors to the site controllers, tills, payment apps and yard or warehouse software
  - Alerts pushed to staff devices and the till
  - The network view: losses, repeat offenders and false alerts per site
  - Retraining on the network's own outcomes, every model versioned and approved
  - Escalated cases handed to the debt-recovery partner
- **In scope:**
  - Live connectors to one network's site controllers, tills and yard software, at its sites in one country
  - Alerts pushed to staff devices and the till; review deadlines
  - Split and account payments; events held and resent when a site goes offline
  - A check of flagged plates against the vehicle registry, where the law allows
  - The network view; retraining on outcomes; staged model release with rollback; drift watched
  - Spills and smoke flagged for staff where a model is trained
- **Out of scope:**
  - Sites in other countries
  - Holding a pump for a flagged vehicle; an offender list shared across sites; a declaration form for drivers unable to pay
  - Debt collection
  - Damage detection; video as a certified fire or spill detector
- **Source:** research-brief: What happens when things go wrong; research-brief: What the other vendors ship

### Scaling · L

- **Id:** scaling
- **Scope:** Across countries and site types: a plate reader per country, rules and data regions per country, telemetry on alerts and losses.
- **Duration:** to be defined
- **Duration label:** To be defined
- **Duration note:** Set after the Integration package.
- **Services price:** to be defined · Priced after the proof of value.
- **Infrastructure price per month:** to be defined · Priced after the proof of value.
- **What you get:**
  - A plate reader trained for each new country
  - Rules and data regions per country
  - Telemetry on alerts, losses and model drift across the network
  - New site types on the same flow
- **Out of scope:**
  - Holding a pump for a flagged vehicle; an offender list shared across sites; a declaration form for drivers unable to pay
  - Debt collection
  - Damage detection; video as a certified fire or spill detector
- **Source:** research-brief: The workflow, generalized
- **In scope:**
  - Sites in further countries and site types
  - A plate reader trained per country; plate-data rules and data region per country
  - Roles, escalation and recovery routes per country
  - Telemetry from every site: alerts, losses, model drift, device and camera health

### How each capability area is handled per tier

| Area | Feature areas | PoV | Integration | Scaling | Level at PoV | Level at Integration | Level at Scaling |
|---|---|---|---|---|---|---|---|
| Seeing the site | `Seeing the site` | One pilot site; the pilot country's plates; watch-list alerts | Every site of one network in one country | A plate reader per country | partial | included | advanced |
| Visits and records | `Visits and records` | Sessions, payments and appointments from file exports | Live connectors; payments split across cards or billed to an account | Rules per region; new site types | partial | included | advanced |
| Exceptions and review | `Exceptions and review` | Alerts, the review screen and outcomes; false alerts tuned | Alerts pushed to staff and the till; review deadlines | Roles and escalation per region | partial | included | advanced |
| Safety alerts | `Safety alerts` | Blocked pumps, chargers and bays | Spills and smoke where a model is trained | Response steps per region | partial | included | advanced |
| Evidence and recovery | `Evidence and recovery` | An evidence pack per case | Hand-off to the debt-recovery partner | Recovery routes per country | partial | included | advanced |
| Network view and model upkeep | `Network view and model upkeep` | One store for the pilot site; one retraining run | The network view; retraining, versions, staged release | Telemetry across countries: drift, device and camera health | partial | included | advanced |

### Why it sells for the partner

- **OCI with every site:** Each site adds OCI consumption: visits in the lakehouse, frames in storage, retraining on GPU instances.
- **A door into logistics:** For Oracle Fusion Cloud Supply Chain and Manufacturing (SCM) customers with truck yards, each gate visit is checked against its dock slot in SCM, from the Integration package.
- **One provider, many networks:** A network of sites buys; its site-software provider must share the session and payment data. One set of connectors then serves every network on that software.
- **A contained start:** One pilot site on file exports for six weeks, before any live connector.

## Proof

- **Customer:** WarPol Info (WPI), a fuel-station software provider in Poland
- **Context:** {Customer} builds the back-office software that fuel-station networks run, at stations where drivers pay at the till after fuelling. The stations that run it lose fuel to cars that leave unpaid, and staff spend time finding each case and working out what happened.
- **Delivered:** The demo follows each car from the entrance to its pump and out, and matches its pump session to its till payment. A car that leaves with no matching payment within the station's payment window raises an alert, with its frames and session, and staff confirm or dismiss it on one screen before anyone is chased.
- **Divergence from the pack:** The source is a tailored demo requested by Oracle (session of 1 Dec 2026): an operator console on scripted data, a narrated explainer and a proposed OCI architecture (27 Nov 2026). Nothing runs on real data, and nothing is delivered or measured; a PoC is the proposed next step, unfunded. The demo covers pay-after-fuelling stations in one country, with the provider's back office matching payments and sending alerts. The pack generalizes to five site types and adds the watch list, the 'unable to pay' outcome, the evidence pack, false-alert tuning, the network view and retraining.
- **Divergence line:** Today: a demo on scripted data for a fuel-station software provider.
- **Source:** request-form; console-demo; explainer-video; architecture; user:2026-12-10; build: executive summary, 2026-12-10
- **Proof headline:** Every car matched to its pump session and its payment: results to follow
- **Proof story, anonymized:** Stations lose fuel to cars that leave unpaid; the solution matches each car's pump session to its till payment.

## Next steps

1. **Price the proof of value:** Services, site device and OCI use for the six weeks.
2. **Find the first network of sites:** One whose software provider agrees to share the site records.
3. **Confirm the site systems:** Pump, charger and gate controllers, tills and payment apps.
4. **Collect local plate photos:** Tagged with readings, to train and test the plate reader.

## Open questions

### pov-price

- **Question:** What does the 6-week proof of value cost, in services and infrastructure?
- **Why:** Not set yet; the pack owner sets it with delivery.
- **Blocks:** `The price on every artifact and on the site.`

### later-prices

- **Question:** What do the Integration and Scaling packages cost, and how long do they run?
- **Why:** Priced after the proof of value; no delivered project gives a basis.
- **Blocks:** `Any price or duration beyond the proof of value.`

### site-interfaces

- **Question:** Which site controllers, tills and payment apps do target networks run, and will a provider open its session and payment data?
- **Why:** The connectors are built per engagement; the source provider's interface list is the cheapest check (Dmytro Dudchenko).
- **Blocks:** `The proof's scope and the connectors' price.`

### yard-records

- **Question:** Which yard or warehouse software holds the dock appointments at target truck-yard networks, and does it export them?
- **Why:** The truck-yard row rests on a fit check, not a customer; Oracle's logistics team can name customers that run camera gates.
- **Blocks:** `A truck-yard proof of value.`

### plate-set

- **Question:** Is there a labelled set of the pilot country's plates?
- **Why:** The ready-made plate reader covers US and Chinese plates only.
- **Blocks:** `'The proof''s plan: labelling time inside the six weeks.'`

### what-exists-today

- **Question:** Which parts run on real data today, outside the scripted demo?
- **Why:** Nothing in the inputs shows a part running on real data, so no feature is marked available; every partial mark rests on the scripted demo.
- **Blocks:** `Marking any feature available.`

### site-media

- **Question:** Can the pack owner supply a brand-free cut of the explainer video, the console's source code and the licence of its photos?
- **Why:** The video and the console carry the customer's and its prospects' names, logos and plates.
- **Blocks:** `The site's video and the interactive demo.`

### nvidia-catalog

- **Question:** NVIDIA's site device, video pipeline and training toolkit (Jetson, DeepStream, TAO) have no catalog entry: one entry or three?
- **Why:** A change request was filed on 10 Dec 2026; NVIDIA AI Enterprise stands in on the architecture.
- **Blocks:** `Naming those products on the architecture.`

### roadmap-item

- **Question:** No roadmap item links camera events to the records a vehicle visit should produce: will the roadmap owner add camera-to-record alerts for vehicle visits under Video & image intelligence?
- **Why:** The closest, near-miss-detection, covers live camera alerts but not the check against records.
- **Blocks:** `The roadmap reference.`

### trademark

- **Question:** Is 'Vehicle exception review' clear on the US and UK trademark registers?
- **Why:** Web search found no clash; no register was searched.
- **Blocks:** `'Launch, not the build.'`

### integration-scope

- **Question:** Does the Integration package cover every site of one network in one country, as drafted, or one site only?
- **Why:** The package rule says one location; for a network of sites, one country reads as one location here.
- **Blocks:** `'The Integration package''s scope and, later, its price.'`

### app-hosting

- **Question:** Does the review app run on OCI Compute, as drafted, or inside the provider's own cloud, as in the demo?
- **Why:** The demo's matching and alerts ran in the provider's back office; the pack draws them on OCI.
- **Blocks:** `The architecture's infrastructure layer and the OCI consumption line.`

### watch-list

- **Question:** Is the watch list (staff alerted when a flagged plate arrives) planned for the pack?
- **Why:** Only competitors' products show it; neither the demo nor the request form has it.
- **Blocks:** `One feature on the roadmap and one step of the workflow.`

## Settings

### Clearance

| Channel | Customer may be named |
|---|---|
| Internal | yes |
| Partner print | no |
| Customer site | no |
| Demo | no |

- **Source:** user:2026-12-10
- **Anonymized descriptor:** a fuel-station software provider
- **Descriptor warning:** The country, the city or the size of its station pipeline next to 'fuel-station software provider' narrows it to one company: keep them out of every artifact that may not name the customer. The station-network brands in the source videos are its prospects and are never named anywhere.
- **Internal-only facts:**
  - the customer and its people
  - the Oracle requester of the tailored demo
  - the station-network brands in the source videos (the customer prospects)
  - the customer-reported site pipeline (450 sites in 2027, over 20,000 potential)
  - the demo session date and city
- **Forbidden strings:** WarPol; WPI; Orlen; Leclerc; Grażewicz; Hamerski
- **Approvals:** Oleksii Orlov: the customer named for our own team only; not for sellers, on the site or in the demo, 2026-12-10

### Build

- **Artifacts:** feature-list; deck; one-pager; exec-summary; listing; demo
- **Source:** user:2026-12-10
- **Audience:** partner_print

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
  - **Note:** Pack owner and the site product lead: Dmytro Dudchenko, AI Product Manager.
- **Source:** naming-and-clearance §3; user:2026-12-10

### Deck

- **Images:**
  - **Today:**
    - **File:** visuals/today-A-cctv-camera.jpg
    - **Source:** Openverse / stocksnap
    - **Creator:** Alex Knight
    - **Licence:** CC0 1.0
    - **Source URL:** https://stocksnap.io/photo/cctv-camera-1VZ50RICYR
  - **Tomorrow:**
    - **File:** visuals/tomorrow-A-tablet-in-hand.jpg
    - **Source:** Openverse / stocksnap
    - **Creator:** Marc Chouinard
    - **Licence:** CC0 1.0
    - **Source URL:** https://stocksnap.io/photo/ipad-tablet-4SGERWWL1U
- **Seller lead:** What Vehicle exception review gives a seller that a custom project does not.
- **Layers subtitle:** How Vehicle exception review is layered: from the infrastructure it runs on to the customer's own rules.
- **Source:** build: deck fit and editorial pass, 2026-12-10

### One-pager

- **Sub:** short
- **Source:** build: one-pager fit and editorial; executive summary, 2026-12-10
- **Proof caveat:** To be measured in the proof of value; today a demo on scripted data, built for a fuel-station software provider.
- **Tier scope:**
  - **Integration:** One network of sites live in one country.
  - **Scaling:** Across countries and site types.
- **Infrastructure row label:** Infrastructure, monthly by use

### Executive summary

- **Source:** build: executive summary, from the open questions on the proof-of-value price, the site systems and the plate set, and the seller point on providers; editorial pass, 2026-12-10
- **Capabilities left off:** Watch list; Site safety

### Provenance

- **Inputs:**
  - **Id:** request-form
    - **Path:** SoftServe OneDrive: Projects/Oracle/Customers/WarPolInfo/WarPol Request Form.pdf
    - **Kind:** sow
    - **Read:** `'2026-12-10'`
    - **Note:** Oracle tailored-demo request, brief v2 of 25 Nov 2026: scenario, users, outcomes, proposed pilot measures, next step (PoC, unfunded)
    - **Supplies:** `'problem, workflow, metrics, proof'`
  - **Id:** architecture
    - **Path:** SoftServe OneDrive: Projects/Oracle/Customers/WarPolInfo/WPI_OCI_architecture.drawio
    - **Kind:** deck
    - **Read:** `'2026-12-10'`
    - **Note:** proposed edge-to-cloud architecture of 27 Nov 2026
    - **Supplies:** `'architecture, Oracle products'`
  - **Id:** explainer-video
    - **Path:** SoftServe OneDrive: Projects/Oracle/Customers/WarPolInfo/WarPol - Oracle&SoftServe - CV demo.mp4 (and the 4K copy; two re-branded cuts beside it)
    - **Kind:** video
    - **Read:** `'2026-12-10'`
    - **Note:** 2:58 narrated explainer; transcript and frames in the work folder
    - **Supplies:** `'workflow, capabilities, architecture'`
  - **Id:** console-demo
    - **Path:** SoftServe OneDrive: Projects/Oracle/Customers/WarPolInfo/WarPol - Oracle&SoftServe - CV demo.html
    - **Kind:** video
    - **Read:** `'2026-12-10'`
    - **Note:** working operator-console demo, six scenarios, run end to end
    - **Supplies:** `'workflow, capabilities, demo'`
- **Source:** user:2026-12-10; research-brief.md
- **Inventory:** .scratch/inventory.md
- **Research brief:** research-brief.md
- **Research:**
  - .scratch/research/workflow.md
  - .scratch/research/vendors.md
  - .scratch/research/industries.md
  - .scratch/research/failure-paths.md
  - .scratch/research/specificity.md
  - .scratch/research/own-notes.md
  - .scratch/research/asset-logistics.md
  - .scratch/research/asset-aircraft.md
  - .scratch/research/asset-rental.md
  - .scratch/research/name-check.md
  - .scratch/research/name-check-2.md
  - .scratch/research/name-check-3.md
