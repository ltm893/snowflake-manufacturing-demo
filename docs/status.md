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
- The Power BI page is done and saved as `pump-position.pbix`. That file is not committed. It has three visuals: Product Position, a Short card, and Exceptions.
- The report the site uses is `pump-position` in workspace `pumps-demo`, on a Fabric trial capacity. An older copy remains in My workspace. A public embed code exists for a browser check. The Pumps page does not use that iframe.
- The Entra app `pumps-embedded` is a Member of `pumps-demo`. Sign-in addresses, tenant ids, and the embed endpoint stay in local notes. The client secret stays in the function environment and is not committed.
- A signed-in visit to the Pumps page shows the certified report. A visitor sees the product row, Short 6, and the 88102 exception.
- `GET /pumps/embed` issues the embed token after sign-in. The site's dev environment points at that function. The address is not in this file.

## Next

The embed is working. Leave the Snowflake model unchanged. Do not add parts, and do not write DAX that recomputes demand, available, short, received, or put away.

The workspace is on a Fabric trial, not a purchased F2 capacity. The embed lasts for the rest of that trial.
