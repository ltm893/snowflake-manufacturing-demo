# Northline Components data-governance demo

Northline Components is a fictitious company used in this demo. The demo was built to understand data governance in manufacturing, and to work with Snowflake and Power BI.

We are working with one product, a gear pump, `GP-10042`. It is mapped from ERP and a supplier file through MDM into an enterprise warehouse and a certified report row.

The plants and the supplier do not share one name for that pump, and Cleveland counts cases while Austin counts single pumps. The work is to agree which names are the same pump, turn every count into single pumps, and show what was left out: an old item number that was never approved, pumps quality has not released, and a delivery that has arrived but is not on the shelf yet.

Manufacturing words, abbreviations, the tie-out, and what the validation queries return are in [docs/layers.md](docs/layers.md), [docs/glossary.md](docs/glossary.md), [docs/tie-out.md](docs/tie-out.md), and [docs/validation.md](docs/validation.md). A diagram of each schema starts at [docs/schema-raw.md](docs/schema-raw.md).

Certified result the deploy must reproduce:

- Open demand 22 EA. Available inventory 16 EA. Short 6 EA.
- Receipts 20 EA. Put away 16 EA. Timing gap 4 EA.
- Legacy ERP item `88102` stays in the exception queue: 5 EA of demand and 20 EA on QA hold, with no approved crosswalk.

## Run

Install the [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/index) (`snow`).

Add a local connection named `mfg_demo`. Use [connections.toml.example](connections.toml.example) as the shape. Put the real file in `~/.snowflake/connections.toml`, with a warehouse and a role that can create a database. Do not commit that file.

```bash
./scripts/deploy.sh
```

The script uses one Snowflake session. It creates X-Small warehouse `MFG_DEMO_WH` when that name is missing, prints whether the warehouse was created or already existed, then drops and recreates only the database `MFG_DG_DEMO`. Approve the browser login once. To use another connection or an existing warehouse:

```bash
SNOWFLAKE_CONNECTION=my_connection SNOWFLAKE_WAREHOUSE=MY_WH ./scripts/deploy.sh
```

## Interview queries

What each result means is in [docs/validation.md](docs/validation.md).

```sql
SELECT * FROM MFG_DG_DEMO.RPT.PRODUCT_POSITION;

SELECT * FROM MFG_DG_DEMO.RPT.EXCEPTION_QUEUE;

SELECT sort_order, check_name, raw_picture, certified_result, residual
FROM MFG_DG_DEMO.GOV.RECONCILIATION
ORDER BY sort_order;
```

Supporting catalogs, if the conversation goes there:

```sql
SELECT * FROM MFG_DG_DEMO.GOV.LAYER_CATALOG ORDER BY sort_order;
SELECT * FROM MFG_DG_DEMO.GOV.DATA_MAPPING;
SELECT * FROM MFG_DG_DEMO.GOV.PROFILE_RESULT;
SELECT * FROM MFG_DG_DEMO.GOV.LINEAGE_EDGE ORDER BY path_name, step_no;
SELECT * FROM MFG_DG_DEMO.GOV.DQ_EXCEPTION;
```

## Power BI

Power BI displays the certified views. It does not recompute them. Connect only to `RPT.PRODUCT_POSITION` and `RPT.EXCEPTION_QUEUE`. Do not re-derive demand, available, short, received, or putaway in DAX.

A signed-in visit to the Pumps page on https://dev.dliv.com shows that report: the product row, the short of 6, and the `88102` exception. The same page walks the RAW files first. The report file stays on the PC and is not in this repo.

How the numbers move from Snowflake to that page is in [docs/powerbi-flow.md](docs/powerbi-flow.md). Where the work stands is in [docs/status.md](docs/status.md). The workspace is on a Fabric trial, so the embed lasts for the rest of that trial.
