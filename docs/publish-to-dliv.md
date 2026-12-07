# Publish the pump report to dliv.com

The Desktop page is done, and the report is in Power BI. https://dev.dliv.com does not show it yet. The Pumps page does not use the public iframe.

## Done

- The report file on the Windows PC is `pump-position.pbix`. It is not committed.
- Power BI is signed in as `dev@example.onmicrosoft.com`. The personal account `user@example.net` cannot sign in to Power BI.
- The Entra tenant is `example.onmicrosoft.com`. Tenant id `00000000-0000-0000-0000-000000000001`.
- My workspace contains the report `pump-position` and its semantic model. The imported page shows the certified row, the short of 6, and the exception.
- Tenant settings: **Publish to web** is enabled for the whole organization, including new embed codes. **Block Public Internet Access** is disabled.
- A public embed code was created. Keep it for a browser check. Do not paste that HTML into the website.

Snowflake, if the semantic model asks again: server `example.snowflakecomputing.com`, warehouse `MFG_DEMO_WH`. No on-premises gateway.

## What the website actually does

Repo `dliv-web`, branch that deploys https://dev.dliv.com. The pane is `#pumps-report` in `overlay/pumps.html`. After sign-in, `overlay/pumps.js` reads `pumps.embed_api_url` and embeds the report with the Power BI script. That address comes from the Amplify variable `PUMPS_EMBED_API_URL`. While it is blank, the page says the report is not connected.

`scripts/pumpsEmbedToken.mjs` is the token function. It is not deployed. This repo does not create AWS stacks. The function returns 503 until all five of these are set:

| Name | Value |
| --- | --- |
| `PBI_TENANT_ID` | `00000000-0000-0000-0000-000000000001` |
| `PBI_CLIENT_ID` | Entra app id, not created yet |
| `PBI_CLIENT_SECRET` | That app's secret. Do not commit it |
| `PBI_WORKSPACE_ID` | Workspace that holds `pump-position`. My workspace has its own id |
| `PBI_REPORT_ID` | The `pump-position` report id, from the open report URL |

The caller must already be signed in. The function refuses a request with no Cognito `sub`.

## Next, before Amplify

Amplify is the last step. Setting `PUMPS_EMBED_API_URL` before the function has a URL does nothing.

1. Buy Power BI Pro for `dev@example.onmicrosoft.com`, and a Fabric F2 capacity. Put the workspace that holds `pump-position` on that capacity. A free My workspace can hold the uploaded report. It will not issue the embed token this site asks for.
2. In Entra, register an app. Grant it Power BI service permission. Create a client secret. Allow service principals to use Power BI, and add the app to the workspace.
3. Deploy `scripts/pumpsEmbedToken.mjs` with the five values above. Confirm a signed-in call returns `reportId`, `embedUrl`, and `accessToken`.
4. On the Amplify `dev` branch, set `PUMPS_EMBED_API_URL` to that function's URL and rebuild. That rebuild is what updates https://dev.dliv.com.

Leave the Snowflake model unchanged. Do not add DAX that recomputes demand, available, short, received, or put away.

## Check after it is on the page

The report reads these figures from the two `RPT` views.

| Surface | What a visitor should see |
| --- | --- |
| Product Position | `GP-10042`, Gear pump 1 in, rev `C`, demand 22, available 16, short 6, received 20, put away 16, receipt gap 4 |
| Short | 6 |
| Exceptions | `88102`, demand 5, QA hold 20, `NO_APPROVED_CROSSWALK, QA_HOLD` |
