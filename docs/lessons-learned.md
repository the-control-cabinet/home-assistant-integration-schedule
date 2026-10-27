# Lessons Learned Running a ~100-Integration Head-End

[← Back to README](../README.md)

1. **Local first for anything that matters.** Heating, fire/CO, water and Zigbee sensors all run on local paths, and every field system works without HA.
2. **Separate monitoring from command.** Most integrations are read-only. Write access is limited and controlled, especially for plant and life-safety interfaces.
3. **Gateways onto one backbone.** Putting Zigbee, RAMSES-II and SDR receivers on MQTT keeps each protocol isolated, with a common, inspectable bus.
4. **Trend deliberately.** Recording everything filled 60 GB; recording what's useful takes 1.8 GB.
5. **Availability noise is real.** A device dropping in and out can look like a state change and fire automations (an entrance-automation false trigger).
6. **Tune timeouts to the network.** An MQTT keepalive of 15 s caused disconnect cycling; 60 s fixed it.
7. **Identity management matters.** Duplicate `unique_id`s, `_2` suffixes and renames create orphans. Treat entity IDs as part of the schedule.
8. **Cloud has maintenance costs:** re-authentication cycles, rate limits, cookie expiry and API changes. Prefer maintained integrations and local alternatives.
9. **RF planning:** keep Zigbee on a channel clear of the Wi-Fi APs, and keep the coordinator away from USB 3 noise.
10. **Size the head-end for the load.** The Pi was fine until compiles and integrations outgrew its RAM.
