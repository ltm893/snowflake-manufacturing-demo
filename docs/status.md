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
- The Power BI page is done and saved on the Windows PC as `pump-position.pbix`. That file is not committed. It has three visuals: Product Position, a Short card, and Exceptions.
- The report is uploaded to Power BI My workspace as `pump-position`, signed in as `dev@example.onmicrosoft.com`. Publish to web is on, and a public embed code exists. The Pumps page does not use that iframe.
- An Entra app for the embed now exists. Its client id, workspace id, and report id are in [publish-to-dliv.md](publish-to-dliv.md). The client secret stays on the PC and is not committed.
- Power BI Pro and a Fabric F2 capacity are not bought yet. `dliv-web` keeps the report pane empty until `scripts/pumpsEmbedToken.mjs` is deployed and `PUMPS_EMBED_API_URL` is set. That file does not deploy an AWS stack. The secret is a function setting, not an Amplify variable, and it is not written into the HTML.

## Next

Finish the embed on the PC, where the Entra app and the secret already are.

1. Add the app as a member of the Power BI workspace, and put that workspace on a Fabric capacity. A free My workspace can hold the uploaded report. It does not issue the embed token this site asks for.
2. Deploy the token function with the five values in its environment. Confirm a signed-in call returns `reportId`, `embedUrl`, and `accessToken`.
3. On the Amplify `dev` branch, set `PUMPS_EMBED_API_URL` to that function's URL and rebuild. That rebuild updates https://dev.dliv.com.

Do not change the Snowflake model, do not add parts, and do not write DAX that recomputes demand, available, short, received, or put away.
