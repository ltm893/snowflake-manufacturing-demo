# Power BI flow

Certified numbers stay in Snowflake. Power BI displays them. https://dev.dliv.com shows that report only after a signed-in user asks the token function for an embed token.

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
 pump-position.pbix
 three visuals: Product Position, Short 6, Exceptions
        |
        |  uploaded to the service
        v
 Power BI workspace pumps-demo
 on the Fabric trial capacity
 report pump-position
```

## What a signed-in visitor hits

```
 browser
 https://dev.dliv.com
        |
        |  Cognito sign-in
        v
 Pumps page
 overlay/pumps.html
 pane #pumps-report
        |
        |  overlay/pumps.js
        |  reads pumps.embed_api_url
        |  that value is the Amplify variable PUMPS_EMBED_API_URL
        |
        |  authFetch sends the Cognito token
        v
 API Gateway
 Cognito authorizer puts sub on the event
        |
        v
 token function
 dliv-web scripts/pumpsEmbedToken.mjs
        |
        +-- no Cognito sub -----------------> 401 Sign in required.
        |
        +-- any of the five env vars blank -> 503 The report is not connected.
        |
        |  client credentials
        |  scope https://analysis.windows.net/powerbi/api/.default
        v
 Entra ID
 tenant example.onmicrosoft.com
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

```
 PBI_TENANT_ID      00000000-0000-0000-0000-000000000001
 PBI_CLIENT_ID      00000000-0000-0000-0000-000000000002
 PBI_WORKSPACE_ID   00000000-0000-0000-0000-000000000003
 PBI_REPORT_ID      00000000-0000-0000-0000-000000000004
 PBI_CLIENT_SECRET  function environment only
```

The app is a Member of `pumps-demo`. A call from this PC already returned the report and an embed token. My workspace ids are not used.

## Deployed

```
 GET /pumps/embed
 https://example.execute-api.us-east-1.amazonaws.com/prod/pumps/embed
        |
        |  Cognito authorizer. A call with no sign-in returns 401.
        v
 Amplify dev branch
 PUMPS_EMBED_API_URL is that address
 main does not have the variable
```

The dev branch rebuild succeeded. A signed-in visit to the Pumps page on https://dev.dliv.com shows the certified report. The client secret stays in the Lambda environment.
