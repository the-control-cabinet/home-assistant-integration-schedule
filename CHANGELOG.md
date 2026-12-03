# Changelog

## [1.4.3] - 2026-12-03 (batch 24)
- Tuya row: window camera on the cloud integration (HA 2026.12). Currency rates confirmed live (YAML custom component). Backlog: Ramses Extras debugger, evohome_1 rebuild, Optoma re-setup, Alexa Media set-up, window camera motion via Xtend Tuya.

## [1.4.2] - 2026-12-01 (batch 22)
- Integration count made consistent: about 110 integrations (342 config entries) in the README and lessons learned; portfolio numbering removed.

## [1.4.1] - 2026-10-27
- Security hygiene: open security/credential items removed from the public backlog and roadmap (tracked privately).

## [1.4.0] - 2026-10-27
- Cloud services tied to personal accounts are named by function, not vendor (energy, smart meter, EV charger, appliances, voice, consoles, backup, AI, travel, flight tracking…). Local and technical integrations keep their names.
- Added the Selenium container (council bin-collection scraping) and an ADS-B receiver (planned); removed personal health and fitness items from the backlog.

## [1.3.0] - 2026-10-27: security hardening of the documentation
- Security devices and logic genericised (no brands or automation details for alarm, locks, cameras or entrances); resilience table no longer itemises security dependencies.
- Router brand and Tuya protocol/port details removed; EV integration genericised.
- Security section states: no port-forwards, encrypted relay only, and security specifics withheld by design.

## [1.2.0] - 2026-10-27
### Changed
- Reconciled with the live config entries (342 entries, about 110 integrations): added 3D printers, LG ThinQ, Lightwave, Cololight, Ninja, Braumeister, Google Home, HomeKit Controller, PJLink, go2rtc, private BLE devices, HASS.Agent and others; device counts per integration; legacy ZHA flagged for removal; Octopus Energy's 161 entries flagged for review.
- Automations now list the live 16 (consolidated Rain Warnings, washing line + driveway AI check, Aircon Sleep → Cool, travel time).

## [1.1.0] - 2026-10-27
### Added
- Add-ons and tooling by purpose (Mosquitto, Zigbee2MQTT, ESPHome Builder, AppDaemon, Node-RED, Portainer, headless browser, Terminal, HACS, HASS.Agent) and frontend cards.
- Automation inventory, dashboard inventory, and a still-to-implement backlog (WIP/planned), with CSVs in `data/`.
- Terminal one-liners for exporting the live integration list.

## [1.0.0] - 2026-10-27
### Added
- Integration schedule (CSV and README tables): system, transport/protocol, local/cloud/hybrid, read/write, purpose, status.
- Architecture diagram, head-end platform, integration patterns with BMS equivalents, resilience scenarios, write-access risk tiers, issues dealt with, security, export script, roadmap to project #3.
### Notes
- Personal health, fitness, family and finance integrations are deliberately not itemised.
- Schedule compiled from the integration list and later additions; reconcile with `scripts/list-integrations.sh`.
