-- Certified report. Measures are defined here, not re-derived by a later BI tool.
-- The sixth tie-out row compares this view with the facts.

CREATE OR REPLACE VIEW MFG_DG_DEMO.RPT.PRODUCT_POSITION AS
WITH demand AS (
    SELECT
        golden_item_id,
        SUM(qty_ea) AS demand_ea
    FROM MFG_DG_DEMO.EDW.FACT_ORDER_LINE
    WHERE golden_item_id IS NOT NULL
    GROUP BY golden_item_id
),
inventory AS (
    SELECT
        golden_item_id,
        SUM(qty_ea) AS available_ea
    FROM MFG_DG_DEMO.EDW.FACT_INVENTORY_SNAPSHOT
    WHERE golden_item_id IS NOT NULL
      AND stock_status = 'AVAILABLE'
    GROUP BY golden_item_id
),
receipts AS (
    SELECT
        golden_item_id,
        SUM(receipt_qty_ea) AS received_ea,
        SUM(IFF(putaway_status = 'PUT_AWAY', putaway_qty_ea, 0)) AS putaway_ea
    FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
    WHERE golden_item_id IS NOT NULL
    GROUP BY golden_item_id
)
SELECT
    product.golden_item_id,
    product.product_name,
    product.revision,
    demand.demand_ea,
    inventory.available_ea,
    demand.demand_ea - inventory.available_ea AS short_ea,
    receipts.received_ea,
    receipts.putaway_ea,
    receipts.received_ea - receipts.putaway_ea AS receipt_gap_ea
FROM MFG_DG_DEMO.EDW.DIM_PRODUCT AS product
JOIN demand
    ON demand.golden_item_id = product.golden_item_id
JOIN inventory
    ON inventory.golden_item_id = product.golden_item_id
JOIN receipts
    ON receipts.golden_item_id = product.golden_item_id;

CREATE OR REPLACE VIEW MFG_DG_DEMO.RPT.EXCEPTION_QUEUE AS
WITH quantities AS (
    SELECT
        source_item_no,
        SUM(IFF(source_object = 'STG.ERP_SALES_ORDER_LINE', qty_ea, 0)) AS demand_ea,
        SUM(IFF(
            source_object = 'STG.ERP_INVENTORY_SNAPSHOT' AND reason_code = 'QA_HOLD',
            qty_ea,
            0
        )) AS qa_hold_ea
    FROM MFG_DG_DEMO.GOV.DQ_EXCEPTION
    GROUP BY source_item_no
),
reasons AS (
    SELECT DISTINCT
        source_item_no,
        reason_code
    FROM MFG_DG_DEMO.GOV.DQ_EXCEPTION
)
SELECT
    quantities.source_item_no,
    quantities.demand_ea,
    quantities.qa_hold_ea,
    LISTAGG(reasons.reason_code, ', ') WITHIN GROUP (ORDER BY reasons.reason_code) AS reason_codes
FROM quantities
JOIN reasons
    ON reasons.source_item_no = quantities.source_item_no
GROUP BY
    quantities.source_item_no,
    quantities.demand_ea,
    quantities.qa_hold_ea;

INSERT INTO MFG_DG_DEMO.GOV.RECONCILIATION (
    sort_order,
    check_name,
    raw_picture,
    certified_result,
    residual
)
WITH edw AS (
    SELECT
        (
            SELECT COALESCE(SUM(qty_ea), 0)
            FROM MFG_DG_DEMO.EDW.FACT_ORDER_LINE
            WHERE golden_item_id IS NOT NULL
        ) AS demand_ea,
        (
            SELECT COALESCE(SUM(qty_ea), 0)
            FROM MFG_DG_DEMO.EDW.FACT_INVENTORY_SNAPSHOT
            WHERE golden_item_id IS NOT NULL
              AND stock_status = 'AVAILABLE'
        ) AS available_ea,
        (
            SELECT COALESCE(SUM(receipt_qty_ea), 0)
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS received_ea,
        (
            SELECT COALESCE(SUM(IFF(putaway_status = 'PUT_AWAY', putaway_qty_ea, 0)), 0)
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS putaway_ea
)
SELECT
    6,
    'Report vs warehouse',
    IFF(
        rpt.demand_ea = edw.demand_ea
        AND rpt.available_ea = edw.available_ea
        AND rpt.short_ea = edw.demand_ea - edw.available_ea
        AND rpt.received_ea = edw.received_ea
        AND rpt.putaway_ea = edw.putaway_ea
        AND rpt.receipt_gap_ea = edw.received_ea - edw.putaway_ea,
        '—',
        'RPT and EDW differ'
    ),
    IFF(
        rpt.demand_ea = edw.demand_ea
        AND rpt.available_ea = edw.available_ea
        AND rpt.short_ea = edw.demand_ea - edw.available_ea
        AND rpt.received_ea = edw.received_ea
        AND rpt.putaway_ea = edw.putaway_ea
        AND rpt.receipt_gap_ea = edw.received_ea - edw.putaway_ea,
        'Report total = EDW total',
        'Report total differs from EDW'
    ),
    'Power BI, later, has to match this row'
FROM MFG_DG_DEMO.RPT.PRODUCT_POSITION AS rpt
CROSS JOIN edw;
