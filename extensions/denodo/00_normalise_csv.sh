#!/bin/sh
# Runs before mysql_init.sql (init scripts run in name order).
# Strips Windows line endings: with "\r\n", the \r after a closing quote makes LOAD DATA misread the rows.
set -e
tr -d '\r' < /csv/distribution_centers.csv > /tmp/distribution_centers.csv
