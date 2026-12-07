# Status

Interview demo for one physical part: a 1-inch gear pump, revision C, golden id `GP-10042`. The plants and the supplier do not share one name for that pump, and Cleveland counts cases while Austin counts single pumps. Snowflake agrees the names, turns every count into single pumps, and shows what was left out. Power BI only displays those certified numbers. It does not recalculate them.

## Certified numbers

`MFG_DG_DEMO.RPT.PRODUCT_POSITION` has one row:

| Item | Revision | Demand | Available | Short | Received | Put away | Receipt gap |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GP-10042 | C | 22 | 16 | 6 | 20 | 16 | 4 |

`MFG_DG_DEMO.RPT.EXCEPTION_QUEUE` has the row that was left out:

| Item | Demand | QA hold | Reasons |
| --- | --- | --- | --- |
| 88102 | 5 | 20 | NO_APPROVED_CROSSWALK, QA_HOLD |

## Where the work stands

- The Snowflake demo is built, loaded, and pushed on branch `dev`.
- Power BI Desktop on the Windows PC is connected to Snowflake. Both reporting views are imported.
- The report page is started and still being learned. Save it on the PC as `pump-position.pbix`. That file stays on the PC and is not committed.
- Power BI Pro and a Fabric F2 capacity are not bought yet. Other people cannot see the report until it is published and embedded on the Pumps page.
- The Pumps page in the separate website repo already lists the RAW query tasks. Its report pane stays empty until the published report is connected.

## Next

Learn Power BI on `pump-position.pbix`. The page is done when the pump row and the short of 6 are easy to read. After that, publish, then embed. The steps are in [publish-to-dliv.md](publish-to-dliv.md).

Until then, do not change the Snowflake model, do not add parts, and do not write DAX that recomputes demand, available, short, received, or put away.
