#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONNECTION="${SNOWFLAKE_CONNECTION:-mfg_demo}"
# Unquoted warehouse names are stored in uppercase.
WAREHOUSE="$(printf '%s' "${SNOWFLAKE_WAREHOUSE:-MFG_DEMO_WH}" | tr '[:lower:]' '[:upper:]')"

if ! command -v snow >/dev/null 2>&1; then
  echo "Snowflake CLI (snow) is not on PATH. Install it, then rerun this script." >&2
  exit 1
fi

if [[ ! "$WAREHOUSE" =~ ^[A-Z_][A-Z0-9_]*$ ]]; then
  echo "Warehouse name must be letters, numbers, and underscores: ${WAREHOUSE}" >&2
  exit 1
fi

files=(
  00_setup.sql
  10_raw.sql
  20_staging.sql
  30_profile.sql
  40_mdm.sql
  50_edw.sql
  60_lineage.sql
  70_reconcile.sql
  80_reporting.sql
  90_assert.sql
)

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

# One Snowflake session for the warehouse check and the demo SQL, so the
# browser login happens once. CREATE IF NOT EXISTS prints whether the
# warehouse was created or already existed.
cat > "$tmp" <<EOF
CREATE WAREHOUSE IF NOT EXISTS ${WAREHOUSE}
  WAREHOUSE_SIZE = XSMALL
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Northline Components data-governance demo';
USE WAREHOUSE ${WAREHOUSE};
EOF

for file in "${files[@]}"; do
  printf '\n-- %s\n' "$file" >> "$tmp"
  cat "$ROOT/sql/${file}" >> "$tmp"
  printf '\n' >> "$tmp"
done

echo "Deploying database MFG_DG_DEMO on warehouse ${WAREHOUSE} using connection ${CONNECTION}."
echo "Snowflake prints whether ${WAREHOUSE} was created or already existed."
snow sql -c "$CONNECTION" -f "$tmp"

echo "Deploy finished. Query RPT.PRODUCT_POSITION, RPT.EXCEPTION_QUEUE, and GOV.RECONCILIATION."
