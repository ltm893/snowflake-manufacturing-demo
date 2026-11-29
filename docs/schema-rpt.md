# RPT schema

`RPT` is the reporting [layer](layers.md). These are views, not tables. A view is a saved query. The two results are the only numbers a later Power BI report is allowed to read. Abbreviations are in the [glossary](glossary.md).

`PRODUCT_POSITION` is calculated from [EDW](schema-edw.md). `EXCEPTION_QUEUE` is calculated from `DQ_EXCEPTION` in [GOV](schema-gov.md). The two views do not join to each other. What each column means, and the expected numbers, are in the [validation notes](validation.md). The six-row comparison is the [tie-out](tie-out.md).

## Views

| View | What it holds |
| --- | --- |
| `PRODUCT_POSITION` | The one published row for `GP-10042` |
| `EXCEPTION_QUEUE` | Quantities withheld from that row, including legacy item `88102` |

## Diagram

```mermaid
erDiagram
  PRODUCT_POSITION {
    string golden_item_id
    string product_name
    string revision
    number demand_ea
    number available_ea
    number short_ea
    number received_ea
    number putaway_ea
    number receipt_gap_ea
  }
  EXCEPTION_QUEUE {
    string source_item_no
    number demand_ea
    number qa_hold_ea
    string reason_codes
  }
```

## See also

- [EDW](schema-edw.md), the facts behind the published row
- [GOV](schema-gov.md), the exception rows behind the queue
- [Validation queries](validation.md)
