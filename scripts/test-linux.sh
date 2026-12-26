#!/bin/sh
# Run inside the vellum-test container with /opt/blood (Linux Blood 0.0.23) and /work (repo).
set -e
export PATH="/opt/blood:$PATH"
chmod +x /opt/blood/blood /opt/blood/blood-dev 2>/dev/null || true
blood --version
blood pkg fetch
blood check
blood test
