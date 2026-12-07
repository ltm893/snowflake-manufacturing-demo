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
- The Power BI page is done and saved on the Windows PC as `pump-position.pbix`. That file is not committed.
- The report is uploaded to Power BI My workspace as `pump-position`, signed in as `dev@example.onmicrosoft.com`. Publish to web is on, and a public embed code exists. The Pumps page does not use that iframe.
- Power BI Pro and a Fabric F2 capacity are not bought yet. `dliv-web` keeps the report pane empty until an embed-token API is deployed and `PUMPS_EMBED_API_URL` is set.

## Next

Deploy the embed token, then set the Amplify variable and rebuild the `dev` branch. The account, the tenant, and the five settings the token function requires are in [publish-to-dliv.md](publish-to-dliv.md).

Do not change the Snowflake model, do not add parts, and do not write DAX that recomputes demand, available, short, received, or put away.
