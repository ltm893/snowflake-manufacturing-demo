-- Typed staging. Keys are still the source item numbers.

CREATE TABLE MFG_DG_DEMO.STG.ERP_ITEM_MASTER AS
SELECT
    TRIM(plant_code) AS plant_code,
    TRIM(plant_name) AS plant_name,
    TRIM(item_no) AS item_no,
    TRIM(item_desc) AS item_desc,
    TRIM(base_uom) AS base_uom
FROM MFG_DG_DEMO.RAW.ERP_ITEM_MASTER;

CREATE TABLE MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE AS
SELECT
    TRIM(order_no) AS order_no,
    CAST(TRIM(line_no) AS NUMBER(38, 0)) AS line_no,
    TRIM(plant_code) AS plant_code,
    TRIM(item_no) AS item_no,
    CAST(TRIM(order_qty) AS NUMBER(38, 0)) AS order_qty,
    TRIM(order_uom) AS order_uom,
    TRIM(order_status) AS order_status
FROM MFG_DG_DEMO.RAW.ERP_SALES_ORDER_LINE;

CREATE TABLE MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT AS
SELECT
    CAST(TRIM(snapshot_date) AS DATE) AS snapshot_date,
    TRIM(plant_code) AS plant_code,
    TRIM(item_no) AS item_no,
    CAST(TRIM(on_hand_qty) AS NUMBER(38, 0)) AS on_hand_qty,
    TRIM(qty_uom) AS qty_uom,
    TRIM(stock_status) AS stock_status
FROM MFG_DG_DEMO.RAW.ERP_INVENTORY_SNAPSHOT;

CREATE TABLE MFG_DG_DEMO.STG.SUPPLIER_PART AS
SELECT
    TRIM(supplier_code) AS supplier_code,
    TRIM(vendor_part_no) AS vendor_part_no,
    TRIM(part_desc) AS part_desc,
    TRIM(order_uom) AS order_uom
FROM MFG_DG_DEMO.RAW.SUPPLIER_PART;

CREATE TABLE MFG_DG_DEMO.STG.PO_RECEIPT AS
SELECT
    TRIM(po_no) AS po_no,
    TRIM(supplier_code) AS supplier_code,
    TRIM(vendor_part_no) AS vendor_part_no,
    CAST(TRIM(receipt_qty) AS NUMBER(38, 0)) AS receipt_qty,
    TRIM(receipt_uom) AS receipt_uom,
    TRIM(putaway_status) AS putaway_status,
    TRIM(putaway_plant_code) AS putaway_plant_code,
    TRIM(putaway_item_no) AS putaway_item_no,
    CAST(TRIM(putaway_qty) AS NUMBER(38, 0)) AS putaway_qty,
    TRIM(putaway_uom) AS putaway_uom
FROM MFG_DG_DEMO.RAW.PO_RECEIPT;

CREATE TABLE MFG_DG_DEMO.STG.MDM_GOLDEN_PRODUCT_EXPORT AS
SELECT
    TRIM(golden_item_id) AS golden_item_id,
    TRIM(product_name) AS product_name,
    TRIM(revision) AS revision
FROM MFG_DG_DEMO.RAW.MDM_GOLDEN_PRODUCT_EXPORT;

CREATE TABLE MFG_DG_DEMO.STG.MDM_PRODUCT_XREF_EXPORT AS
SELECT
    TRIM(source_system) AS source_system,
    TRIM(source_item_no) AS source_item_no,
    TRIM(golden_item_id) AS golden_item_id,
    TRIM(match_status) AS match_status
FROM MFG_DG_DEMO.RAW.MDM_PRODUCT_XREF_EXPORT;

CREATE TABLE MFG_DG_DEMO.STG.MDM_UOM_CONVERSION_EXPORT AS
SELECT
    TRIM(from_uom) AS from_uom,
    TRIM(to_uom) AS to_uom,
    CAST(TRIM(conversion_factor) AS NUMBER(18, 6)) AS conversion_factor
FROM MFG_DG_DEMO.RAW.MDM_UOM_CONVERSION_EXPORT;
