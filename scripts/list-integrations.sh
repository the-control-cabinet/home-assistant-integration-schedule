#!/bin/sh
# Export the live integration list from Home Assistant (run in the Terminal/SSH add-on).
# Output: domain | title | state | disabled_by  -> paste into data/integration-schedule.csv to keep it current.
jq -r '.data.entries[] | [.domain, .title, (.state // ""), (.disabled_by // "")] | @tsv' \
  /config/.storage/core.config_entries | sort
echo
echo "Count by domain:"
jq -r '.data.entries[].domain' /config/.storage/core.config_entries | sort | uniq -c | sort -rn
