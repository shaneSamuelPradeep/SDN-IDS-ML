# Machine Learning Models

This document explains the machine learning models used for network threat detection in the SDN-ML-Security system.

## Overview

The system employs a two-stage machine learning pipeline:

1. **Anomaly Detection**: Identifies unusual network behavior
2. **Attack Classification**: Categorizes the type of attack

This combination provides both breadth (detecting unknown threats) and depth (understanding what kind of attack is occurring).

## Model 1: Anomaly Detector (Isolation Forest)

### Purpose
Identify network flows that deviate significantly from normal behavior, even if they don't match known attack signatures.

### Algorithm: Isolation Forest
- **Type**: Unsupervised learning
- **Principle**: Anomalies are easier to isolate than normal points
- **Implementation**: scikit-learn `IsolationForest`

### How It Works

Isolation Forest builds random decision trees that partition the feature space. Anomalies require fewer splits to isolate because they're rare and different.

**Example**:
```
Normal traffic: Many packets, consistent timing, standard ports
Anomalous traffic: Unusual packet rates, strange ports, irregular timing
→ Anomalous flows get isolated quickly (fewer tree depth)
```

### Training Process

```python
# Collect normal network traffic
normal_flows = collect_baseline_traffic(duration='1 hour')

# Extract features
features = [
    'packet_count', 'byte_count',
    'duration', 'packets_per_second',
    'avg_packet_size', 'port', 'protocol'
]

# Train model
model = IsolationForest(
    n_estimators=100,
    contamination=0.1  # Expect 10% anomalies
)
model.fit(normal_flows[features])
```

### Features Used

| Feature | Description | Why Important |
|---------|-------------|---------------|
| packet_count | Number of packets in flow | Floods have high counts |
| byte_count | Total bytes transferred | Exfiltration has high bytes |
| duration | Flow lifespan in seconds | Quick scans = short duration |
| packets_per_second | Traffic intensity | Floods have high PPS |
| avg_packet_size | Mean packet size | Small packets = scan, large = transfer |
| src_port / dst_port | Source/destination ports | Unusual ports indicate probes |
| protocol | IP protocol number | Unexpected protocols suspicious |

### Output

**Anomaly Score**: Range -1 to 1
- Values close to 1 → Likely anomaly
- Values close to -1 → Likely normal
- Threshold: 0.5 (configurable)

**Example**:
```
Normal ping:     Score = -0.2  (normal)
Port scan:       Score =  0.8  (anomaly)
DNS lookup:      Score = -0.1  (normal)
DDoS flood:      Score =  0.95 (strong anomaly)
```

## Model 2: Attack Classifier (Random Forest)

### Purpose
Categorize detected anomalies into specific attack types for appropriate response.

### Algorithm: Random Forest
- **Type**: Supervised learning
- **Principle**: Ensemble of decision trees voting on classification
- **Implementation**: scikit-learn `RandomForestClassifier`

### How It Works

Random Forest builds multiple decision trees, each trained on random subsets of data and features. The final prediction is the majority vote.

**Example**:
```
Tree 1: packet_count=high, port=80 → HTTP flood
Tree 2: packet_count=high, flags=SYN → SYN flood
Tree 3: duration=short, ports=many → Port scan
...
Majority vote: → "DDoS" (60% confidence)
```

### Training Process

```python
# Collect labeled attack data
attack_data = load_attack_dataset()  # Contains examples of each attack type

# Labels
attack_types = ['NORMAL', 'DDoS', 'PortScan', 'BruteForce', ...]

# Train model
model = RandomForestClassifier(
    n_estimators=100,
    max_depth=10,
    min_samples_split=10
)
model.fit(attack_data[features], attack_data['label'])
```

### Attack Types Recognized

| Attack Type | Characteristics | Example Detection |
|-------------|----------------|-------------------|
| NORMAL | Baseline traffic | Any legitimate flow |
| DDoS | High packet rate, single target | 1000+ packets/sec to one IP |
| PortScan | Many ports, few packets each | Access attempts to 50+ ports |
| BruteForce | Repeated failed connections | 100+ login attempts |
| SQLInjection | Suspicious payload patterns | Detected by Suricata rules |

### Features Used

Same features as anomaly detector, plus:
- **tcp_flags**: SYN/ACK/FIN patterns
- **failed_connections**: Connection attempt failures
- **unique_ports**: Number of different ports accessed

### Output

**Attack Type**: String label (e.g., "DDoS")
**Confidence**: 0.0 to 1.0
- Above 0.6 → High confidence, trigger blocking
- 0.4 to 0.6 → Medium confidence, log and monitor
- Below 0.4 → Low confidence, likely misclassification

**Class Probabilities**: Distribution across all classes
```
{
  'NORMAL': 0.05,
  'DDoS': 0.78,      ← Highest probability
  'PortScan': 0.12,
  'BruteForce': 0.05
}
```

## Model 3: LSTM Classifier (Optional)

### Purpose
Capture temporal patterns in network traffic using sequence learning.

### Algorithm: Long Short-Term Memory (LSTM)
- **Type**: Deep learning, supervised
- **Principle**: Learns patterns over time sequences
- **Implementation**: PyTorch LSTM network

### When to Use

LSTM is beneficial when:
- Attack patterns evolve over time
- Order of packets matters
- You have sufficient training data (10,000+ flows)

**Current Status**: Experimental, not used in primary detection pipeline

### Training Process

```python
# Prepare sequence data
sequences = create_packet_sequences(
    window_size=10,  # 10 packets per sequence
    stride=5         # Overlapping windows
)

# LSTM architecture
model = nn.LSTM(
    input_size=feature_count,
    hidden_size=128,
    num_layers=2,
    dropout=0.2
)

# Training
for epoch in range(100):
    for sequence in sequences:
        prediction = model(sequence)
        loss = criterion(prediction, true_label)
        loss.backward()
        optimizer.step()
```

