---
title: Risk
viewpoint: VP-RISK
---
# Risk

> **Purpose** — Lets the risk manager see, per hazard, the causes, the
> sequence to harm, the controls and the evidence that each control works
> (ISO 14971).

## Hazards

```memo-query
kind: Hazard
display: table
columns: name, doc
sort: name
```

## Risk chain

{{diagram:VIEW-RISK-101 include=both height=720}}

## Controls and their verification

```memo-query
kind: RiskControlMeasure
display: table
columns: name, doc
sort: name
```

{{diagram:VIEW-VER-101 include=both height=640}}

## Failure modes

{{diagram:VIEW-RISK-102 include=both height=520}}

## Open questions

- The FDA GPCA safety requirements leave their limits as placeholders (flow
  minimum, alarm thresholds). Which values does this device commit to?
  *Owner: risk manager.*
