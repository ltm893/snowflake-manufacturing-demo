# GOV schema

`GOV` is the governance [layer](layers.md). These tables are the audit of this one load. They do not point at each other with keys. A row names another table or column in text, which is how the audit trail refers to [RAW](schema-raw.md), [STG](schema-stg.md), [MDM](schema-mdm.md), [EDW](schema-edw.md), and [RPT](schema-rpt.md). Abbreviations are in the [glossary](glossary.md).

`RECONCILIATION` is the [tie-out](tie-out.md), calculated from the facts. `DQ_EXCEPTION` is the detail behind the exception queue.

## Tables

| Table | What it holds |
| --- | --- |
| `LAYER_CATALOG` | The six layers and the question each one answers |
| `DATA_MAPPING` | Which source field becomes which report field |
| `PROFILE_RESULT` | The health check of the arrived files |
| `DQ_EXCEPTION` | Rows that cannot be published, including `88102` |
| `LINEAGE_EDGE` | The path each published number took |
| `RECONCILIATION` | The before-and-after tie-out |

## Diagram

```mermaid
erDiagram
  LAYER_CATALOG {
    number sort_order
    string layer_name
    string governance_question
  }
  DATA_MAPPING {
    string source_object
    string source_field
    string business_term
    string report_field
  }
  PROFILE_RESULT {
    string check_name
    string source_object
    number metric_value
    string status
  }
  DQ_EXCEPTION {
    string source_object
    string source_item_no
    number qty_ea
    string reason_code
  }
  LINEAGE_EDGE {
    string path_name
    number step_no
    string from_object
    string to_object
    string rule_type
  }
  RECONCILIATION {
    number sort_order
    string check_name
    string raw_picture
    string certified_result
    string residual
  }
```

## See also

- [Validation queries](validation.md), including the reconciliation query
- [Layers](layers.md)
