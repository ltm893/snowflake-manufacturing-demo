-- Approved MDM objects, then the rows that cannot publish.
-- Legacy item 88102 is absent from the crosswalk. Its inventory row is also on QA hold.

CREATE TABLE MFG_DG_DEMO.MDM.GOLDEN_PRODUCT AS
SELECT
    golden_item_id,
    product_name,
    revision
FROM MFG_DG_DEMO.STG.MDM_GOLDEN_PRODUCT_EXPORT;

CREATE TABLE MFG_DG_DEMO.MDM.PRODUCT_XREF AS
SELECT
    source_system,
    source_item_no,
    golden_item_id,
    match_status
FROM MFG_DG_DEMO.STG.MDM_PRODUCT_XREF_EXPORT
WHERE match_status = 'APPROVED';

CREATE TABLE MFG_DG_DEMO.MDM.UOM_CONVERSION AS
SELECT
    from_uom,
    to_uom,
    conversion_factor
FROM MFG_DG_DEMO.STG.MDM_UOM_CONVERSION_EXPORT
WHERE to_uom = 'EA';

INSERT INTO MFG_DG_DEMO.GOV.DQ_EXCEPTION (
    source_object,
    source_record_key,
    source_item_no,
    qty_ea,
    stock_status,
    reason_code
)
SELECT
    'STG.ERP_SALES_ORDER_LINE',
    orders.order_no,
    orders.item_no,
    CAST(orders.order_qty * uom.conversion_factor AS NUMBER(38, 0)),
    NULL,
    'NO_APPROVED_CROSSWALK'
FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE AS orders
JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
    ON uom.from_uom = orders.order_uom
   AND uom.to_uom = 'EA'
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
    ON xref.source_system = 'ERP'
   AND xref.source_item_no = orders.item_no
   AND xref.match_status = 'APPROVED'
WHERE xref.golden_item_id IS NULL

UNION ALL

SELECT
    'STG.ERP_INVENTORY_SNAPSHOT',
    inventory.plant_code || '|' || inventory.item_no,
    inventory.item_no,
    CAST(inventory.on_hand_qty * uom.conversion_factor AS NUMBER(38, 0)),
    inventory.stock_status,
    'NO_APPROVED_CROSSWALK'
FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT AS inventory
JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
    ON uom.from_uom = inventory.qty_uom
   AND uom.to_uom = 'EA'
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
    ON xref.source_system = 'ERP'
   AND xref.source_item_no = inventory.item_no
   AND xref.match_status = 'APPROVED'
WHERE xref.golden_item_id IS NULL

UNION ALL

SELECT
    'STG.ERP_INVENTORY_SNAPSHOT',
    inventory.plant_code || '|' || inventory.item_no,
    inventory.item_no,
    CAST(inventory.on_hand_qty * uom.conversion_factor AS NUMBER(38, 0)),
    inventory.stock_status,
    'QA_HOLD'
FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT AS inventory
JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
    ON uom.from_uom = inventory.qty_uom
   AND uom.to_uom = 'EA'
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
    ON xref.source_system = 'ERP'
   AND xref.source_item_no = inventory.item_no
   AND xref.match_status = 'APPROVED'
WHERE xref.golden_item_id IS NULL
  AND inventory.stock_status = 'QA_HOLD';
