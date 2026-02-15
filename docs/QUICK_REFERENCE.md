# Quick Reference Guide

This is a quick reference for common tasks and commands.

## Starting the System

```bash
# Start in this order (3 separate terminals):

# Terminal 1: Controller
./scripts/start_controller.sh

# Terminal 2: Network  
sudo ./scripts/start_topology.sh

# Terminal 3: IDS
./scripts/start_suricata.sh
```

## Stopping the System

```bash
# Clean shutdown
./scripts/cleanup.sh

# Deep clean (removes blocked IPs too)
./scripts/cleanup.sh --full
```

## Monitoring

```bash
# Watch alerts in real-time
./scripts/monitor.sh

# Check system status
./scripts/status.sh

# Quick status
./scripts/quick_status.sh
```

## Testing

```bash
# Run attack simulations
./scripts/test_attacks.sh

# From Mininet CLI (mininet>):
h1 ping -f h2              # ICMP flood
h1 hping3 -S --flood h2    # SYN flood
h1 nmap -p 1-1000 h2       # Port scan
```

## Managing Blocked IPs

```bash
# List blocked IPs
./scripts/manage_blocked_ips.sh list

# Block an IP
./scripts/manage_blocked_ips.sh add 10.0.1.5

# Unblock an IP
./scripts/manage_blocked_ips.sh remove 10.0.1.5
```

## ML Model Training

```bash
# Train anomaly detector
python3 ml/training/train_anomaly.py

# Train attack classifier
python3 ml/training/train_classifier.py
```

## Log Files

```
/tmp/eve.json              # Suricata alerts
/tmp/ml_alerts.json        # ML predictions
/tmp/blocked_ips.txt       # Blocked IP list
/tmp/suricata_port.txt     # Mirror port config
```

## Common Issues

### Controller won't start
```bash
# Kill existing controller
pkill -f ryu-manager
# Restart
./scripts/start_controller.sh
```

### Topology fails
```bash
# Clean up
sudo mn -c
# Try again
sudo ./scripts/start_topology.sh
```

### Suricata not seeing traffic
```bash
# Check interface exists
ip link show suricata-eth0
# Check mirror is active
sudo ovs-ofctl dump-flows s1 -O OpenFlow13
```

### ML models not loading
```bash
# Check files exist
ls -lh ml/models/trained/
# Retrain
python3 ml/training/train_anomaly.py
python3 ml/training/train_classifier.py
```

## Configuration Files

```
config/suricata.yaml       # IDS settings
config/custom.rules        # Detection rules
topology/topology.py       # Network layout
controller/ryu_controller.py  # Controller settings
```

## Useful Commands

```bash
# View flow rules
sudo ovs-ofctl dump-flows s1 -O OpenFlow13

# View OVS configuration
sudo ovs-vsctl show

# Check Suricata stats
sudo suricata-client -c "stats"

# Check controller logs
# (in controller terminal output)

# Test connectivity
mininet> pingall

# Check host IPs
mininet> net

# Run command on host
mininet> h1 ifconfig
```

## File Locations

```
/home/kali/SDN-ML-Project_Final/     # Project root
  ├── controller/                 # SDN controller code
  ├── ml/                         # Machine learning components
  ├── topology/                   # Network topology
  ├── config/                     # Configuration files
  ├── scripts/                    # Utility scripts
  └── docs/                       # Documentation
```

## Environment Variables

```bash
# For custom ML model location
export ML_MODEL_DIR=/path/to/models

# For custom log directory  
export LOG_DIR=/path/to/logs
```

## Performance Tuning

```python
# In controller/ryu_controller.py:

# Adjust ML threshold
self.ml_block_threshold = 0.60  # Lower = more aggressive

# Change prediction frequency
self.ml_prediction_interval = 10  # Predict every N packets

# Alert deduplication window
self.alert_dedup_window = 60  # Seconds
```

## Security Best Practices

1. **Regularly review blocked IPs**
   ```bash
   ./scripts/manage_blocked_ips.sh list
   ```

2. **Monitor ML predictions**
   ```bash
   tail -f /tmp/ml_alerts.json | jq
   ```

3. **Update Suricata rules**
   ```bash
   sudo suricata-update
   sudo systemctl restart suricata
   ```

4. **Backup configuration**
   ```bash
   cp config/custom.rules config/custom.rules.bak
   cp /tmp/blocked_ips.txt /backup/blocked_ips.txt
   ```

## Development

```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dev dependencies
pip install -r requirements.txt
pip install pytest flake8 black

# Run linter
flake8 controller/ ml/

# Format code
black controller/ ml/
```

## Getting Help

- **Documentation**: See docs/ folder
- **Issues**: GitHub issues
- **Logs**: Check /tmp/ files
- **Status**: Run ./scripts/status.sh

## Troubleshooting Checklist

- [ ] Controller running? (`ps aux | grep ryu`)
- [ ] Topology started? (`sudo ovs-vsctl show`)
- [ ] Suricata running? (`ps aux | grep suricata`)
- [ ] Mirror port configured? (`cat /tmp/suricata_port.txt`)
- [ ] ML models loaded? (check controller startup logs)
- [ ] Network connectivity? (`mininet> pingall`)
- [ ] Flow rules installed? (`sudo ovs-ofctl dump-flows s1 -O OpenFlow13`)

## Next Steps

For more detailed information, see:
- [README.md](../README.md) - Full documentation
- [ARCHITECTURE.md](ARCHITECTURE.md) - System design
- [ML_MODELS.md](ML_MODELS.md) - ML details
