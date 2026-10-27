# Head-End Platform

[← Back to README](../README.md)

## Hardware and OS
| Item | Detail |
|---|---|
| Host | Beelink Mini S13: Intel N150, 16 GB RAM |
| OS | Home Assistant OS, x86-64 |
| Previous host | Raspberry Pi. It ran out of RAM for ESPHome compiles and OTA builds, which triggered the migration |
| Zigbee coordinator | Sonoff Zigbee 3.0 USB Dongle Plus (ZBDongle-P) on a USB extension, away from USB 3 ports |

## Migration (Pi → mini PC)
1. Full backup on the Pi; restore on the new host.
2. Re-check USB device paths (the Zigbee dongle).
3. Re-check add-on start-up and MQTT clients.
4. Clean up Docker images, which freed about 10 GB.
5. Recorder exclude list and purge (below).

## Add-ons
| Add-on | Role |
|---|---|
| Mosquitto | MQTT backbone (Zigbee2MQTT, ramses_cc, rtl_433, custom ESP32 scanners) |
| Zigbee2MQTT | Zigbee network (migrated from ZHA) |
| ESPHome Builder | ESP32 fleet configuration and OTA |
| AppDaemon | Python automations (bin calendar ICS → CalDAV) |
| Node-RED | Supervisory flows (project #3, in progress) |
| Portainer | Container management |
| Headless browser | Portal scraping where no API exists |

## Recorder (trend-log) strategy
- **Exclude** high-churn, low-value entities: BLE scanner lists, flight tracking, link-quality / last-seen / distance / RSSI globs, device trackers, live camera views.
- **Keep 10 days** (`purge_keep_days: 10`).
- **Result:** the database dropped from **60 GB to 1.8 GB**.
- Long-term trends are to move to InfluxDB + Grafana (roadmap). That's the same split as a BMS between short-term controller logs and an archive historian.

## Naming and entity conventions
- Duplicate sources get prefixes (e.g. `climate.rf_*` for RAMSES-II vs cloud Evohome).
- Template sensors and utility meters get a `unique_id`, so they can be managed in the UI.
- Renamed entities leave orphans; delete them after every rename.
