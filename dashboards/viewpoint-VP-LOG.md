---
title: Architecture
viewpoint: VP-LOG
---
# Architecture

> **Purpose** — Lets a reviewer follow a command from the operator's keypad to
> the pump motor, and a sensor reading to an alarm, through the parts that
> carry each, as the UMN AADL model draws them.

## Logical architecture

{{diagram:VIEW-LOG-001 include=both height=460}}

**Commentary** — Five logical components carry the pump's responsibilities.
Each built item names the one it realizes, so the allocation is one click from
any box.

## Device

{{diagram:VIEW-LOG-003 include=both height=560}}

**Commentary** — The three AADL subcomponents and the five device ports, as in
UMN Fig 3.1. The software sits outside the device box because it is deployed
onto the controller board rather than contained in the hardware.

## Software

{{diagram:VIEW-SW-101 include=both height=760}}

**Commentary** — The eight subsystems of UMN Fig 3.2. Each line is one AADL
port connection, labelled by the `DATATYPES` record it carries.

```memo-query
select: relationships
kind: interface
display: table
columns: label, source, target, exchangeKind, timingSemantics
sort: label
```

## Physical parts

{{diagram:VIEW-PHY-101 include=both height=520}}

## Open questions

- The AADL wrappers carry no individual sensors; the parts under the device
  are a MEMO design extension. Should they move into a hardware model of their
  own when one exists? *Owner: systems lead.*
