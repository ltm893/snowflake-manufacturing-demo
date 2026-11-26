-- Tie-out rows calculated from staging and the facts.
-- The report-vs-warehouse row is inserted in 80_reporting.sql, after the report view exists.
-- Sentences are assembled from measured quantities. docs/tie-out.md is the contract.

INSERT INTO MFG_DG_DEMO.GOV.RECONCILIATION (
    sort_order,
    check_name,
    raw_picture,
    certified_result,
    residual
)
WITH measures AS (
    SELECT
        (SELECT COUNT(*) FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER) AS erp_items,
        (SELECT COUNT(*) FROM MFG_DG_DEMO.STG.SUPPLIER_PART) AS supplier_parts,
        (SELECT COUNT(*) FROM MFG_DG_DEMO.MDM.GOLDEN_PRODUCT) AS golden_count,
        (
            SELECT LISTAGG(golden_item_id, ', ') WITHIN GROUP (ORDER BY golden_item_id)
            FROM MFG_DG_DEMO.MDM.GOLDEN_PRODUCT
        ) AS golden_item_ids,
        (
            SELECT LISTAGG(items.plant_name || ' item ' || items.item_no, ', ')
                   WITHIN GROUP (ORDER BY items.item_no)
            FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER AS items
            LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
                ON xref.source_system = 'ERP'
               AND xref.source_item_no = items.item_no
               AND xref.match_status = 'APPROVED'
            WHERE xref.golden_item_id IS NULL
        ) AS unmatched_item_label,
        (
            SELECT COUNT(*)
            FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER AS items
            LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
                ON xref.source_system = 'ERP'
               AND xref.source_item_no = items.item_no
               AND xref.match_status = 'APPROVED'
            WHERE xref.golden_item_id IS NULL
        ) AS unmatched_item_count,
        (
            SELECT COUNT(*)
            FROM (
                SELECT order_uom AS uom FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE
                UNION
                SELECT qty_uom FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT
            ) AS source_uom
        ) AS distinct_source_uoms,
        (
            SELECT LISTAGG(TO_VARCHAR(order_qty) || ' ' || order_uom, ' + ')
                   WITHIN GROUP (ORDER BY order_no, line_no)
            FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE
        ) AS demand_raw,
        (
            SELECT CAST(COALESCE(SUM(qty_ea), 0) AS NUMBER(38, 0))
            FROM MFG_DG_DEMO.EDW.FACT_ORDER_LINE
            WHERE golden_item_id IS NOT NULL
        ) AS demand_ea,
        (
            SELECT LISTAGG(
                       TO_VARCHAR(orders.order_qty) || ' CS converts to '
                       || TO_VARCHAR(CAST(orders.order_qty * uom.conversion_factor AS NUMBER(38, 0)))
                       || ' EA',
                       '; '
                   ) WITHIN GROUP (ORDER BY orders.order_no)
            FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE AS orders
            JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
                ON uom.from_uom = orders.order_uom
               AND uom.to_uom = 'EA'
            WHERE orders.order_uom = 'CS'
        ) AS demand_cs_phrase,
        (
            SELECT LISTAGG(
                       TO_VARCHAR(CAST(orders.order_qty * uom.conversion_factor AS NUMBER(38, 0)))
                       || ' EA on ' || orders.item_no || ' stays in the exception queue',
                       '; '
                   ) WITHIN GROUP (ORDER BY orders.order_no)
            FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE AS orders
            JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
                ON uom.from_uom = orders.order_uom
               AND uom.to_uom = 'EA'
            LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
                ON xref.source_system = 'ERP'
               AND xref.source_item_no = orders.item_no
               AND xref.match_status = 'APPROVED'
            WHERE xref.golden_item_id IS NULL
        ) AS unmatched_demand_phrase,
        (
            SELECT LISTAGG(TO_VARCHAR(on_hand_qty) || ' ' || qty_uom, ' + ')
                   WITHIN GROUP (ORDER BY plant_code, item_no)
            FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT
        ) AS inventory_raw,
        (
            SELECT CAST(COALESCE(SUM(qty_ea), 0) AS NUMBER(38, 0))
            FROM MFG_DG_DEMO.EDW.FACT_INVENTORY_SNAPSHOT
            WHERE golden_item_id IS NOT NULL
              AND stock_status = 'AVAILABLE'
        ) AS available_ea,
        (
            SELECT LISTAGG(
                       TO_VARCHAR(inventory.on_hand_qty) || ' CS converts to '
                       || TO_VARCHAR(CAST(inventory.on_hand_qty * uom.conversion_factor AS NUMBER(38, 0)))
                       || ' EA',
                       '; '
                   ) WITHIN GROUP (ORDER BY inventory.plant_code, inventory.item_no)
            FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT AS inventory
            JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
                ON uom.from_uom = inventory.qty_uom
               AND uom.to_uom = 'EA'
            WHERE inventory.qty_uom = 'CS'
        ) AS inventory_cs_phrase,
        (
            SELECT LISTAGG(
                       TO_VARCHAR(CAST(inventory.on_hand_qty * uom.conversion_factor AS NUMBER(38, 0)))
                       || ' EA is on QA hold and on the unmapped item',
                       '; '
                   ) WITHIN GROUP (ORDER BY inventory.plant_code, inventory.item_no)
            FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT AS inventory
            JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
                ON uom.from_uom = inventory.qty_uom
               AND uom.to_uom = 'EA'
            LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
                ON xref.source_system = 'ERP'
               AND xref.source_item_no = inventory.item_no
               AND xref.match_status = 'APPROVED'
            WHERE xref.golden_item_id IS NULL
              AND inventory.stock_status = 'QA_HOLD'
        ) AS hold_phrase,
        (
            SELECT CAST(COALESCE(SUM(receipt_qty_ea), 0) AS NUMBER(38, 0))
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS received_ea,
        (
            SELECT CAST(COALESCE(SUM(IFF(putaway_status = 'PUT_AWAY', putaway_qty_ea, 0)), 0) AS NUMBER(38, 0))
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS putaway_ea,
        (
            SELECT CAST(COALESCE(SUM(IFF(putaway_status <> 'PUT_AWAY', receipt_qty_ea, 0)), 0) AS NUMBER(38, 0))
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS not_putaway_ea,
        (
            SELECT COUNT(*)
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NULL
        ) AS unmatched_receipts,
        (
            SELECT IFF(
                COUNT(DISTINCT vendor_part_no) = 1,
                MIN(vendor_part_no),
                'multiple supplier parts'
            )
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS received_from
)
SELECT
    1,
    'Product keys',
    TO_VARCHAR(erp_items) || ' ERP item' || IFF(erp_items = 1, '', 's')
        || ' + '
        || TO_VARCHAR(supplier_parts) || ' supplier part' || IFF(supplier_parts = 1, '', 's'),
    TO_VARCHAR(golden_count)
        || IFF(golden_count = 1, ' golden product, ', ' golden products, ')
        || golden_item_ids,
    unmatched_item_label || ' has no approved crosswalk'
FROM measures

UNION ALL

SELECT
    2,
    'Open demand',
    demand_raw,
    TO_VARCHAR(demand_ea) || ' EA',
    demand_cs_phrase || '; the ' || unmatched_demand_phrase
FROM measures

UNION ALL

SELECT
    3,
    'On-hand',
    inventory_raw,
    TO_VARCHAR(available_ea) || ' EA available',
    inventory_cs_phrase || '; ' || hold_phrase
FROM measures

UNION ALL

SELECT
    4,
    'Position',
    IFF(
        distinct_source_uoms > 1 OR unmatched_item_count > 0,
        'Those raw piles cannot be subtracted',
        'Source quantities share a unit and a product'
    ),
    'Short ' || TO_VARCHAR(demand_ea - available_ea)
        || ' EA (' || TO_VARCHAR(demand_ea) || ' − ' || TO_VARCHAR(available_ea) || ')',
    IFF(
        demand_ea IS NOT NULL AND available_ea IS NOT NULL,
        'The short uses only matched, converted, available quantity',
        'Certified demand or available quantity is missing'
    )
FROM measures

UNION ALL

SELECT
    5,
    'Inbound supply',
    TO_VARCHAR(received_ea) || ' EA received from ' || received_from,
    TO_VARCHAR(putaway_ea) || ' EA put on the shelf',
    TO_VARCHAR(received_ea - putaway_ea) || ' EA received, not yet put away'
        || IFF(
            unmatched_receipts = 0 AND (received_ea - putaway_ea) = not_putaway_ea,
            '. That is timing, not a bad product map',
            ''
        )
FROM measures;
