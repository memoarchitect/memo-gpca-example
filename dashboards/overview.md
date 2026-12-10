---
title: GPCA pump at a glance
---
# GPCA pump at a glance

The Generic Patient Controlled Analgesia pump delivers an opioid at a
prescribed basal rate and lets the patient request a bolus, within a lockout
interval and an hourly maximum. This page walks through the model from the
outside in. Each picture is a live view; open it from the Viewpoints panel to
edit it.

## Who uses it, and where

{{diagram:VIEW-CTX-101 include=both height=520}}

{{diagram:VIEW-OPS-101 height=420}}

## How it is built

The device (UMN AADL `GPCA_Device`) has a sensor interface wrapper, the
software, and an actuator interface wrapper. The software is eight subsystems
that run in a fixed order each step, so an alarm raised by the alarm subsystem
reaches the infusion manager in the same step.

{{diagram:VIEW-LOG-003 height=520}}

{{diagram:VIEW-LOG-001 include=both height=460}}

## How it behaves

{{diagram:VIEW-BHV-001 include=both height=560}}

## Is it safe?

```memo-query
kind: Hazard
display: table
columns: name, doc
sort: name
empty: "No hazards defined."
```

The risk chain, the FMEA and the verification coverage are on the
[risk dashboard](viewpoint-VP-RISK.md). Every interface is in the
Interface Control Document (DOC-ICD-001).
