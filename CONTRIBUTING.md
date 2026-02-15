# Contributing to SDN-ML-Project_Final

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:

1. **Search existing issues** to avoid duplicates
2. **Create a new issue** with:
   - Clear title describing the problem
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - Your environment (OS, Python version, etc.)
   - Relevant logs or error messages

### Submitting Code

1. **Fork the repository** to your GitHub account

2. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes** following our coding standards

4. **Test your changes**:
   ```bash
   # Run the system
   ./scripts/start_controller.sh
   sudo ./scripts/start_topology.sh
   ./scripts/start_suricata.sh
   
   # Test functionality
   ./scripts/test_attacks.sh
   ```

5. **Commit with clear messages**:
   ```bash
   git commit -m "Add feature: brief description"
   ```

6. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request** with:
   - Description of changes
   - Why the change is needed
   - Any breaking changes
   - Related issue numbers

## Coding Standards

### Python Code

Follow PEP 8 style guide:

```python
# Good
def process_packet(packet, dpid):
    """Process incoming packet and extract features.
    
    Args:
        packet: Packet object to process
        dpid: Datapath ID of the switch
        
    Returns:
        Dictionary of extracted features
    """
    features = {}
    # ... implementation
    return features

# Bad
def process_packet(p,d):  # Unclear names, no docstring
    f={}
    return f
```

### Documentation

- Add docstrings to all public functions and classes
- Update README.md if adding new features
- Document configuration options
- Include examples for complex functionality

### Commit Messages

Good commit messages:
- `Add support for IPv6 flow analysis`
- `Fix: Memory leak in flow collector`
- `Update: Improve ML model accuracy`
- `Docs: Add troubleshooting section`

Poor commit messages:
- `fixed stuff`
- `updates`
- `asdf`

## Development Setup

### Environment Setup

```bash
# Clone your fork
git clone https://github.com/your-username/sdn-ml-security.git
cd sdn-ml-security

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
pip install -r ml/requirements.txt

# Install development tools
pip install pytest flake8 black
```

### Testing

Before submitting, ensure:

1. **Code passes linting**:
   ```bash
   flake8 controller/ ml/
   ```

2. **Code is formatted**:
   ```bash
   black controller/ ml/
   ```

3. **System runs without errors**:
   - Controller starts
   - Topology creates successfully
   - Suricata connects
   - ML models load

4. **Functionality works**:
   - Test with attack simulations
   - Verify blocking behavior
   - Check logs for errors

## Project Structure

When adding new features, maintain the existing structure:

```
sdn-ml-security/
├── controller/          # SDN controller code
│   └── ryu_controller.py
├── ml/                  # Machine learning components
│   ├── data/           # Data collection
│   ├── models/         # Model definitions
│   ├── training/       # Training scripts
│   └── inference/      # Real-time prediction
├── topology/           # Network topology
├── config/             # Configuration files
├── scripts/            # Utility scripts
└── docs/               # Documentation
```

## Areas for Contribution

### High Priority

- [ ] REST API for controller management
- [ ] Web dashboard for monitoring
- [ ] Support for additional ML models
- [ ] Performance optimizations
- [ ] Unit tests
- [ ] Integration tests

### Medium Priority

- [ ] IPv6 support
- [ ] VLAN tagging
- [ ] Multi-controller clustering
- [ ] Database backend for state
- [ ] Prometheus metrics export

### Documentation

- [ ] Video tutorials
- [ ] Architecture diagrams
- [ ] API documentation
- [ ] Deployment guides
- [ ] Best practices guide

## Code Review Process

All submissions go through code review:

1. **Automated checks** run on PR creation
2. **Maintainer review** for code quality and design
3. **Testing** on test environment
4. **Feedback** provided within 48 hours
5. **Merge** after approval and passing all checks

## Questions?

- **General questions**: Open a GitHub issue
- **Security concerns**: Email maintainers privately
- **Feature requests**: Create an issue with [Feature Request] tag

## Recognition

Contributors will be:
- Listed in CONTRIBUTORS.md
- Mentioned in release notes
- Credited in documentation

Thank you for helping improve SDN-ML-Security!
