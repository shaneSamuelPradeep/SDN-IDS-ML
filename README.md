# SDN-Based Network Security with ML-Powered Threat Detection

A comprehensive Software-Defined Networking (SDN) security solution that combines real-time intrusion detection with machine learning-powered threat analysis. This system automatically detects and mitigates network attacks using intelligent flow control and anomaly detection.

## 🎯 Project Overview

This project demonstrates an intelligent network security system built on SDN principles, featuring:

- **Real-time Threat Detection**: Suricata IDS monitors network traffic and identifies malicious patterns
- **Machine Learning Analysis**: Dual-model ML system (Isolation Forest + Random Forest) for anomaly detection and attack classification
- **Automated Response**: Instant threat mitigation through OpenFlow-based traffic blocking
- **Scalable Architecture**: Modular design supporting expansion and customization

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      Ryu SDN Controller                         │
│  ┌──────────────────┐        ┌──────────────────────────────┐  │
│  │  Flow Manager    │        │  ML Threat Analyzer          │  │
│  │  (OpenFlow 1.3)  │◄──────►│  - Anomaly Detection         │  │
│  └──────────────────┘        │  - Attack Classification     │  │
│           │                  └──────────────────────────────┘  │
└───────────┼─────────────────────────────────────────────────────┘
            │ OpenFlow Protocol
    ┌───────┴────────┬─────────────┬─────────────┐
    │                │             │             │
┌───▼────┐      ┌───▼────┐    ┌──▼─────┐   ┌───▼────┐
│ Switch │      │ Switch │    │ Switch │   │ Switch │
│   S1   │      │   S2   │    │   S3   │   │  ...   │
└───┬────┘      └───┬────┘    └───┬────┘   └────────┘
    │               │              │
    │ Mirror        ├─Hosts        ├─Hosts
    ▼               │              │
┌──────────┐
│ Suricata │ ──► Alert Stream ──► Controller
│   IDS    │
└──────────┘
```

## ✨ Key Features

### 1. Intelligent Traffic Analysis
- **Flow-based Monitoring**: Tracks network flows for behavioral analysis
- **Deep Packet Inspection**: Suricata IDS examines packet contents for threat signatures
- **ML-Powered Detection**: Machine learning models identify anomalies that rule-based systems miss

### 2. Automated Threat Response
- **Instant Blocking**: Malicious IPs are blocked across all network switches within seconds
- **Persistent Protection**: Blocked IPs survive system restarts
- **Graduated Response**: Different severity levels trigger appropriate actions

### 3. Machine Learning Models

**Anomaly Detector (Isolation Forest)**
- Identifies unusual network patterns
- Unsupervised learning adapts to network behavior
- Low false-positive rate through statistical analysis

**Attack Classifier (Random Forest)**
- Categorizes detected threats by attack type
- Trained on diverse attack scenarios
- Provides confidence scores for each prediction

### 4. Scalable SDN Architecture
- **Centralized Control**: Single controller manages entire network
- **Modular Design**: Easy to add new switches, hosts, or security rules
- **Standard Protocols**: OpenFlow 1.3 ensures compatibility

## 📋 Prerequisites

### System Requirements
- **OS**: Linux (Ubuntu 20.04+ or Kali Linux recommended)
- **RAM**: 4GB minimum, 8GB recommended
- **Storage**: 2GB free space

### Required Software
```bash
# Core SDN Components
- Python 3.8 or higher
- Mininet 2.3.0+
- Open vSwitch 2.13+
- Ryu SDN Framework 4.34+

# Security Tools
- Suricata IDS 6.0+

# ML Dependencies
- scikit-learn
- numpy
- pandas
- joblib
```

## 🚀 Quick Start

### 1. Installation

```bash
# Clone the repository
git clone https://github.com/shaneSamuelPradeep/SDN-ML-Project_Final.git
cd SDN-ML-Project_Final

# Install system dependencies
sudo apt-get update
sudo apt-get install -y python3 python3-pip mininet openvswitch-switch suricata

# Install Python dependencies
pip3 install -r requirements.txt

# Install ML dependencies
pip3 install -r ml/requirements.txt
```

### 2. Initial Setup

```bash
# Verify installation
./scripts/verify_setup.sh

# Train ML models (optional - pre-trained models included)
python3 ml/training/train_anomaly.py
python3 ml/training/train_classifier.py
```

### 3. Start the System

**Terminal 1: Start Controller**
```bash
./scripts/start_controller.sh
```

**Terminal 2: Start Network Topology**
```bash
sudo ./scripts/start_topology.sh
```

**Terminal 3: Start Suricata IDS**
```bash
./scripts/start_suricata.sh
```

### 4. Test the System

```bash
# Generate test traffic
./scripts/test_attacks.sh

# Monitor real-time alerts
./scripts/monitor.sh

