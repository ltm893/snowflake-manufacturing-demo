# Publish the pump report

The Desktop report is done, and a signed-in Pumps page shows the certified report. The Pumps page does not use the public iframe.

## Done

- The report file is `pump-position.pbix` on the machine that built it. It is not committed.
- Workspace `pumps-demo` contains the report `pump-position` and its semantic model, on a Fabric trial capacity. The page shows the certified row, the short of 6, and the exception. An older copy remains in My workspace. The site uses the `pumps-demo` report.
- A public embed code can be kept for a browser check. Do not paste that HTML into the website.
- The Entra app `pumps-embedded` is a Member of `pumps-demo`, the client secret is in the token function's environment, and the workspace issues an embed token.
- Sign-in addresses, the tenant id, the Snowflake server name, and the embed URL stay in local notes. They are not in this file.

Snowflake, if the semantic model asks again: warehouse `MFG_DEMO_WH`. No on-premises gateway.

## What the website actually does

After sign-in, the Pumps page reads an embed API address and embeds the report with the Power BI script. That address comes from an environment variable on the site.

The token function is deployed at `GET /pumps/embed`. The site's dev environment points at that function. The main environment does not. The five values below are in the function environment, not in this repo:

| Name | Value |
| --- | --- |
| `PBI_TENANT_ID` | Local notes only |
| `PBI_CLIENT_ID` | Local notes only |
| `PBI_CLIENT_SECRET` | Function environment only. Do not commit it |
| `PBI_WORKSPACE_ID` | Local notes only |
| `PBI_REPORT_ID` | Local notes only |

The caller must already be signed in. The function refuses a request with no sign-in subject.

## On the page

A signed-in visit to the Pumps page shows the certified report. Leave the Snowflake model unchanged. Do not add DAX that recomputes demand, available, short, received, or put away. The workspace is on a Fabric trial, not a purchased F2 capacity.

## Check after it is on the page

The report reads these figures from the two `RPT` views.

| Surface | What a visitor should see |
| --- | --- |
| Product Position | `GP-10042`, Gear pump 1 in, rev `C`, demand 22, available 16, short 6, received 20, put away 16, receipt gap 4 |
| Short | 6 |
| Exceptions | `88102`, demand 5, QA hold 20, `NO_APPROVED_CROSSWALK, QA_HOLD` |
