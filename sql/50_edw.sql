-- Facts keep source grain. Golden item id is null when the crosswalk does not match.
-- QA hold stays on the inventory fact. Quantities are stored in eaches.

CREATE TABLE MFG_DG_DEMO.EDW.DIM_PLANT AS
SELECT DISTINCT
    plant_code,
    plant_name
FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER;

CREATE TABLE MFG_DG_DEMO.EDW.DIM_PRODUCT AS
SELECT
    golden_item_id,
    product_name,
    revision
FROM MFG_DG_DEMO.MDM.GOLDEN_PRODUCT;

CREATE TABLE MFG_DG_DEMO.EDW.FACT_ORDER_LINE AS
SELECT
    orders.order_no,
    orders.line_no,
    orders.plant_code,
    orders.item_no AS source_item_no,
    xref.golden_item_id,
    orders.order_qty AS source_qty,
    orders.order_uom AS source_uom,
    CAST(orders.order_qty * uom.conversion_factor AS NUMBER(38, 0)) AS qty_ea,
    orders.order_status
FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE AS orders
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
    ON xref.source_system = 'ERP'
   AND xref.source_item_no = orders.item_no
   AND xref.match_status = 'APPROVED'
LEFT JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
    ON uom.from_uom = orders.order_uom
   AND uom.to_uom = 'EA';

CREATE TABLE MFG_DG_DEMO.EDW.FACT_INVENTORY_SNAPSHOT AS
SELECT
    inventory.snapshot_date,
    inventory.plant_code,
    inventory.item_no AS source_item_no,
    xref.golden_item_id,
    inventory.on_hand_qty AS source_qty,
    inventory.qty_uom AS source_uom,
    CAST(inventory.on_hand_qty * uom.conversion_factor AS NUMBER(38, 0)) AS qty_ea,
    inventory.stock_status
FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT AS inventory
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS xref
    ON xref.source_system = 'ERP'
   AND xref.source_item_no = inventory.item_no
   AND xref.match_status = 'APPROVED'
LEFT JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS uom
    ON uom.from_uom = inventory.qty_uom
   AND uom.to_uom = 'EA';

CREATE TABLE MFG_DG_DEMO.EDW.FACT_RECEIPT AS
SELECT
    receipts.po_no,
    receipts.supplier_code,
    receipts.vendor_part_no,
    supplier_xref.golden_item_id,
    receipts.receipt_qty AS source_qty,
    receipts.receipt_uom AS source_uom,
    CAST(receipts.receipt_qty * receipt_uom.conversion_factor AS NUMBER(38, 0)) AS receipt_qty_ea,
    receipts.putaway_status,
    receipts.putaway_plant_code,
    receipts.putaway_item_no,
    receipts.putaway_qty,
    receipts.putaway_uom,
    CAST(receipts.putaway_qty * putaway_uom.conversion_factor AS NUMBER(38, 0)) AS putaway_qty_ea,
    putaway_xref.golden_item_id AS putaway_golden_item_id
FROM MFG_DG_DEMO.STG.PO_RECEIPT AS receipts
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS supplier_xref
    ON supplier_xref.source_system = 'SUPPLIER'
   AND supplier_xref.source_item_no = receipts.vendor_part_no
   AND supplier_xref.match_status = 'APPROVED'
LEFT JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS receipt_uom
    ON receipt_uom.from_uom = receipts.receipt_uom
   AND receipt_uom.to_uom = 'EA'
LEFT JOIN MFG_DG_DEMO.MDM.UOM_CONVERSION AS putaway_uom
    ON putaway_uom.from_uom = receipts.putaway_uom
   AND putaway_uom.to_uom = 'EA'
LEFT JOIN MFG_DG_DEMO.MDM.PRODUCT_XREF AS putaway_xref
    ON putaway_xref.source_system = 'ERP'
   AND putaway_xref.source_item_no = receipts.putaway_item_no
   AND putaway_xref.match_status = 'APPROVED';
