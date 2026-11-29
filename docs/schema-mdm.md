# MDM schema

`MDM` is the master-data [layer](layers.md). It is the approved answer to which source numbers are the same pump. The rows come from the master-data export in [STG](schema-stg.md), and only approved matches are kept. Abbreviations are in the [glossary](glossary.md).

Item `88102` is not in `PRODUCT_XREF`. Orders and shelf counts for that item cannot be tagged `GP-10042`. Those rows are recorded in [GOV](schema-gov.md) and left off the published total in the [tie-out](tie-out.md).

## Tables

| Table | What it holds |
| --- | --- |
| `GOLDEN_PRODUCT` | The one approved pump record |
| `PRODUCT_XREF` | The approved matches only. Item `88102` is absent |
| `UOM_CONVERSION` | Case-to-each and each-to-each |

## Diagram

```mermaid
erDiagram
  GOLDEN_PRODUCT ||--o{ PRODUCT_XREF : "golden_item_id"

  GOLDEN_PRODUCT {
    string golden_item_id
    string product_name
    string revision
  }
  PRODUCT_XREF {
    string source_system
    string source_item_no
    string golden_item_id
    string match_status
  }
  UOM_CONVERSION {
    string from_uom
    string to_uom
    number conversion_factor
  }
```

`UOM_CONVERSION` is a lookup. It is not a child of the pump. `PRODUCT_XREF.source_item_no` points at an ERP item number or at ACME part `ACME-77`, depending on `source_system`. Those source rows stay in [STG](schema-stg.md).

## See also

- [EDW](schema-edw.md), where these matches are attached to orders, stock, and receipts
- [Layers](layers.md)
