# IoT ML Integration Platform - Complete Labs

[![Docker](https://img.shields.io/badge/Docker-20.10+-blue.svg)](https://www.docker.com/)
[![MQTT](https://img.shields.io/badge/MQTT-Mosquitto-purple.svg)](https://mosquitto.org/)
[![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)](https://www.python.org/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

> Production-ready IoT and ML integration platform demonstrating end-to-end data pipelines, containerized microservices, and AI-powered edge computing applications.

## 🎯 Overview

Complete IoT ecosystem showcasing **industrial IoT protocols**, **AI integration**, **microservices architecture**, and **edge computing**. Essential skills for ML Engineers deploying models in production environments with real-time data pipelines.

**Key Achievement:** Five integrated labs demonstrating complete IoT → ML → Automation pipeline with Docker orchestration.

---

## 🏗️ Architecture

```
┌───────────────────────────────────────────────────────────────┐
│              IoT ML Integration Platform                      │
├───────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────┐      ┌─────────────────┐      ┌──────────┐ │
│  │   ESP32      │──────▶│     ESPHome     │──────▶│   MQTT   │ │
│  │  Sensors     │      │   (Firmware)    │      │  Broker  │ │
│  └──────────────┘      └─────────────────┘      └────┬─────┘ │
│                                                        │       │
│                                                        ▼       │
│  ┌──────────────┐      ┌─────────────────┐      ┌──────────┐ │
│  │   Camera     │──────▶│    Frigate      │──────▶│   Home   │ │
│  │   (RTSP)     │      │   AI Detection  │      │Assistant │ │
│  └──────────────┘      └─────────────────┘      └────┬─────┘ │
│                                                        │       │
│                                                        ▼       │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                     Node-RED                              │ │
│  │           Visual Programming & Automation                 │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                 │
│  All services orchestrated with Docker Compose                 │
└───────────────────────────────────────────────────────────────┘
```

---

## 🚀 Key Features

### Production ML & IoT Integration
- ✅ **AI-Powered Video Analytics** - Frigate NVR with real-time object detection
- ✅ **MQTT Data Pipelines** - Industrial-grade messaging protocol (ISO/IEC 20922)
- ✅ **Edge Computing** - ESP32/ESP8266 firmware with ESPHome
- ✅ **Microservices Architecture** - Docker Compose orchestration
- ✅ **Real-Time Processing** - Event-driven data pipelines

### IoT & Industrial Protocols
- ✅ **MQTT Messaging** - Pub/sub architecture for IoT communication
- ✅ **ESP32 Integration** - Embedded systems and sensor networks
- ✅ **RTSP Streaming** - Real-time video protocol handling
- ✅ **API Integration** - RESTful APIs and webhooks
- ✅ **Data Persistence** - Volume management and databases

### DevOps & System Design
- ✅ **Container Orchestration** - Multi-service Docker Compose setups
- ✅ **Configuration Management** - YAML-based declarative configs
- ✅ **Network Architecture** - Port mapping and service isolation
- ✅ **Volume Management** - Data persistence strategies
- ✅ **Multi-Instance Deployment** - Load balancing and redundancy

---

## 📁 Project Structure

```
iot-ml-platform-labs/
├── lab01-node-red/              # Visual programming platform
│   ├── docker-compose.yml       # Single instance
│   ├── docker-compose-multi.yml # Multi-instance (HA)
│   └── node-red-data/          # Persistent data
├── lab02-frigate/              # AI-powered NVR
│   ├── docker-compose.yml
│   ├── config/                 # Detection configuration
│   │   └── config.yml
│   └── database/               # Event database
├── lab03-mqtt/                 # MQTT broker
│   ├── docker-compose.yml
│   └── config/
│       └── mosquitto.conf
├── lab04-home-assistant/       # Automation platform
│   ├── docker-compose.yml
│   └── config/
│       └── configuration.yaml
├── lab05-esphome/             # ESP32/ESP8266 firmware
│   ├── docker-compose.yml
│   └── config/
│       └── esp32-sensor-node.yaml
└── lab*.md                    # Detailed documentation
```

---

## 🛠️ Technology Stack

### Machine Learning & AI
- **Frigate NVR** - AI-powered object detection and tracking
- **TensorFlow Lite** - Edge model deployment
- **OpenCV** - Computer vision preprocessing

### IoT & Edge Computing
- **MQTT (Mosquitto)** - Message broker (QoS 0, 1, 2)
- **ESPHome** - ESP32/ESP8266 firmware framework
- **Node-RED** - Flow-based visual programming
- **Home Assistant** - Home automation and IoT hub

### DevOps & Infrastructure
- **Docker** - Containerization
- **Docker Compose** - Service orchestration
- **YAML** - Configuration as code
- **Shell Scripting** - Automation

---

## 📊 Lab Overview

### Lab 1: Node-RED - Visual Programming
**Skills:** Flow-based programming, multi-instance deployment, data backup
```bash
cd lab01-node-red
docker compose up -d
# Access: http://localhost:1880
```
**Key Features:**
- Single and multi-instance configurations
- Data persistence with volume mounts
- Visual automation flow design
- API integration capabilities

---

### Lab 2: Frigate - AI Video Analytics
**Skills:** Computer vision, AI deployment, video stream processing
```bash
cd lab02-frigate
docker compose up -d
# Access: http://localhost:5000
```
**Key Features:**
- Real-time object detection
- MQTT event publishing
- Recording and snapshot management
- GPU/TPU acceleration support

---

### Lab 3: MQTT - Message Broker
**Skills:** Pub/sub messaging, IoT protocols, QoS management
```bash
cd lab03-mqtt
docker compose up -d
# Test: mosquitto_pub -h localhost -p 1883 -t test -m "Hello"
```
**Key Features:**
- Lightweight IoT messaging (ISO/IEC 20922)
- Message persistence and QoS
- Topic-based routing
- Service-to-service communication

---

### Lab 4: Home Assistant - Automation Hub
**Skills:** IoT integration, automation rules, dashboard design
```bash
cd lab04-home-assistant
docker compose up -d
# Access: http://localhost:8123
```
**Key Features:**
- Centralized device management
- Automation rule engine
- Custom dashboards
- Historical data analysis

---

### Lab 5: ESPHome - Edge Firmware
**Skills:** Embedded systems, sensor integration, OTA updates
```bash
cd lab05-esphome
docker compose up -d
# Access: http://localhost:6052
```
**Key Features:**
- ESP32/ESP8266 firmware compilation
- Sensor definitions (DHT22, PIR, etc.)
- OTA (Over-The-Air) updates
- Home Assistant auto-discovery

---

## 🎓 Skills Demonstrated

This project showcases essential ML Engineer production skills:

1. **End-to-End Data Pipelines**: Sensor → MQTT → Processing → Storage
2. **AI Integration**: Deploying ML models (Frigate) in production
3. **Microservices Architecture**: Docker orchestration of multiple services
4. **IoT Protocols**: MQTT, RTSP, HTTP/REST APIs
5. **Edge Computing**: ESP32 firmware and sensor networks
6. **System Design**: Scalable, modular architecture
7. **DevOps Practices**: Configuration as code, containerization

---

## 🚀 Quick Start

### Prerequisites
- Docker 20.10+
- Docker Compose
- RTSP camera or mobile camera with IP Webcam app (for Frigate)
- ESP32/ESP8266 (optional, for ESPHome)

### Installation

```bash
# Clone the repository
git clone https://github.com/lucaswjunges/iot-ml-platform-labs.git
cd iot-ml-platform-labs

# Start any lab
cd lab01-node-red
docker compose up -d

# Check status
docker compose ps

# View logs
docker compose logs -f
```

### Complete Platform Deployment

To run all services together:
```bash
# Start MQTT broker first (required by other services)
cd lab03-mqtt && docker compose up -d && cd ..

# Start other services
cd lab01-node-red && docker compose up -d && cd ..
cd lab02-frigate && docker compose up -d && cd ..
cd lab04-home-assistant && docker compose up -d && cd ..
cd lab05-esphome && docker compose up -d && cd ..
```

---

## 📈 Use Cases

### Industrial Applications
- **Factory IoT**: Sensor data collection and processing
- **Predictive Maintenance**: ML models monitoring equipment
- **Quality Control**: AI-powered visual inspection
- **Smart Manufacturing**: Automated production monitoring

### Smart Infrastructure
- **Building Automation**: HVAC, lighting, security integration
- **Smart Cities**: Traffic monitoring, environmental sensors
- **Energy Management**: Real-time consumption monitoring
- **Security Systems**: AI-powered surveillance and alerts

---

## 🌍 European Compliance

- ✅ **GDPR Compliant** - Local processing, no cloud dependencies
- ✅ **ISO/IEC Standards** - MQTT (ISO/IEC 20922)
- ✅ **Open Source** - Transparent and auditable
- ✅ **Energy Efficient** - Edge computing reduces cloud costs
- ✅ **Privacy-First** - On-premise data processing

---

## 🔧 Configuration Examples

### MQTT Configuration
```yaml
# lab03-mqtt/config/mosquitto.conf
listener 1883
allow_anonymous true
persistence true
persistence_location /mosquitto/data/
log_dest file /mosquitto/log/mosquitto.log
```

### Frigate AI Configuration
```yaml
# lab02-frigate/config/config.yml
mqtt:
  host: mosquitto
  port: 1883

detectors:
  cpu:
    type: cpu

cameras:
  test_camera:
    ffmpeg:
      inputs:
        - path: rtsp://camera:554/stream
    detect:
      enabled: true
      width: 640
      height: 480
```

### ESPHome Sensor Node
```yaml
# lab05-esphome/config/esp32-sensor-node.yaml
esphome:
  name: esp32-sensor-node
  platform: ESP32
  board: nodemcu-32s

mqtt:
  broker: mosquitto
  port: 1883

sensor:
  - platform: dht
    pin: GPIO4
    temperature:
      name: "Temperature"
    humidity:
      name: "Humidity"
```

---

## 📝 Documentation

Each lab includes:
- **Detailed markdown guide** (`lab0X_*.md`)
- **Docker Compose configuration**
- **Service-specific config files**
- **Testing instructions**
- **Troubleshooting tips**

---

## 🎯 Key Learnings

This project demonstrates:

1. **Production IoT Architecture** - Scalable microservices design
2. **ML Deployment** - AI models in real-world applications
3. **Data Pipeline Engineering** - Sensor → Processing → Storage
4. **Container Orchestration** - Multi-service Docker management
5. **Industrial Protocols** - MQTT, RTSP, HTTP APIs
6. **Edge Computing** - ESP32 firmware and embedded systems
7. **System Integration** - Connecting disparate services

---

## 🚧 Future Enhancements

- [ ] Kubernetes deployment for production scale
- [ ] Prometheus + Grafana monitoring
- [ ] Custom ML model training for Frigate
- [ ] Multi-camera support with load balancing
- [ ] TLS/SSL encryption for MQTT
- [ ] Database analytics and dashboards
- [ ] Automated testing pipeline

---

## 🤝 Contributing

This project was developed during an engineering internship at 3Fi, demonstrating production IoT and ML integration for industrial applications.

---

## 👨‍💻 Author

**Lucas William Junges**
- Control & Automation Engineer | ML Specialist
- 🇪🇺 EU Work Authorization (Italian Citizenship)
- 📧 lucaswilliamjunges@gmail.com
- 💼 [LinkedIn](https://linkedin.com/in/lucaswilliamjunges)
- 🌐 [Portfolio](https://lucaswjunges.github.io)

---

## 📄 License

MIT License - See LICENSE file for details

---

## 🙏 Acknowledgments

- **3Fi** - Internship opportunity and project guidance
- **Home Assistant Community** - Excellent documentation and support
- **Frigate NVR** - Open-source AI NVR platform
- **ESPHome** - ESP32/ESP8266 firmware framework

---

**Built with ❤️ for Industrial IoT and ML Engineering**

*Demonstrating production-ready systems for European Industry 4.0*
