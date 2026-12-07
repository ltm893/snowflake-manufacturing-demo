# Publish the pump report to dliv.com

The Desktop page is done. Publishing it, then connecting that published report to the Pumps page, is what lets someone other than you see the short of 6.

The report is not the blocker. Power BI Pro and a Fabric F2 capacity are not bought. A free account can keep the file in My workspace. It cannot share the report or place it on dliv.com for other people.

The file stays on the PC and is not committed:

`pump-position.pbix`

## Do these in order

1. **Save.** In Power BI Desktop, save that pbix path.
2. **Buy Pro.** Use the Microsoft account signed into Desktop. Pro can publish to a workspace other people can reach. Free stops at My workspace.
3. **Make a workspace.** In [app.powerbi.com](https://app.powerbi.com), choose Workspaces, then New. Name it for this demo. Leave it on Pro capacity unless you choose the private embed below.
4. **Publish.** In Desktop, Home, Publish. Sign in with that same account, pick the new workspace, then open the report in the service. Confirm the three visuals.
5. **Re-enter Snowflake.** Desktop passwords do not travel with Publish. On the semantic model, open Settings, then Data source credentials. Enter the Snowflake user and password for `example.snowflakecomputing.com` and warehouse `MFG_DEMO_WH`. Snowflake is in the cloud, so no on-premises gateway.
6. **Connect the Pumps page.** The page already lists the RAW query tasks. Its report pane stays empty until this published report is connected. Pick one path below.

## How the report gets onto dliv.com

Both paths start after step 5. The public iframe is enough for this synthetic demo. The private embed is the plan already written in [status.md](status.md), and it is the one that needs Fabric F2.

### Public iframe, Pro only

In the service report, open File, Embed report, Publish to web, and create the embed code. Paste that iframe into the empty report pane on the Pumps page.

The Power BI admin setting Publish to web must be allowed. Anyone with the iframe can see the report, with no Power BI login. That is acceptable here because the rows are synthetic. Skip Fabric F2 on this path.

### Private embed, Pro plus Fabric F2

Buy an F2 capacity and assign this workspace to it. Register an Entra app, generate an embed token for the report, and load the report with the Power BI JavaScript client in the Pumps page pane.

Visitors of dliv.com do not need their own Pro license. The report is not a public link.

Leave the Snowflake model unchanged, and do not add DAX that recomputes demand, available, short, received, or put away.

## Check after it is on the page

The site must show these certified figures. The report reads them from the two `RPT` views. It does not recompute them.

| Surface | What a visitor should see |
| --- | --- |
| Product Position | `GP-10042`, Gear pump 1 in, rev `C`, demand 22, available 16, short 6, received 20, put away 16, receipt gap 4 |
| Short | 6 |
| Exceptions | `88102`, demand 5, QA hold 20, `NO_APPROVED_CROSSWALK, QA_HOLD` |
