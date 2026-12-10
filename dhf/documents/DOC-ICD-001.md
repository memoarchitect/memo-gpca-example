---
id: DOC-ICD-001
title: Interface Control Document
group: Architecture
---

| Field | Value |
| --- | --- |
| **Product** | {{project.product}} |
| **Document Version** | {{project.version}} |
| **Development Phase** | {{project.phase}} |

{{toc}}

---

## 1. Purpose and sources

This document describes every interface of the GPCA pump: the device boundary,
the sensor and actuator interface wrappers, the software boundary, the
exchanges between the software subsystems, the data each exchange carries, and
the physical lines between the controller and the hardware it drives.

Everything below is read from the model. The architecture follows the
University of Minnesota AADL model of the GPCA device (CITE-002); the data
records follow its `DATATYPES` package, and each exchange records the AADL
timing its connection declares.

## 2. Device boundary

{{diagram:VIEW-LOG-003 include=both height=560}}

```memo-query
select: interfaces
of: memo_examples_gpca_pump_gpca_architecture::gpcaDevice
ports: PhysicalPort
sections: overview, ports, port-details
```

### 2.1 Sensor interface wrapper

```memo-query
select: interfaces
of: memo_examples_gpca_pump_gpca_architecture::gpcaDevice::gpcaDeviceSensors
sections: ports, port-details
```

### 2.2 Actuator interface wrapper

```memo-query
select: interfaces
of: memo_examples_gpca_pump_gpca_architecture::gpcaDevice::gpcaActuators
sections: ports, port-details
```

## 3. Software boundary

{{diagram:VIEW-SW-101 include=both height=720}}

```memo-query
select: interfaces
of: memo_examples_gpca_pump_gpca_architecture::gpcaSoftware
sections: overview, ports, port-details, connected-parts, gaps
```

## 4. Connections

Each connection joins two ports. The AADL port connections are component
exchanges: their timing is the AADL delivery semantics, where *immediate*
delivers in the same execution step and *sampled* in the next. The physical
lines carry a protocol and an electrical standard instead (section 6).

```memo-query
select: relationships
kind: interface
display: table
columns: label, source, sourceEnd, target, targetEnd, exchangeKind, timingSemantics
sort: label
empty: "No connections defined."
```

## 5. What moves over each connection

Every flow names the item it carries. Across an AADL connection the item is
the `DATATYPES` record its source port sends (`Alarm_Outputs`,
`Top_Level_Mode_Outputs` and the rest).

```memo-query
select: relationships
kind: flow
display: table
columns: source, sourceEnd, target, targetEnd, flowItem
sort: flowItem
empty: "No flows defined."
```

### 5.1 Data items

The data and control items the CriSys requirements name, with their meaning
and encoding.

```memo-query
kind: InterfaceItem
display: table
columns: name, itemKind, semantics, encoding
sort: name
empty: "No data items defined."
```

## 6. Physical interfaces

The electrical lines between the controller board and the parts it reads or
drives.

```memo-query
kind: PhysicalInterface
display: table
columns: name, interfaceKind, signalingKind, protocol, electricalStandard, nominalVoltageV in V, timingConstraint
sort: name
empty: "No physical interfaces defined."
```