### Advantages
- Captures temporal dependencies
- Better for slow-developing attacks
- Can detect attack progression

### Disadvantages
- Requires more training data
- Higher computational cost
- Harder to interpret results

## Feature Engineering

### Flow Definition

A flow is a sequence of packets sharing:
- Source IP and port
- Destination IP and port
- Protocol

### Feature Extraction Process

```
Packet 1: src=10.0.1.1:1234, dst=10.0.1.2:80, size=64, time=t0
Packet 2: src=10.0.1.1:1234, dst=10.0.1.2:80, size=128, time=t1
Packet 3: src=10.0.1.1:1234, dst=10.0.1.2:80, size=64, time=t2

Flow aggregation (after 3+ packets):
  packet_count = 3
  byte_count = 256
  duration = t2 - t0
  avg_packet_size = 256 / 3 = 85.3
  inter_arrival_time = [(t1-t0), (t2-t1)]
  iat_mean = mean(inter_arrival_time)
  iat_std = std(inter_arrival_time)
```

### Statistical Features

| Feature | Calculation | Insight |
|---------|-------------|---------|
| Mean IAT | Average time between packets | Regular traffic has consistent IAT |
| Std IAT | Standard deviation of IAT | Attacks often have erratic timing |
| Min IAT | Minimum time between packets | Floods have very low min IAT |
| Max IAT | Maximum time between packets | Scans may have long pauses |

## Training the Models

### Data Collection

1. **Baseline Collection**
   ```bash
   # Run normal traffic for 30 minutes
   python3 ml/data/collector.py --duration 1800 --output baseline.csv
   ```

2. **Attack Simulation**
   ```bash
   # Generate various attacks
   ./scripts/test_attacks.sh
   python3 ml/data/collector.py --duration 300 --output attacks.csv
   ```

3. **Labeling**
   - Baseline data → labeled "NORMAL"
   - Each attack type labeled appropriately
   - Combined into training dataset

### Training Scripts

**Anomaly Detector**:
```bash
python3 ml/training/train_anomaly.py \
  --data ml/data/datasets/baseline.csv \
  --contamination 0.1 \
  --output ml/models/trained/anomaly_detector.pkl
```

**Attack Classifier**:
```bash
python3 ml/training/train_classifier.py \
  --data ml/data/datasets/labeled_flows.csv \
  --test-split 0.2 \
  --output ml/models/trained/attack_classifier.pkl
```

### Model Evaluation

```python
# Metrics tracked during training
accuracy = correct_predictions / total_predictions
precision = true_positives / (true_positives + false_positives)
recall = true_positives / (true_positives + false_negatives)
f1_score = 2 * (precision * recall) / (precision + recall)
```

**Target Metrics**:
- Accuracy: > 95%
- False Positive Rate: < 5%
- True Positive Rate: > 90%

## Real-Time Prediction

### Prediction Pipeline

```
1. Packet arrives at controller
2. Extract features from packet
3. Update flow aggregator
4. If flow has 3+ packets:
   a. Calculate statistical features
   b. Run anomaly detection
   c. If anomaly score > 0.5:
      - Run attack classification
      - Check confidence threshold
      - Trigger blocking if confidence > 60%
5. Return to normal processing
```

### Performance Optimization

**Caching**: Store per-flow state to avoid recomputation
```python
flow_state = {
    'packets': [],
    'last_prediction': None,
    'prediction_count': 0
}
```

**Batching**: Predict every N packets instead of every packet
```python
if flow.packet_count % 10 == 0:  # Predict every 10th packet
    result = ml_predictor.predict(flow)
```

**Thresholding**: Skip ML for obviously normal traffic
```python
if flow.packet_count < 3:
    return  # Not enough data for prediction
```

## Model Updates

### When to Retrain

- New attack types emerge
- False positive rate increases
- Network behavior changes (new applications)
- Quarterly as best practice

### Incremental Learning

For the Random Forest classifier, you can update with new data:

```python
# Load existing model
clf = joblib.load('attack_classifier.pkl')

# Collect new labeled data
new_data = collect_recent_attacks()

# Retrain (Random Forest doesn't support incremental)
# Must retrain on old + new data combined
combined_data = pd.concat([old_data, new_data])
clf.fit(combined_data[features], combined_data['label'])

# Save updated model
joblib.dump(clf, 'attack_classifier.pkl')
```

## Troubleshooting

### High False Positive Rate

**Cause**: Model trained on different network behavior
**Solution**: 
- Collect baseline from your network
- Retrain with local data
- Adjust thresholds upward

### Low Detection Rate

**Cause**: Thresholds too conservative
**Solution**:
- Lower confidence threshold (0.6 → 0.5)
- Increase anomaly sensitivity
- Verify training data quality

### Models Not Loading

**Cause**: Missing dependencies or corrupt files
**Solution**:
```bash
# Verify files exist
ls -lh ml/models/trained/

# Check dependencies
pip install -r ml/requirements.txt

# Retrain if necessary
python3 ml/training/train_anomaly.py
python3 ml/training/train_classifier.py
```

## References

- Isolation Forest: Liu, Ting, and Zhou. "Isolation-based anomaly detection." (2012)
- Random Forest: Breiman. "Random forests." Machine learning (2001)
- Network IDS with ML: Buczak and Guven. "A survey of data mining and machine learning methods for cyber security intrusion detection." (2016)

## Future Enhancements

- [ ] Graph Neural Networks for network topology awareness
- [ ] Reinforcement Learning for adaptive thresholds
- [ ] Transformer models for sequence analysis
- [ ] Federated learning for privacy-preserving training
- [ ] Online learning for real-time model updates
