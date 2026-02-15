# System Architecture

## Overview

This document provides a detailed look at the SDN-ML-Security system architecture, explaining how components interact to provide real-time network threat detection and mitigation.

## High-Level Architecture

The system consists of four main layers:

### 1. Data Plane (Mininet Network)
- **Open vSwitch (OVS)** switches implementing OpenFlow 1.3
- Virtual hosts simulating network endpoints
- Traffic mirroring capabilities for IDS integration

### 2. Control Plane (Ryu SDN Controller)
- Centralized network intelligence
- Flow rule management
- Real-time packet processing
- ML integration for threat analysis

### 3. Detection Layer
- **Suricata IDS**: Signature-based threat detection
- **ML Models**: Behavioral anomaly detection
- Alert correlation and deduplication

### 4. Response Layer
- Automated IP blocking via OpenFlow
- Persistent threat database
- Manual override capabilities

## Component Interactions

### Startup Sequence

```
1. Ryu Controller initializes
   ├─ Loads ML models
   ├─ Reads blocked IP list
   └─ Starts monitoring threads

2. Mininet topology starts
   ├─ Creates virtual switches and hosts
   ├─ Connects to Ryu controller
   └─ Writes Suricata port configuration

3. Suricata IDS starts
   ├─ Attaches to mirrored traffic interface
   ├─ Loads detection rules
   └─ Begins generating alerts
```

### Traffic Flow

```
Normal Packet Flow:
  Host → Switch → Controller (if no flow rule) → Decision → Flow rule installed

Mirrored Traffic:
  Switch S1 → Duplicate packet → Suricata → Alert generation

Threat Detection:
  Alert → Controller monitoring thread → ML analysis → Block decision → 
  → OpenFlow rule installation → Traffic blocked
```

## Network Topology

### Physical Layout

```
        Controller (Ryu)
              |
    +---------+---------+
    |         |         |
   S1        S2        S3-S5
    |         |         |
Suricata   Hosts     Hosts
```

### Flow Table Structure

Each switch maintains flow tables with priority-based matching:

| Priority | Match Criteria | Action | Purpose |
|----------|---------------|--------|---------|
| 200 | Blocked IP (src/dst) | DROP | Security enforcement |
| 10 | MAC address match | Forward to port | Normal forwarding |
| 0 | Any (table-miss) | Send to controller | Learning |

## ML Pipeline Architecture

### Data Collection

```python
Packet → Feature Extraction → Flow Aggregation → 
→ Statistical Analysis → ML Prediction
```

### Features Extracted

Per-flow metrics:
- Packet count and byte count
- Inter-arrival times (mean, std, min, max)
- Port numbers
- Protocol type
- TCP flags distribution
- Packet size statistics

### Two-Stage ML System

**Stage 1: Anomaly Detection (Isolation Forest)**
- Identifies traffic patterns deviating from normal
- Unsupervised learning
- Output: Anomaly score (0-1)

**Stage 2: Attack Classification (Random Forest)**
- Categorizes detected anomalies
- Supervised learning
- Output: Attack type and confidence score

### Decision Logic

```
IF (anomaly_score > 0.5 AND attack_confidence > 0.6)
  OR (anomaly_score > 0.95)
THEN
  → Block source IP
ELSE
  → Monitor and log
```

## Data Flow Diagram

```
┌─────────────┐
│   Packet    │
└──────┬──────┘
       │
       v
┌─────────────────────────────────┐
│  Feature Extraction             │
│  • IP addresses                 │
│  • Ports, protocol              │
│  • Packet size, flags           │
│  • Timing information           │
└──────┬──────────────────────────┘
       │
       v
┌─────────────────────────────────┐
│  Flow Aggregation               │
│  • Group packets by flow        │
│  • Calculate statistics         │
│  • Window: minimum 3 packets    │
└──────┬──────────────────────────┘
       │
       ├──────────────┬─────────────┐
       v              v             v
┌────────────┐  ┌──────────┐  ┌──────────┐
│ Isolation  │  │ Random   │  │  LSTM    │
│  Forest    │  │ Forest   │  │(Optional)│
└─────┬──────┘  └────┬─────┘  └────┬─────┘
      │              │             │
      v              v             v
┌─────────────────────────────────────┐
│  Decision Engine                    │
│  • Combines all model outputs       │
│  • Applies thresholds              │
│  • Generates recommendation        │
└─────────┬───────────────────────────┘
          │
          v
┌─────────────────────────────────────┐
│  Controller Action                  │
│  • Block IP (if threshold met)      │
│  • Log alert                        │
│  • Update statistics                │
└─────────────────────────────────────┘
```

