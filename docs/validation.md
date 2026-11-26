# Validation queries

Run these after deploy, with warehouse `MFG_DEMO_WH` selected. They read the certified report, the exception queue, the tie-out, and an independent recount from the facts. The numbers below are the ones the deploy must reproduce for golden product `GP-10042`.

```sql
USE WAREHOUSE MFG_DEMO_WH;
```

## Published position

```sql
SELECT *
FROM MFG_DG_DEMO.RPT.PRODUCT_POSITION;
```

One row. This is the number the business is allowed to publish. Power BI, later, has to match this row and must not re-derive the measures.

| Column | Expected | What it means |
| --- | --- | --- |
| `GOLDEN_ITEM_ID` | `GP-10042` | The approved product id. Plant item numbers are not the report grain. |
| `PRODUCT_NAME` | Gear pump 1 in | The golden product name. |
| `REVISION` | `C` | The engineering revision on the golden record. |
| `DEMAND_EA` | 22 | Open orders that matched the crosswalk, converted to eaches. 10 EA at Austin plus 3 CS at Cleveland (3 × 4 = 12). |
| `AVAILABLE_EA` | 16 | On-hand quantity that matched the crosswalk and has status Available, in eaches. 8 EA at Austin plus 2 CS at Cleveland (2 × 4 = 8). |
| `SHORT_EA` | 6 | `DEMAND_EA` minus `AVAILABLE_EA`. How many eaches of this product are still short. |
| `RECEIVED_EA` | 20 | Supplier receipts for `ACME-77` that matched the crosswalk, in eaches. 16 EA put away plus 4 EA not yet put away. |
| `PUTAWAY_EA` | 16 | The part of the receipt that was placed on the shelf. 4 CS of `44018-CS` converts to 16 EA. |
| `RECEIPT_GAP_EA` | 4 | `RECEIVED_EA` minus `PUTAWAY_EA`. Received, not yet on the shelf. That gap is timing. |

The 5 EA of demand and the 20 EA on QA hold for legacy item `88102` are absent here. That item has no approved crosswalk, so it cannot be published on `GP-10042`.

## Exception queue

```sql
SELECT *
FROM MFG_DG_DEMO.RPT.EXCEPTION_QUEUE;
```

One row. These quantities are real in the source extract and are withheld from the certified position.

| Column | Expected | What it means |
| --- | --- | --- |
| `SOURCE_ITEM_NO` | `88102` | The legacy plant item that never joined the golden product. |
| `DEMAND_EA` | 5 | Open order quantity on that item, already converted to eaches. |
| `QA_HOLD_EA` | 20 | On-hand quantity on that item with status QA hold. Quality has not released it, so it is not available. |
| `REASON_CODES` | `NO_APPROVED_CROSSWALK, QA_HOLD` | Both defects on the same item. No approved match, and the stock is on hold. |

## Tie-out

```sql
SELECT sort_order, check_name, raw_picture, certified_result, residual
FROM MFG_DG_DEMO.GOV.RECONCILIATION
ORDER BY sort_order;
```

Six rows. This is the [tie-out](tie-out.md) calculated from the facts, not a hand-typed copy. Deploy fails if the text drifts.

| Column | What it means |
| --- | --- |
| `CHECK_NAME` | Which comparison this row defends: product keys, open demand, on-hand, position, inbound supply, or report vs warehouse. |
| `RAW_PICTURE` | The source quantities before the crosswalk, the case-to-each conversion, and the Available-only rule. Mixed units sit in this column on purpose. |
| `CERTIFIED_RESULT` | The publishable result after those rules. |
| `RESIDUAL` | Why the raw picture and the certified result differ. A missing crosswalk, a unit conversion, a QA hold, and a receipt that is not on the shelf are different residuals. |

Read the six certified results in order: `1 golden product, GP-10042`, `22 EA`, `16 EA available`, `Short 6 EA (22 − 16)`, `16 EA put on the shelf`, `Report total = EDW total`.

## Report versus facts

```sql
WITH facts AS (
    SELECT
        (SELECT SUM(qty_ea) FROM MFG_DG_DEMO.EDW.FACT_ORDER_LINE
         WHERE golden_item_id IS NOT NULL) AS demand_ea,
        (SELECT SUM(qty_ea) FROM MFG_DG_DEMO.EDW.FACT_INVENTORY_SNAPSHOT
         WHERE golden_item_id IS NOT NULL AND stock_status = 'AVAILABLE') AS available_ea,
        (SELECT SUM(receipt_qty_ea) FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
         WHERE golden_item_id IS NOT NULL) AS received_ea,
        (SELECT SUM(IFF(putaway_status = 'PUT_AWAY', putaway_qty_ea, 0))
         FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
         WHERE golden_item_id IS NOT NULL) AS putaway_ea
)
SELECT
    rpt.demand_ea,
    facts.demand_ea AS fact_demand_ea,
    rpt.available_ea,
    facts.available_ea AS fact_available_ea,
    rpt.received_ea,
    facts.received_ea AS fact_received_ea,
    rpt.putaway_ea,
    facts.putaway_ea AS fact_putaway_ea
FROM MFG_DG_DEMO.RPT.PRODUCT_POSITION AS rpt
CROSS JOIN facts;
```

One row. Each report column must equal the fact column beside it: 22 and 22, 16 and 16, 20 and 20, 16 and 16.

The `facts` side does not read `RPT.PRODUCT_POSITION`. It sums the enterprise facts again, with the same filters the report uses: a golden item id is required, and available inventory also requires status Available. When the pairs match, the published number and the warehouse number are the same number.
