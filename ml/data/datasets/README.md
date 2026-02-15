# Dataset Directory

This directory contains network flow data used for training and testing machine learning models.

## Dataset Files

Due to size constraints, actual dataset files are not included in this repository. You can generate your own datasets using the included tools.

### Expected Files

- `baseline.csv` - Normal network traffic for training anomaly detector
- `labeled_flows.csv` - Labeled attack data for training classifier
- `test_data.csv` - Hold-out test set for model evaluation

## Generating Datasets

### 1. Collect Baseline Traffic

First, start the network and let it run with normal traffic:

```bash
# Terminal 1: Start controller
./scripts/start_controller.sh

# Terminal 2: Start topology
sudo ./scripts/start_topology.sh

# Terminal 3: Generate normal traffic
# In Mininet CLI:
mininet> h1 ping -c 100 h2
mininet> h3 ping -c 100 h4
# ... repeat for other hosts
```

Then collect the flow data:

```bash
# Terminal 4: Collect data
python3 ml/data/generate_dataset.py --output ml/data/datasets/baseline.csv
```

### 2. Collect Attack Data

Generate various attack types and label them:

```bash
# Run attack simulation script
./scripts/test_attacks.sh

# Collect attack flows
python3 ml/data/generate_dataset.py \
  --output ml/data/datasets/attacks.csv \
  --label-file attack_labels.txt
```

### 3. Create Combined Dataset

Merge baseline and attack data:

```python
import pandas as pd

# Load datasets
baseline = pd.read_csv('baseline.csv')
baseline['label'] = 'NORMAL'

attacks = pd.read_csv('attacks.csv')
# attacks already has 'label' column

# Combine
combined = pd.concat([baseline, attacks], ignore_index=True)

# Shuffle
combined = combined.sample(frac=1).reset_index(drop=True)

# Split train/test
train = combined.sample(frac=0.8)
test = combined.drop(train.index)

# Save
train.to_csv('labeled_flows.csv', index=False)
test.to_csv('test_data.csv', index=False)
```

## Dataset Format

### Columns

| Column Name | Type | Description |
|-------------|------|-------------|
| src_ip | string | Source IP address |
| dst_ip | string | Destination IP address |
| src_port | int | Source port number |
| dst_port | int | Destination port number |
| protocol | int | IP protocol number (6=TCP, 17=UDP, 1=ICMP) |
| packet_count | int | Number of packets in flow |
| byte_count | int | Total bytes transferred |
| duration | float | Flow duration in seconds |
| packets_per_second | float | Packet rate |
| bytes_per_second | float | Byte rate |
| avg_packet_size | float | Mean packet size |
| iat_mean | float | Mean inter-arrival time |
| iat_std | float | Std dev of inter-arrival time |
| iat_min | float | Minimum inter-arrival time |
| iat_max | float | Maximum inter-arrival time |
| tcp_flags_syn | int | Count of SYN flags |
| tcp_flags_ack | int | Count of ACK flags |
| tcp_flags_fin | int | Count of FIN flags |
| tcp_flags_rst | int | Count of RST flags |
| label | string | Attack type label (for supervised learning) |

### Example Row

```csv
src_ip,dst_ip,src_port,dst_port,protocol,packet_count,byte_count,duration,...,label
10.0.1.1,10.0.1.2,34567,80,6,150,9600,5.2,...,DDoS
10.0.1.3,10.0.1.4,45678,443,6,8,1200,0.8,...,NORMAL
```

## Attack Labels

When collecting attack data, use these standard labels:

- `NORMAL` - Legitimate traffic
- `DDoS` - Distributed denial of service
- `PortScan` - Network port scanning
- `BruteForce` - Login brute force attempts
- `SQLInjection` - SQL injection attempts (detected by Suricata)
- `Exfiltration` - Large data transfers
- `Botnet` - Botnet command and control

## Data Quality Tips

### For Good Training Data

1. **Diversity**: Include various attack types and intensities
2. **Balance**: Ensure no single class dominates (use undersampling/oversampling)
3. **Realism**: Collect data from actual network simulations, not synthetic
4. **Clean Labels**: Verify labels are correct
5. **Temporal Variation**: Collect data at different times

### Data Validation

```python
import pandas as pd

df = pd.read_csv('labeled_flows.csv')

# Check for missing values
print(df.isnull().sum())

# Check label distribution
print(df['label'].value_counts())

# Check feature ranges
print(df.describe())

# Remove duplicates
df = df.drop_duplicates()
```

## Pre-trained Models

If you don't want to collect your own data, pre-trained models are included in `ml/models/trained/`. These were trained on sample network traffic and may need retraining for your specific environment.

## Contributing Datasets

If you generate high-quality datasets, consider sharing them with the community (ensure no sensitive information is included).

## Additional Resources

- [Data Collection Guide](../README.md#testing)
- [Model Training Guide](ML_MODELS.md)
- [Feature Engineering Details](ML_MODELS.md#feature-engineering)