# Check system status
./scripts/status.sh
```

## 📁 Project Structure

```
sdn-ml-security/
├── controller/           # SDN controller implementation
│   └── ryu_controller.py    # Main controller with ML integration
├── ml/                  # Machine learning components
│   ├── data/                # Data collection and preprocessing
│   ├── models/              # Anomaly detector and classifier
│   ├── training/            # Model training scripts
│   └── inference/           # Real-time prediction engine
├── topology/            # Network topology definition
│   └── topology.py          # Mininet network setup
├── config/              # Configuration files
│   ├── suricata.yaml        # IDS configuration
│   └── custom.rules         # Detection rules
├── scripts/             # Utility scripts
│   ├── start_controller.sh
│   ├── start_topology.sh
│   ├── start_suricata.sh
│   ├── monitor.sh
│   └── cleanup.sh
└── docs/                # Additional documentation
    ├── ARCHITECTURE.md
    └── ML_MODELS.md
```

## 🔧 Configuration

### Adjusting Detection Sensitivity

Edit `controller/ryu_controller.py`:
```python
# ML confidence threshold (0.0 - 1.0)
self.ml_block_threshold = 0.60  # Default: 60%
```

### Adding Custom Detection Rules

Edit `config/custom.rules`:
```
# Example: Detect DNS tunneling
alert dns any any -> any any (msg:"Possible DNS Tunneling"; \
    dns_query; content:".evil.com"; nocase; \
    priority:2; sid:2000100;)
```

### Modifying Network Topology

Edit `topology/topology.py` to add switches, hosts, or modify connections.

## 📊 Monitoring and Logs

### Real-time Monitoring
```bash
# View alerts as they occur
./scripts/monitor.sh

# Check blocked IPs
cat /tmp/blocked_ips.txt

# View controller stats
./scripts/quick_status.sh
```

### Log Files
- `/tmp/eve.json` - Suricata IDS alerts
- `/tmp/ml_alerts.json` - ML model predictions
- Controller logs in terminal output

## 🧪 Testing

### Simulating Network Attacks

```bash
# From Mininet CLI (mininet>)

# ICMP Flood
h1 ping -f h2

# TCP SYN Flood
h1 hping3 -S -p 80 --flood h2

# Port Scan
h1 nmap -p 1-1000 h2

# UDP Flood
h1 hping3 --udp -p 53 --flood h2
```

### Expected Behavior

1. Attack traffic is mirrored to Suricata
2. IDS generates alert (visible in `/tmp/eve.json`)
3. ML model analyzes flow characteristics
4. Controller automatically blocks attacker IP
5. Blocked IP persists across restarts

## 🔒 Security Features

### Multi-Layer Defense

1. **Signature-Based Detection (Suricata)**
   - Known attack patterns
   - Protocol violations
   - Malware indicators

2. **Anomaly Detection (ML)**
   - Unusual traffic volumes
   - Abnormal flow patterns
   - Zero-day attack indicators

3. **Attack Classification (ML)**
   - DDoS identification
   - Port scan detection
   - Brute force recognition

### Threat Response Timeline

```
Attack Detected → Analysis (< 100ms) → Decision (ML) → Block Rules Installed (< 200ms)
Total Response Time: < 300ms from detection to mitigation
```

## 🛠️ Troubleshooting

### Common Issues

**Controller not starting**
```bash
# Check if port 6653 is in use
sudo netstat -tulpn | grep 6653
# Kill existing controller
pkill -f ryu-manager
```

**Mininet topology fails**
```bash
# Clean up existing network
sudo mn -c
# Remove stale OVS configuration
sudo ovs-vsctl del-br s1
```

**Suricata not receiving traffic**
```bash
# Verify mirror port configuration
sudo ovs-vsctl show
# Check Suricata interface exists
ip link show suricata-eth0
```

**ML models not loading**
```bash
# Retrain models
python3 ml/training/train_anomaly.py
python3 ml/training/train_classifier.py
```

### System Cleanup

```bash
# Stop all components and clean up
./scripts/cleanup.sh

# Deep clean (removes blocked IPs too)
./scripts/cleanup.sh --full
```

## 📚 Documentation

- [Architecture Details](docs/ARCHITECTURE.md)
- [ML Models Explained](docs/ML_MODELS.md)
- [API Reference](docs/API.md)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

### Development Setup

```bash
# Create development environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements-dev.txt
```

### Code Standards

- Follow PEP 8 Python style guide
- Add docstrings to all functions
- Include unit tests for new features
- Update documentation as needed

## 📄 License

This project is licensed under the MIT License - see LICENSE file for details.

## 🙏 Acknowledgments

- **Ryu SDN Framework** - Controller foundation
- **Suricata** - Network intrusion detection
- **Mininet** - Network emulation platform
- **scikit-learn** - Machine learning algorithms

## 📞 Contact

For questions or support, please open an issue on GitHub.

---
