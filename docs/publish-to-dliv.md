# Publish the pump report to dliv.com

The Desktop page is done, and the signed-in Pumps page on https://dev.dliv.com shows the certified report. The Pumps page does not use the public iframe.

## Done

- The report file on the Windows PC is `pump-position.pbix`. It is not committed.
- Power BI is signed in as `dev@example.onmicrosoft.com`. The personal account `user@example.net` cannot sign in to Power BI.
- The Entra tenant is `example.onmicrosoft.com`. Tenant id `00000000-0000-0000-0000-000000000001`.
- Workspace `pumps-demo` contains the report `pump-position` and its semantic model, on the Fabric trial capacity. The page shows the certified row, the short of 6, and the exception. An older copy remains in My workspace. The site uses the `pumps-demo` report.
- Tenant settings: **Publish to web** is enabled for the whole organization, including new embed codes. **Block Public Internet Access** is disabled.
- A public embed code was created. Keep it for a browser check. Do not paste that HTML into the website.
- The Microsoft side of the embed is done. The Entra app `pumps-embedded` is a Member of `pumps-demo`, the client secret is in the Lambda environment, and the workspace issues an embed token.

Snowflake, if the semantic model asks again: server `example.snowflakecomputing.com`, warehouse `MFG_DEMO_WH`. No on-premises gateway.

## What the website actually does

Repo `dliv-web`, branch `dev`, deploys https://dev.dliv.com. The pane is `#pumps-report` in `overlay/pumps.html`. After sign-in, `overlay/pumps.js` reads `pumps.embed_api_url` and embeds the report with the Power BI script. That address comes from the Amplify variable `PUMPS_EMBED_API_URL`.

The token function is deployed. `token-function` serves it at `GET /pumps/embed` on `https://example.execute-api.us-east-1.amazonaws.com/prod/pumps/embed`. The Amplify `dev` branch sets `PUMPS_EMBED_API_URL` to that address. `main` does not. The source of the function is `dliv-web/scripts/pumpsEmbedToken.mjs`. The five values below are in the Lambda environment:

| Name | Value |
| --- | --- |
| `PBI_TENANT_ID` | `00000000-0000-0000-0000-000000000001` |
| `PBI_CLIENT_ID` | `00000000-0000-0000-0000-000000000002` |
| `PBI_CLIENT_SECRET` | Created on the PC. Do not commit it |
| `PBI_WORKSPACE_ID` | `00000000-0000-0000-0000-000000000003` |
| `PBI_REPORT_ID` | `00000000-0000-0000-0000-000000000004` |

The caller must already be signed in. The function refuses a request with no Cognito `sub`.

## On the page

A signed-in visit to the Pumps page shows the certified report. Leave the Snowflake model unchanged. Do not add DAX that recomputes demand, available, short, received, or put away. The workspace is on the Fabric trial, not a purchased F2 capacity.

## Check after it is on the page

The report reads these figures from the two `RPT` views.

| Surface | What a visitor should see |
| --- | --- |
| Product Position | `GP-10042`, Gear pump 1 in, rev `C`, demand 22, available 16, short 6, received 20, put away 16, receipt gap 4 |
| Short | 6 |
| Exceptions | `88102`, demand 5, QA hold 20, `NO_APPROVED_CROSSWALK, QA_HOLD` |
