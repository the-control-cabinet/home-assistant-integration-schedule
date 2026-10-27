# Home Assistant Integration Schedule: a Smart Home Documented Like a BMS Head-End

**The integration estate of a working Home Assistant installation, about 110 integrations across heating, energy, water, life safety, security, lighting, media and environment, documented the way a BMS integrator documents a head-end. Each entry records the system it serves, its protocol and transport, whether it's local or cloud, whether it reads or writes, and its status. It's the baseline for portfolio project #3: a Home Assistant + Node-RED supervisory layer.**

[![YouTube](https://img.shields.io/badge/YouTube-The%20Control%20Cabinet-red?logo=youtube)](https://www.youtube.com/channel/UC5Cupmz7vlfcodpCX7k8iuQ)
[![Portfolio](https://img.shields.io/badge/Portfolio-the--control--cabinet-24292f?logo=github)](https://github.com/the-control-cabinet)
![Platform](https://img.shields.io/badge/Home%20Assistant%20OS-x86--64-41BDF5?logo=homeassistant)
![Schedule](https://img.shields.io/badge/Integration%20schedule-88%20entries-blue)
![Status](https://img.shields.io/badge/Status-Live%20%E2%80%A2%20living%20document-brightgreen)

> **The short version:** a BMS head-end is only as good as its **integration schedule**: what's connected, over what protocol, who owns the data path, and what the supervisor is allowed to command. This repo applies that discipline to a large smart home:
> - one HAOS head-end on a mini PC
> - **field networks:** Zigbee (Zigbee2MQTT), BLE (ESP32 proxies), 868 MHz RAMSES-II, 433/868 MHz SDR receive, RS485/Modbus, Wi-Fi and ESPHome, Matter/Thread
> - an MQTT backbone, and about 40 cloud APIs
> - **automations, dashboards and add-ons** documented by purpose, with a **backlog** of work in progress and planned
>
> Every entry is classified **local / cloud / hybrid** and **read / read-write**, which drives resilience (what still works with the internet down) and risk (what HA can actually change).

**Portfolio position:** Stage 2 · Management level. The baseline for **#3, HA + Node-RED supervisory controller**. Related: [Evohome heating & RAMSES-II](https://github.com/the-control-cabinet/evohome-heating-controls-ramses-integration) · [Mains water metering (Modbus RTU)](https://github.com/the-control-cabinet/mains-water-metering-modbus-rtu) · [Aico fire/CO interface](https://github.com/the-control-cabinet/aico-ei413-shelly-ha) · [VPin cabinet](https://github.com/the-control-cabinet/tukkari-vpin-real-mech-cabinet)

---

## Contents
1. [Why an integration schedule](#1-why-an-integration-schedule)
2. [Architecture](#2-architecture)
3. [Head-end platform](#3-head-end-platform)
4. [Summary by system](#4-summary-by-system)
5. [The integration schedule](#5-the-integration-schedule)
6. [Integration patterns](#6-integration-patterns)
7. [Resilience: what still works offline](#7-resilience-what-still-works-offline)
8. [Write access and risk](#8-write-access-and-risk)
9. [Automations, dashboards and backlog](#9-automations-dashboards-and-backlog)
10. [Issues dealt with](#10-issues-dealt-with)
11. [Security and credentials](#11-security-and-credentials)
12. [Keeping the schedule current](#12-keeping-the-schedule-current)
13. [Roadmap: towards the supervisory layer (#3)](#13-roadmap-towards-the-supervisory-layer-3)
14. [Skills demonstrated](#14-skills-demonstrated-bms--building-automation)

---

## 1. Why an integration schedule

On a commercial site the BMS integration schedule is the contract between systems. It lists every third-party system (chillers, meters, fire panel, lighting, access control), its protocol (BACnet, Modbus, M-Bus, KNX, LON, API), the points exchanged, and whether the BMS only monitors or also commands. Without it nobody can answer "what breaks if this goes down?" or "who can change that setpoint?".

A home with about 100 integrations has the same problem at a smaller scale. This schedule answers:
- **What is connected, and how?** (protocol and transport)
- **Where does the data go?** (local, cloud or hybrid)
- **Can the head-end command it?** (read vs read/write)
- **Is it healthy?** (status)

## 2. Architecture

```mermaid
flowchart TB
    subgraph HE["Head-end: Home Assistant OS (mini PC, x86-64)"]
        CORE["HA core<br/>automations · templates · utility meters · recorder"]
        MQ["Mosquitto MQTT"]
        ADD["Add-ons: Zigbee2MQTT · ESPHome Builder · AppDaemon · Node-RED · Portainer"]
    end
    subgraph FIELD["Field networks (local)"]
        ZB["Zigbee 3.0<br/>(ch 11)"]
        BLE["BLE via ESP32 proxies"]
        RF868["RAMSES-II 868 MHz<br/>(Evohome)"]
        SDR["RTL-SDR 433/868 MHz<br/>(receive)"]
        MB["RS485 / Modbus RTU<br/>(water meter)"]
        ESP["ESPHome boards<br/>(native API)"]
        LAN["LAN devices<br/>(Hue, Shelly, Sonos, TVs…)"]
        MT["Matter / Thread"]
    end
    subgraph CLOUD["Cloud APIs (~40)"]
        V["Vendor clouds<br/>(cameras, locks, appliances, EV charger…)"]
        U["Utilities<br/>(energy, smart meter, water)"]
        P["Public data<br/>(Met Office, flood, rail, air quality)"]
        AI["Generative AI"]
    end
    ZB -->|Z2M| MQ
    RF868 -->|ramses_esp| MQ
    SDR -->|rtl_433| MQ
    MQ --> CORE
    MB --> ESP
    BLE --> ESP
    ESP --> CORE
    LAN --> CORE
    MT --> CORE
    V & U & P & AI --> CORE
    CORE --> UI["Dashboards · phone notifications · voice"]
```

## 3. Head-end platform

| Item | Detail |
|---|---|
| Hardware | Beelink Mini S13 (Intel N150, 16 GB RAM), HAOS x86-64. Migrated from a Raspberry Pi, which had run out of RAM for ESPHome builds |
| Add-ons | Mosquitto, Zigbee2MQTT, ESPHome Builder, AppDaemon, Node-RED, Portainer, a headless browser for portal scraping |
| HACS frontend | apexcharts-card, card-mod, weather-radar-card, Gauge Card Pro |
| Recorder | Exclude list for high-churn entities (BLE scanners, flight tracking, link-quality/RSSI globs, camera views); `purge_keep_days: 10`. **The database was cut from 60 GB to 1.8 GB** |
| Remote access | Home Assistant Cloud encrypted relay; **no inbound ports or router port-forwards** |
| Backups | Off-site cloud backup |
| Secrets | `secrets.yaml` for HA; `/config/esphome/secrets.yaml` for the ESP32 fleet |

### Add-ons and tooling: what each is used for

| Add-on / tool | Used for | Status |
|---|---|---|
| Mosquitto | MQTT broker: the backbone for Zigbee2MQTT, ramses_cc, rtl_433 and the custom ESP32 BLE scanners | Live |
| Zigbee2MQTT | Zigbee network (migrated from ZHA): sensors, buttons, plugs; availability tracking disabled after false triggers | Live |
| ESPHome Builder | Configuration and OTA for the 9-board ESP32 fleet; shared secrets file | Live |
| AppDaemon | Python apps. Live: the bin collection calendar (council ICS → CalDAV) | Live |
| Node-RED | Supervisory flows for project #3 (HA + Node-RED central brain) | WIP |
| Portainer | Container management; planned host for OpenWebRX (SDR web receiver) | Live |
| Selenium + headless browser | Selenium container for the council bin-collection site; a headless browser for other portals with no API | Live |
| Terminal / SSH | Registry scripts, packet-log audits, config exports | Live |
| HACS | Custom integrations (ramses_cc, Bermuda, LocalTuya…) and cards | Live |
| HASS.Agent (Windows PC) | PC sensors and commands into HA; planned for VPin table-aware lighting | Live |

**Frontend cards (HACS):**

| Card | Used for |
|---|---|
| apexcharts-card | Water draws bar chart (value-range colours) |
| card-mod | Dynamic tile colouring (Met Office warnings), row spacing |
| weather-radar-card | RainViewer radar |
| Gauge Card Pro | Water gauges with square-root green zones |

Detail: [docs/platform.md](docs/platform.md)

## 4. Summary by system

Reconciled against the live system's config entries: **342 entries**, which come to about 110 distinct integrations. HA creates one entry per device or account for many integrations (13 ESPHome devices, 12 Bluetooth adapters/proxies, 8 Android TV/Fire TV, 7 set-top boxes, and 161 energy-supplier entries, flagged for review). YAML-configured integrations (Evohome cloud + `evohome_1`, templates, utility meters, REST) don't appear in config entries and are added from the configuration.

| System | Entries | 🟢 Local | 🔵 Cloud | 🟡 Hybrid |
|---|---|---|---|---|
| Heating & HVAC | 6 | 2 | 4 | 0 |
| Energy & water | 7 | 2 | 5 | 0 |
| Life safety & security | 5 | 2 | 3 | 0 |
| Field networks & platform | 23 | 16 | 4 | 3 |
| Lighting & devices | 14 | 8 | 3 | 3 |
| Media | 8 | 4 | 3 | 1 |
| Weather & environment | 8 | 0 | 7 | 1 |
| AI & cloud services | 5 | 0 | 5 | 0 |
| Information & scheduling | 10 | 2 | 6 | 2 |
| People & presence | 2 | 0 | 1 | 1 |
| Vehicles | 1 | 0 | 1 | 0 |
| **Total** | **89** | **36** | **42** | **11** |

*Entries are grouped where several integrations do one job (e.g. the TV integrations). Personal health, fitness, family-location, family-finance and personal-device services are deliberately not itemised.*

## 5. The integration schedule

Source data: [data/integration-schedule.csv](data/integration-schedule.csv). **Cloud services tied to personal accounts are named by function, not vendor.** Local and technical integrations keep their real names.

### Heating & HVAC

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Evohome (cloud) + evohome_1 custom copy | Honeywell TCC cloud API | 🔵 Cloud | Read/Write | Zone climate, system mode (two controllers) | Live |
| ramses_cc (RAMSES-II) | 868 MHz RF via ramses_esp gateway → MQTT | 🟢 Local | Read/Write (audited) | Device-level zones, heat demand, BDR91s, DHW | Live |
| Weather/indoor-climate station (vendor cloud + webhook) | Vendor cloud API + webhook | 🔵 Cloud | Read | Indoor/outdoor environment, rain gauge | Live |
| LocalTuya (portable aircon) | Tuya local protocol (LAN) | 🟢 Local | Read/Write | Aircon power, mode, setpoint, fan, swing, sleep | Live |
| Air purifier/fan (vendor cloud, 2) | Vendor cloud API | 🔵 Cloud | Read/Write | Air purifier/fan | Live |
| Air purifier/humidifier (vendor cloud) | Vendor cloud API | 🔵 Cloud | Read/Write | Air purifier/humidifier | Live |

### Energy & water

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Energy supplier API | Supplier API | 🔵 Cloud | Read | Tariffs, consumption, cost trackers (161 entries; duplicates to review) | Live |
| Smart-meter data service (DCC) | DCC smart-meter data API | 🔵 Cloud | Read | Electricity and gas meter readings | Live |
| EV charger (vendor cloud) | Vendor cloud API | 🔵 Cloud | Read/Write | EV charger status and control | Live |
| Mains water monitor (ESPHome) | TUF-2000M Modbus RTU/RS485 → ESP32 native API | 🟢 Local | Read | Flow, totals, per-draw tracking, pressure | Live |
| Water supplier smart meter (HACS) | Supplier portal API | 🔵 Cloud | Read | Smart water meter readings | Pending activation |
| Utility meter / templates | HA core | 🟢 Local | Read | Daily–yearly totals, costs, sub-metering | Live |
| Carbon Intensity UK / Electricity Maps (CO2 Signal) | Public APIs | 🔵 Cloud | Read | Grid carbon intensity | Live |

### Life safety & security

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Aico fire/CO interface (Shelly Plus i4 DC + Plus 1) | Shelly local API (Wi-Fi) | 🟢 Local | Read/Write | Fire, CO, fault; sound all alarms | Live |
| Doorbell and cameras (vendor cloud) | Vendor cloud | 🔵 Cloud | Read | Camera events and snapshots for AI tasks | Live |
| Intruder alarm (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | Alarm status and control | Live |
| Door lock (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | Lock status and control | Live |
| Door lock (BLE via proxies) | BLE via ESP32 proxies | 🟢 Local | Read/Write | Local lock path (cloud path preferred for reliability) | Partial |

### Field networks & platform

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Zigbee2MQTT | Zigbee 3.0 (Sonoff ZBDongle-P, channel 11) → MQTT | 🟢 Local | Read/Write | All Zigbee sensors, buttons, plugs | Live |
| MQTT (Mosquitto) | MQTT broker add-on | 🟢 Local | Read/Write | Z2M, ramses_cc, rtl_433, custom scanners | Live |
| ESPHome | Native API (encrypted), 13 ESPHome devices | 🟢 Local | Read/Write | Monitoring boards, BLE proxies, camera | Live |
| Bluetooth (12 adapters/proxies) + ESP32 BLE proxies | BLE (passive) via 4+ ESPHome proxies | 🟢 Local | Read | BLE devices across the house | Live |
| Bermuda BLE Trilateration | BLE RSSI from proxies | 🟢 Local | Read | Room-level presence | Live |
| iBeacon | BLE | 🟢 Local | Read | Beacon tracking | Live |
| rtl_433 (RTL-SDR) | 433/868 MHz receive → MQTT | 🟢 Local | Read | Third-party RF sensors (e.g. weather sensor) | Live |
| Matter / Thread | Matter over Thread/Wi-Fi | 🟢 Local | Read/Write | Matter devices; Thread network | Live |
| Shelly (2) | Local API | 🟢 Local | Read/Write | Relays and inputs | Live |
| Tuya-platform devices (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | Tuya devices not on LocalTuya | Live |
| Sonoff Wi-Fi devices (vendor cloud / LAN) | Vendor cloud / LAN | 🟡 Hybrid | Read/Write | Sonoff Wi-Fi devices | Live |
| Appliance hub (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | Appliance-hub devices | Live |
| Router integration | Router API (LAN) | 🟢 Local | Read | Device presence, router stats | Live |
| UPnP / Speedtest | LAN / internet test | 🟡 Hybrid | Read | Throughput, WAN status | Live |
| RESTful / Command Line | HTTP / shell | 🟡 Hybrid | Read | Custom sensors (e.g. weather station) | Live |
| HACS | Community store | 🔵 Cloud | n/a | Custom integrations and cards | Live |
| Supervisor / add-ons | HAOS | 🟢 Local | n/a | Mosquitto, Z2M, ESPHome Builder, AppDaemon, Portainer, Node-RED, Selenium | Live |
| ZHA (legacy entry) | Zigbee (superseded by Zigbee2MQTT) | 🟢 Local | n/a | Left over after the Z2M migration | Remove |
| go2rtc | Camera stream relay | 🟢 Local | Read | Camera streaming for dashboards | Live |
| Private BLE devices (4) | BLE (resolvable private addresses) via proxies | 🟢 Local | Read | Phone/watch presence | Live |
| HASS.Agent (4 PCs) | Local API / MQTT | 🟢 Local | Read/Write | PC sensors and commands | Live |
| HomeKit Controller (2) | HomeKit over IP | 🟢 Local | Read/Write | HomeKit-native devices | Live |
| Smart-speaker platform (vendor cloud) | Vendor cloud | 🔵 Cloud | Read | Google Home devices, alarms and timers | Live |

### Lighting & devices

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Philips Hue | Hue bridge, local API | 🟢 Local | Read/Write | Lighting | Live |
| Nanoleaf | Local API | 🟢 Local | Read/Write | Light panels | Live |
| Hunter Douglas PowerView | Hub, local API | 🟢 Local | Read/Write | Motorised blinds | Live |
| Robot mower (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | Robot mower | Live |
| Pixel displays (local) | Local API | 🟢 Local | Write | Pixel displays and notifications | Live |
| Keg monitor (BLE) | BLE | 🟢 Local | Read | Keg monitor | Live |
| Kitchen appliances (BLE) | BLE via proxies | 🟢 Local | Read | Cooking probe; coffee machine | Live |
| Thermostat/camera platform (vendor cloud) | Vendor cloud | 🔵 Cloud | Read | Thermostat/camera devices (current and legacy APIs) | Live |
| Switches and sockets (vendor hub / cloud) | Vendor hub / cloud | 🟡 Hybrid | Read/Write | Smart switches and sockets | Live |
| Cololight | Local API | 🟢 Local | Read/Write | Cololight lamp | Live |
| Appliances (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | LG appliances | Live |
| 3D printers | Local MQTT / LAN | 🟢 Local | Read | 3D printer status | Live |
| Cooking and brewing appliances | BLE / vendor API | 🟡 Hybrid | Read | Grill; brewing system | Live |
| Custom integration (to describe) | Custom | 🟡 Hybrid | Read | To describe | Confirm |

### Media

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Music server (local) | Local server, streaming-service provider | 🟡 Hybrid | Read/Write | Whole-home music | Live |
| Sonos / Google Cast / DLNA renderers (4) | LAN | 🟢 Local | Read/Write | Speakers and casting | Live |
| Voice assistant devices (vendor cloud) | Vendor cloud | 🔵 Cloud | Read/Write | Echo devices, announcements | Live |
| Samsung (3) / LG webOS (2) / Vidaa (2) / Android TV & Fire TV ADB (8) / Android TV Remote | LAN | 🟢 Local | Read/Write | TV control | Live |
| Set-top boxes (7) | LAN | 🟢 Local | Read/Write | TV set-top boxes | Live |
| Games consoles (vendor cloud) | Vendor cloud | 🔵 Cloud | Read | Console status | Live |
| Internet radio; photo-album slideshow | Public API / cloud album | 🔵 Cloud | Read | Radio; photo slideshow | Live |
| PJLink | TCP (PJLink) | 🟢 Local | Read/Write | Projector control (VPin 4th screen) | Live |

### Weather & environment

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Met Office (incl. warnings) | Public API / XML feed | 🔵 Cloud | Read | Forecast and weather warnings | Live |
| Met.no (2) / Google Weather | Public APIs | 🔵 Cloud | Read | Forecast cross-check | Live |
| Weather Underground (local station) | REST | 🔵 Cloud | Read | Hyper-local observations | Live |
| RainViewer radar (card) | Public tiles | 🔵 Cloud | Read | Rain radar on dashboard | Live |
| Google Air Quality / Kleenex Pollen Radar | Public APIs | 🔵 Cloud | Read | Air quality, pollen | Live |
| Environment Agency Flood Gauges (4 gauges) | Public API | 🔵 Cloud | Read | River levels | Live |
| NOAA Aurora / AuroraWatch UK | Public APIs | 🔵 Cloud | Read | Aurora forecast | Live (AuroraWatch to confirm) |
| Sun / Moon / ISS | HA core / public API | 🟡 Hybrid | Read | Astronomical triggers | Live |

### AI & cloud services

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Generative AI service (AI Task) | Cloud API | 🔵 Cloud | Read | Image analysis (washing-line detection) | Live |
| Travel-time and text-to-speech services | Cloud APIs | 🔵 Cloud | Read | Travel times; speech | Live |
| Off-site cloud backup | Cloud storage | 🔵 Cloud | Write | Off-site backups | Live |
| Webhook automation service | Cloud webhooks | 🔵 Cloud | Read/Write | Legacy bridges | Live |
| Home Assistant Cloud (remote access) | Encrypted cloud relay, no inbound ports | 🔵 Cloud | n/a | Remote access | Live |

### Information & scheduling

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| CalDAV + AppDaemon ICS sync | CalDAV; AppDaemon script | 🟡 Hybrid | Read/Write | Bin collection calendar | Live |
| UK Bin Collection Data | Council site scrape | 🔵 Cloud | Read | Bin days | Live |
| Workday / UK bank holidays | HA core / public API | 🟡 Hybrid | Read | Working-day logic | Live (bank-holiday source to confirm) |
| Rail departures | Public API | 🔵 Cloud | Read | Local departures board | Live |
| Flight-tracking service | Cloud API | 🔵 Cloud | Read | Flights overhead | Live |
| Feedreader (2 feeds) | RSS | 🔵 Cloud | Read | News headlines | Live |
| Sports scores | Public API | 🔵 Cloud | Read | Match tracking | Live |
| Currency rates | Public API | 🔵 Cloud | Read | Exchange rates | Confirm (not in config entries; may be YAML/REST or removed) |
| Shopping List | HA core | 🟢 Local | Read/Write | Lists | Live |
| Selenium (container) | Headless browser automation | 🟢 Local | Read | Scrapes the council bin-collection site for the bin-collection integration | Live |

### People & presence

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Person / Mobile App | HA companion app | 🟡 Hybrid | Read/Write | Presence, phone sensors, notifications | Live |
| Personal integrations (not itemised) | Various | 🔵 Cloud | Read | Health, fitness, family location, family finance and personal-device services (about 12 entries) | Live |

### Vehicles

| Integration | Transport / protocol | Path | Direction | Purpose | Status |
|---|---|---|---|---|---|
| Electric vehicle (vendor API) | Vendor API | 🔵 Cloud | Read/Write | Vehicle status | Partial (pairing incomplete) |

## 6. Integration patterns

| Pattern | How it works | Examples | BMS equivalent |
|---|---|---|---|
| **Local push** | Device reports changes as they happen | ESPHome native API, Hue, Shelly | BACnet COV |
| **Local poll** | HA polls the device on the LAN | Router integration, LocalTuya | Modbus polling |
| **MQTT bridge** | A gateway publishes onto the broker | Zigbee2MQTT, ramses_cc, rtl_433 | A protocol gateway to an IP backbone |
| **BLE via proxies** | Distributed ESP32 receivers forward advertisements | Bermuda, kitchen appliances | Wireless sensor network with repeaters |
| **Cloud poll / webhook** | Vendor or public API | Energy supplier, Met Office, weather station (webhook) | Third-party API integration |
| **Scrape** | Headless browser or HTML parsing | Bin collections | Screen-scraping a legacy front-end |

## 7. Resilience: what still works offline

| Scenario | Still works | Paused |
|---|---|---|
| **Internet down** | All 🟢 local systems: heating via RAMSES-II, water monitoring, the fire/CO interface, Zigbee sensors and buttons, lighting, BLE presence, ESPHome monitoring, local media | Cloud-dependent devices and data, remote access, phone push notifications |
| **HA down** | Every field system runs stand-alone: heating, fire/CO alarms, water metering hardware, security systems | Monitoring, automations, alerts, dashboards |
| **Wi-Fi down** | Zigbee, wired devices, and RF reception into the gateways | Wi-Fi devices and cloud services |

**Design principle:** safety-relevant and comfort-critical functions sit on **local** paths, and every field system works without HA. HA supervises and adds value; it isn't a single point of failure. That's the same principle as a BMS supervisor over autonomous controllers. Security systems run independently and are monitored rather than dependent on HA.

## 8. Write access and risk

| Risk tier | Integrations with write access | Controls |
|---|---|---|
| **Safety-related** | Aico "sound all alarms" relay | Detached input, power-on OFF, 3 s auto-off; alerts on the interface going offline |
| **Plant** | Evohome via RAMSES-II and cloud | Transmit audited; operating rules (no system-wide "off"); see the Evohome repo |
| **Security** | Access control and intruder alarm | Automation-only, explicit triggers; details deliberately not published |
| **Comfort** | Lighting, blinds, aircon, media | No special controls |

Most entries are **read-only**. Write access is granted only where there's a defined use, which mirrors the BMS practice of separating monitoring points from command points.

## 9. Automations, dashboards and backlog

### Automations

All 16 automations in the live system, grouped where several work together. Security-related logic is described at category level only. Source: [data/automations.csv](data/automations.csv)

| Area | Automation | What it does | Status |
|---|---|---|---|
| Life safety | Aico - Fire / CO / Fault alert | Fire, CO or fault active/cleared → phone + persistent notification | Live |
| Life safety | Aico - interface offline | Either Shelly unavailable 5 min → alert; back online → alert | Live |
| HVAC | Aircon Sleep - Force Cool Mode | Sleep mode only works in Cool (a data-point constraint), so selecting sleep forces Cool | Live |
| Weather & washing | Rain Warnings | Consolidated rain warnings from several weather sources | Live |
| Weather & washing | Outdoor AI camera check | Generative AI reviews an outdoor camera snapshot, e.g. washing on the line | Live |
| Travel | Google Travel Time (2 automations) | Commute travel-time notifications | Live |
| Security & access | Access control → intruder alarm interlock | Links the access-control and alarm systems (details withheld) | Live |
| Security & access | Wireless-button entrance control | Button event operates an entrance (rebuilt after a false-trigger fix; details withheld) | Live |
| Water | Steady low water flow | Low steady flow for 10 min (drift or leak) → phone alert | Live |
| Water | Shower Master En-Suite (3 automations) | Capture start, humidity confirmation, calculate usage per shower | Live |
| Water | Washing Machine (2 automations) | Capture start reading, calculate usage per cycle | Live |
| Personal | Personal notification (1, not itemised) | Personal finance notification | Live |

### Dashboards

Source: [data/dashboards.csv](data/dashboards.csv)

| Dashboard | Content | Status |
|---|---|---|
| Water | Sections view: 14 gauges (Gauge Card Pro, square-root zones), status and bill panels, 24 h draws chart (ApexCharts), 24 h pressure trend | Live |
| Weather | Forecasts, Met Office warnings tile (card-mod colouring by severity), RainViewer radar card, local weather station | Live |
| Aurora | AuroraWatch UK and NOAA aurora forecast | Live |
| Travel & info | Rail departures card, flight tracking, currency rates, sports scores, bank holidays | Live |
| Media & home | Music Assistant, TVs, photo slideshow, pixel displays | Live |
| Heating | Evohome zones (cloud + RAMSES-II rf_* entities), heat demand | Live |
| VPin | Rail-current card per PSU (60 s history, fast/smoothed/peak, zero/reset buttons) | Live |
| Life safety | Aico fire/CO/fault status | Planned |
| Energy (#5) | Whole-home energy dashboard: energy supplier, smart meter, EV charger, EV, sub-metering | Planned |

### Still to implement (WIP and planned)

Source: [data/backlog.csv](data/backlog.csv)

| Type | Item | Status |
|---|---|---|
| Automation | RSS/news notification automation (finish) | WIP |
| Automation | Evohome zone ≤5.5 °C / stuck-override alert | Planned |
| Automation | VPin table-aware lighting (MQTT from PinUp Popper + Hue colour extraction) | Planned |
| Automation | Shower sub-metering extended to the other en-suites | Planned |
| Automation | Dishwasher sub-metering (smart plugs × 2) | Planned |
| Automation | Aico fire-mode responses (lights on, fans off) | Planned |
| Integration | Aircon timer data point (LocalTuya) | WIP |
| Integration | Electric vehicle integration: complete pairing | WIP |
| Integration | Fireplace blower (BLE) | WIP |
| Integration | CO2/VOC sensor reporting throttle | WIP |
| Integration | ELK-BLEDOM06 LED controller (HACS) | Planned |
| Integration | Phone-location integration migration (avoid 30-day re-auth) | Planned |
| Integration | Water supplier smart meter (awaiting activation) | WIP |
| Integration | Perimeter sensing | Planned |
| Platform | Uptime Kuma (integration/gateway health) | Planned |
| Platform | OpenWebRX SDR receiver via Portainer | Planned |
| Platform | InfluxDB + Grafana long-term trending | Planned |
| Platform | Node-RED supervisory flows (project #3) | WIP |
| Platform | Credential rotation (MQTT, cloud accounts, ESP32 fallback, API keys) | WIP |
| Presence | Bermuda 3D spatial mapping | Planned |
| Cameras | Local RTSP cameras and NVR (Frigate) | Planned |
| Voice | Local voice assistant (INMP441 mic, AI agent, smart-speaker playback) | Planned |
| Dashboard | Whole-home energy dashboard (#5) | Planned |
| Dashboard | Aico fire/CO status card | Planned |
| Clean-up | Energy supplier integration: review 161 config entries (duplicate cost trackers / target rates) and the numbering | WIP |
| Clean-up | Remove the leftover ZHA integration (Zigbee now on Zigbee2MQTT) | Planned |
| Clean-up | Confirm currency rates, AuroraWatch UK and bank-holiday sources (not in config entries) | Planned |
| Documentation | Document the 2 custom dashboards and the default Overview views | Planned |
| Platform | ADS-B receiver (local aircraft tracking, dump1090) to complement the cloud flight-tracking service | Planned |

## 10. Issues dealt with

| Issue | Fix | Lesson |
|---|---|---|
| Orphaned `_2` entities after re-adding integrations | Delete the orphans; fix duplicate `unique_id`s | Entity IDs are part of the schedule: track renames |
| Two integrations claiming the same entity IDs (Evohome cloud vs RAMSES) | Registry rename to `rf_*` | Naming conventions per source |
| Core Evohome supports one controller per configuration | `evohome_1` custom copy | Workarounds need maintenance after upgrades |
| Recorder database at 60 GB | Exclude list + 10-day purge → 1.8 GB | Trend only what you'll use, as with BMS trend-log design |
| Entrance automation false triggers | Zigbee2MQTT availability cycling; availability tracking disabled; automation rebuilt | Device-availability noise can fire automations |
| MQTT clients disconnect-cycling | Keepalive 15 s → 60 s | Tune comms timeouts to the network |
| Weather station sensors not updating | `force_update` on unchanged values; orphan clean-up | Identical values don't create history unless forced |
| Met Office warnings not parsing | XML parsing corrected | Validate third-party feed formats |
| Water supplier login cookie expiring | Moved to a maintained integration | Prefer maintained integrations over brittle scrapes |
| Cloud re-auth every ~30 days (phone-location service) | Re-authenticate; migration planned | Cloud credentials are a maintenance item |
| Cloud API rate limits (HTTP 429) | Avoid bulk calls | Local paths where possible |
| Zigbee interference | Zigbee on channel 11 away from Wi-Fi APs (3/4/7/9/10); USB extension for the dongle | RF channel planning, as on a commercial wireless network |
| Pi out of RAM for ESPHome builds | Migrated to an x86 mini PC | Size the head-end for the integration load |

More detail: [docs/lessons-learned.md](docs/lessons-learned.md)

## 11. Security and credentials

- All credentials are in `secrets.yaml` (HA) and `/config/esphome/secrets.yaml` (ESP32 fleet). None appear in configs or repos.
- ESPHome API encryption on every board; fallback hotspot passwords 8+ characters.
- **Rotation list** (an active maintenance item): MQTT broker, cloud account passwords, ESP32 fallback passwords, weather-station API keys.
- Remote access only through the Home Assistant Cloud encrypted relay. **No port-forwards**, and HA isn't directly exposed to the internet.
- Security-system logic, device locations, network specifics and **vendor names of personal cloud accounts** are deliberately kept out of this repo.
- 2FA on the HA account and on all linked cloud accounts.

## 12. Keeping the schedule current

The CSVs are maintained from the live system. Paste this into the HA **Terminal** add-on to print every configured integration (domain, title, state, disabled):

```bash
jq -r '.data.entries[] | [.domain, .title, (.state // ""), (.disabled_by // "")] | @tsv' /config/.storage/core.config_entries | sort
```

If `jq` isn't available:

```bash
grep -o '"domain": *"[^"]*"\|"title": *"[^"]*"' /config/.storage/core.config_entries | paste - - | sort
```

The same commands, plus counts by domain, are in [`scripts/list-integrations.sh`](scripts/list-integrations.sh). Reconcile the output with the schedule after any change, and update the automations, dashboards and backlog CSVs as items go live.

## 13. Roadmap: towards the supervisory layer (#3)

- [ ] **Node-RED supervisory flows** above the integration layer: cross-system logic such as optimum start (#4), energy (#5) and alarm handling (#6).
- [ ] **Alarm and trend strategy (#6):** classify integration and device alarms by priority, de-duplicate, and route to phone, dashboard and log.
- [ ] **Long-term trending:** InfluxDB + Grafana for the points worth keeping beyond the 10-day recorder.
- [ ] **Health monitoring of the integrations themselves:** Uptime Kuma or HA watchdogs on gateways, brokers and cloud APIs.
- [ ] **Points schedule per system:** extend this integration schedule down to point level for the plant systems (heating, water, fire).
- [ ] Reduce cloud dependency where local alternatives exist (e.g. Tuya → LocalTuya).
- [ ] Credential rotation (section 10).

## 14. Skills demonstrated (BMS / building automation)

| Skill | Evidence |
|---|---|
| Integration schedule / systems register | About 110 integrations (342 config entries) classified by system, protocol, path, direction, status |
| Multi-protocol field networks | Zigbee, BLE, RAMSES-II 868 MHz, SDR receive, Modbus RTU/RS485, Matter/Thread, Wi-Fi/ESPHome |
| IP backbone and gateways | MQTT broker with protocol gateways (Z2M, ramses_esp, rtl_433) |
| Resilience analysis | Internet-down / head-end-down / Wi-Fi-down scenarios |
| Command vs monitor separation | Write-access risk tiers with controls |
| Head-end administration | Hardware sizing, migration, recorder/trend-log strategy, backups, remote access |
| RF planning | Zigbee vs Wi-Fi channel separation |
| Credential management | Secrets separation, encryption, rotation |
| Operations documentation | Add-on roles, automation and dashboard inventories, a maintained backlog with WIP/planned status |

📺 [The Control Cabinet on YouTube](https://www.youtube.com/channel/UC5Cupmz7vlfcodpCX7k8iuQ)

*Built and documented by James · part of [The Control Cabinet BMS portfolio](https://github.com/the-control-cabinet). MIT Licence.*
