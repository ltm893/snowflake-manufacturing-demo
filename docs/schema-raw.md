# RAW schema

`RAW` is the first [layer](layers.md). These tables are the files as they arrived from the factories, from ACME, and from the master-data export. Quantities are still text. Abbreviations are in the [glossary](glossary.md).

The lines in the diagram are matching columns. Snowflake does not enforce them as foreign keys. Legacy item `88102` is on the factory lists and has no row in the crosswalk, which is why it never becomes part of `GP-10042` in the [tie-out](tie-out.md).

The same eight lists are copied into [STG](schema-stg.md), where the text quantities become numbers.

## Tables

| Table | What it holds |
| --- | --- |
| `ERP_ITEM_MASTER` | The pump number each factory uses |
| `ERP_SALES_ORDER_LINE` | Open customer orders |
| `ERP_INVENTORY_SNAPSHOT` | What is in the building, and whether it is available or on quality hold |
| `SUPPLIER_PART` | ACME’s part number for the pump |
| `PO_RECEIPT` | Pumps received from ACME, and whether they were put on the shelf |
| `MDM_GOLDEN_PRODUCT_EXPORT` | The approved pump, `GP-10042` |
| `MDM_PRODUCT_XREF_EXPORT` | Which source numbers are that approved pump |
| `MDM_UOM_CONVERSION_EXPORT` | The rule that 1 case = 4 pumps |

## Diagram

```mermaid
erDiagram
  ERP_ITEM_MASTER ||--o{ ERP_SALES_ORDER_LINE : "plant_code, item_no"
  ERP_ITEM_MASTER ||--o{ ERP_INVENTORY_SNAPSHOT : "plant_code, item_no"
  ERP_ITEM_MASTER |o--o{ PO_RECEIPT : "putaway plant and item"
  SUPPLIER_PART ||--o{ PO_RECEIPT : "supplier_code, vendor_part_no"
  MDM_GOLDEN_PRODUCT_EXPORT ||--o{ MDM_PRODUCT_XREF_EXPORT : "golden_item_id"
  MDM_PRODUCT_XREF_EXPORT }o--o| ERP_ITEM_MASTER : "ERP item_no"
  MDM_PRODUCT_XREF_EXPORT }o--o| SUPPLIER_PART : "vendor_part_no"

  ERP_ITEM_MASTER {
    string plant_code
    string item_no
    string base_uom
  }
  ERP_SALES_ORDER_LINE {
    string order_no
    string plant_code
    string item_no
    string order_qty
  }
  ERP_INVENTORY_SNAPSHOT {
    string snapshot_date
    string plant_code
    string item_no
    string stock_status
  }
  SUPPLIER_PART {
    string supplier_code
    string vendor_part_no
  }
  PO_RECEIPT {
    string po_no
    string vendor_part_no
    string putaway_status
    string putaway_item_no
  }
  MDM_GOLDEN_PRODUCT_EXPORT {
    string golden_item_id
    string revision
  }
  MDM_PRODUCT_XREF_EXPORT {
    string source_system
    string source_item_no
    string golden_item_id
  }
  MDM_UOM_CONVERSION_EXPORT {
    string from_uom
    string to_uom
    string conversion_factor
  }
```

`MDM_UOM_CONVERSION_EXPORT` is a lookup, not a child of one pump. It says 1 case = 4 pumps, and 1 each = 1 pump.

## See also

- [STG](schema-stg.md), the same lists with real numbers and dates
- [MDM](schema-mdm.md), the approved subset of the master-data export
- [Layers](layers.md)