## Threading Model

The controller uses multiple threads for concurrent operations:

### Main Thread
- OpenFlow event processing
- Packet-in handling
- Flow rule installation

### Alert Monitoring Thread
- Reads Suricata alerts from /tmp/eve.json
- Parses JSON format
- Triggers IP blocking for high-severity alerts

### Command Monitoring Thread
- Reads commands from /tmp/controller_commands.txt
- Processes unblock requests
- Enables manual control

### ML Prediction (In-line)
- Runs within packet-in handler
- Non-blocking analysis
- Uses per-flow caching to reduce overhead

## File-Based IPC

The system uses temporary files for inter-process communication:

| File | Direction | Content | Purpose |
|------|-----------|---------|---------|
| /tmp/eve.json | Suricata → Controller | JSON alerts | IDS alerts |
| /tmp/ml_alerts.json | Controller → Monitor | JSON predictions | ML visibility |
| /tmp/blocked_ips.txt | Controller persistence | IP list | State survival |
| /tmp/suricata_port.txt | Topology → Controller | DPID,Port | Mirror config |
| /tmp/alert_position.txt | Controller persistence | File offset | Resume position |
| /tmp/controller_commands.txt | User → Controller | Commands | Manual control |

## Security Considerations

### Defense in Depth

1. **Signature Detection**: Catches known threats immediately
2. **Anomaly Detection**: Identifies novel attacks
3. **Behavioral Analysis**: Detects sophisticated patterns
4. **Network Segmentation**: Limits attack spread

### False Positive Mitigation

- **Deduplication**: 60-second window prevents alert spam
- **Confidence Thresholds**: Require 60%+ certainty for blocking
- **Manual Override**: Admins can unblock false positives
- **Logging**: Complete audit trail for analysis

### Performance Optimization

- **Flow Caching**: Reduces redundant ML predictions
- **Periodic Prediction**: Every N packets instead of all
- **Thread Separation**: Non-blocking monitoring
- **Efficient Parsing**: Incremental file reading

## Scalability

### Current Limitations
- Single controller (no HA)
- File-based state (not distributed)
- In-memory flow tracking

### Potential Enhancements
- Controller clustering with state sync
- Database backend for persistence
- Distributed ML inference
- Hardware acceleration (P4, DPDK)

## Monitoring and Observability

### Metrics Tracked

- Packets processed
- Packets blocked
- Alerts processed
- IPs blocked
- ML predictions made
- Anomalies detected
- ML-triggered blocks

### Log Levels

- **INFO**: System state changes, successful operations
- **WARNING**: Threats detected, blocks applied
- **ERROR**: System failures, configuration issues
- **DEBUG**: Detailed operation info (disabled by default)

## Recovery and Resilience

### Restart Behavior

1. Controller reads blocked IPs from disk
2. Applies existing blocks to all switches
3. Resumes alert monitoring from last position
4. Re-initializes ML models

### Failure Modes

| Failure | Impact | Mitigation |
|---------|--------|----------|
| ML models missing | Reduced to signature detection | Continue with Suricata only |
| Suricata down | No new alerts | Existing blocks remain |
| Controller crash | Network continues | OpenFlow rules persist |
| File corruption | State loss | Backup files recommended |

## Extension Points

### Adding New Detection Methods

1. Implement predictor interface
2. Register with ML pipeline
3. Configure thresholds
4. Deploy trained model

### Custom Response Actions

1. Extend `_process_alert()` method
2. Add new action types
3. Implement OpenFlow rules
4. Update logging

### Integration with External Systems

- REST API (planned)
- Webhook notifications (planned)
- SIEM integration (planned)
- Dashboard visualization (planned)
