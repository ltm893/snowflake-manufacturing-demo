# Power BI flow

Certified numbers stay in Snowflake. Power BI displays them. The signed-in Pumps page shows that report only after a signed-in user asks the token function for an embed token.

The public "Publish to web" iframe is a separate link. The Pumps page does not use it.

## Data, already loaded

```
 plants and supplier
 names differ, Cleveland counts cases, Austin counts eaches
        |
        v
 Snowflake
 database MFG_DG_DEMO
 warehouse MFG_DEMO_WH
        |
        +-- RPT.PRODUCT_POSITION
        |     GP-10042  rev C
        |     demand 22  available 16  short 6
        |     received 20  put away 16  receipt gap 4
        |
        +-- RPT.EXCEPTION_QUEUE
              88102
              demand 5  QA hold 20
              NO_APPROVED_CROSSWALK, QA_HOLD
        |
        |  Power BI Import. The report does not recompute these in DAX.
        v
 Power BI Desktop
 pump-position.pbix, kept on the machine that built it
 three visuals: Product Position, Short 6, Exceptions
        |
        |  uploaded to the service
        v
 Power BI workspace pumps-demo
 on a Fabric trial capacity
 report pump-position
```

## What a signed-in visitor hits

```
 browser
 signed-in Pumps page
        |
        |  sign-in
        v
 Pumps page
 pane #pumps-report
        |
        |  page script
        |  reads the embed API address
        |  that value is an environment variable on the site
        |
        |  the request sends the sign-in token
        v
 API Gateway
 authorizer puts the sign-in subject on the event
        |
        v
 token function
        |
        +-- no sign-in subject -----------> 401 Sign in required.
        |
        +-- any of the five env vars blank -> 503 The report is not connected.
        |
        |  client credentials
        |  scope https://analysis.windows.net/powerbi/api/.default
        v
 Entra ID
 app pumps-embedded
        |
        |  Azure AD access token
        v
 Power BI REST
 GET  /groups/{workspace}/reports/{report}
 POST /groups/{workspace}/reports/{report}/GenerateToken
      body { "accessLevel": "View" }
        |
        |  reportId, embedUrl, accessToken
        v
 browser
 powerbi-client embeds the report in #pumps-report
 TokenType.Embed
 filters and page navigation hidden
```

## Ids the token function uses

The function environment holds `PBI_TENANT_ID`, `PBI_CLIENT_ID`, `PBI_WORKSPACE_ID`, `PBI_REPORT_ID`, and `PBI_CLIENT_SECRET`. The secret stays in that environment. The other four values stay in local notes. None of them are in this file.

The app is a Member of `pumps-demo`.

## Deployed

```
 GET /pumps/embed
        |
        |  authorizer. A call with no sign-in returns 401.
        v
 site dev environment
 the embed API address is set there
 the main environment does not have the variable
```

A signed-in visit to the Pumps page shows the certified report. The client secret stays in the function environment.
