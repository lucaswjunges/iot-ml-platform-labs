# Lab 3: MQTT with Docker Compose

## Objectives
- Install and configure Mosquitto MQTT broker
- Configure MQTT with local configuration files
- Exchange messages between Node-RED and Frigate
- Understand MQTT topics, QoS, and retained messages
- Implement security with authentication and TLS

## Prerequisites
- Docker and Docker Compose installed
- Completed Lab 1 (Node-RED) and Lab 2 (Frigate)
- Basic understanding of pub/sub messaging

## Part 1: Basic MQTT Setup

### 1.1 Create Directory Structure

```bash
mkdir -p mqtt-lab/{config,data,logs}
cd mqtt-lab
```

### 1.2 Create Mosquitto Configuration

Create `config/mosquitto.conf`:

```conf
# Basic configuration
listener 1883
allow_anonymous true
connection_messages true
log_type all
log_dest stdout

# Persistence
persistence true
persistence_location /mosquitto/data/
persistence_file mosquitto.db

# Logging
log_dest file /mosquitto/log/mosquitto.log
log_type error
log_type warning
log_type notice
log_type information
log_type debug
log_timestamp true

# Websockets (for web clients)
listener 9001
protocol websockets
```

### 1.3 Create Docker Compose File

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  mosquitto:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-broker
    restart: unless-stopped
    ports:
      - "1883:1883"    # MQTT port
      - "9001:9001"    # WebSocket port
    volumes:
      - ./config:/mosquitto/config
      - ./data:/mosquitto/data
      - ./logs:/mosquitto/log
    environment:
      - MOSQUITTO_USERNAME=admin
      - MOSQUITTO_PASSWORD=password123
    networks:
      - mqtt-network

  mqtt-client:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-client
    depends_on:
      - mosquitto
    networks:
      - mqtt-network
    command: sleep infinity  # Keep container running for testing

networks:
  mqtt-network:
    driver: bridge
```

### 1.4 Start MQTT Broker

```bash
# Start the broker
docker-compose up -d mosquitto

# Check logs
docker-compose logs -f mosquitto
```

## Part 2: Testing MQTT Communication

### 2.1 Basic Publish/Subscribe Test

```bash
# Subscribe to test topic (Terminal 1)
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "test/topic" -v

# Publish a message (Terminal 2)
docker-compose exec mqtt-client mosquitto_pub -h mosquitto -t "test/topic" -m "Hello MQTT!"
```

### 2.2 Test Different Message Types

```bash
# JSON message
docker-compose exec mqtt-client mosquitto_pub -h mosquitto -t "sensor/temperature" -m '{"value": 23.5, "unit": "C", "timestamp": "2024-07-11T10:30:00Z"}'

# Retained message
docker-compose exec mqtt-client mosquitto_pub -h mosquitto -t "device/status" -m "online" -r

# QoS levels
docker-compose exec mqtt-client mosquitto_pub -h mosquitto -t "important/data" -m "Critical message" -q 2
```

### 2.3 Monitor All Messages

```bash
# Subscribe to all topics
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "#" -v

# Subscribe to specific pattern
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "sensor/+" -v
```

## Part 3: Integration with Node-RED

### 3.1 Add Node-RED to Docker Compose

Update `docker-compose.yml`:

```yaml
version: '3.8'

services:
  mosquitto:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-broker
    restart: unless-stopped
    ports:
      - "1883:1883"
      - "9001:9001"
    volumes:
      - ./config:/mosquitto/config
      - ./data:/mosquitto/data
      - ./logs:/mosquitto/log
    networks:
      - mqtt-network

  node-red:
    image: nodered/node-red:latest
    container_name: node-red-mqtt
    restart: unless-stopped
    ports:
      - "1880:1880"
    volumes:
      - ./node-red-data:/data
    depends_on:
      - mosquitto
    networks:
      - mqtt-network
    environment:
      - TZ=America/Sao_Paulo

  mqtt-client:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-client
    depends_on:
      - mosquitto
    networks:
      - mqtt-network
    command: sleep infinity

networks:
  mqtt-network:
    driver: bridge
```

### 3.2 Start Full Stack

```bash
# Start all services
docker-compose up -d

# Check all services are running
docker-compose ps
```

### 3.3 Configure Node-RED MQTT

1. Access Node-RED: `http://localhost:1880`
2. Add an **MQTT In** node
3. Configure MQTT broker:
   - Server: `mosquitto`
   - Port: `1883`
   - Topic: `sensor/temperature`
4. Add a **Debug** node and connect them
5. Deploy the flow

### 3.4 Create Node-RED Publisher Flow

Create a flow that publishes sensor data:

1. **Inject** node (every 10 seconds)
2. **Function** node:
   ```javascript
   msg.payload = {
       temperature: Math.random() * 35 + 10,
       humidity: Math.random() * 100,
       timestamp: new Date().toISOString()
   };
   msg.topic = "sensor/livingroom";
   return msg;
   ```
3. **MQTT Out** node (configured to mosquitto broker)

### 3.5 Test Bidirectional Communication

Create control flow:

1. **MQTT In** node listening to `command/lights`
2. **Switch** node checking `msg.payload`:
   - If "on": route to output 1
   - If "off": route to output 2
3. **Function** nodes for each output:
   ```javascript
   // Output 1 (lights on)
   msg.payload = {"status": "on", "brightness": 100};
   msg.topic = "status/lights";
   return msg;
   
   // Output 2 (lights off)
   msg.payload = {"status": "off", "brightness": 0};
   msg.topic = "status/lights";
   return msg;
   ```
4. **MQTT Out** node for status updates

## Part 4: Integration with Frigate

### 4.1 Add Frigate to Docker Compose

Update `docker-compose.yml`:

```yaml
version: '3.8'

services:
  mosquitto:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-broker
    restart: unless-stopped
    ports:
      - "1883:1883"
      - "9001:9001"
    volumes:
      - ./config:/mosquitto/config
      - ./data:/mosquitto/data
      - ./logs:/mosquitto/log
    networks:
      - mqtt-network

  frigate:
    image: ghcr.io/blakeblackshear/frigate:stable
    container_name: frigate-mqtt
    restart: unless-stopped
    privileged: true
    shm_size: 256mb
    ports:
      - "5000:5000"
      - "8971:8971"
    volumes:
      - /etc/localtime:/etc/localtime:ro
      - ./frigate-config:/config
      - ./frigate-media:/media/frigate
      - ./frigate-database:/database
      - type: tmpfs
        target: /tmp/cache
        tmpfs:
          size: 1000000000
    depends_on:
      - mosquitto
    networks:
      - mqtt-network

  node-red:
    image: nodered/node-red:latest
    container_name: node-red-mqtt
    restart: unless-stopped
    ports:
      - "1880:1880"
    volumes:
      - ./node-red-data:/data
    depends_on:
      - mosquitto
    networks:
      - mqtt-network
    environment:
      - TZ=America/Sao_Paulo

  mqtt-client:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-client
    depends_on:
      - mosquitto
    networks:
      - mqtt-network
    command: sleep infinity

networks:
  mqtt-network:
    driver: bridge
```

### 4.2 Configure Frigate MQTT

Create `frigate-config/config.yml`:

```yaml
mqtt:
  enabled: true
  host: mosquitto
  port: 1883
  topic_prefix: frigate
  client_id: frigate
  stats_interval: 60
  user: admin  # We'll add authentication later
  password: password123

database:
  path: /database/frigate.db

model:
  path: /openvino-model/ssdlite_mobilenet_v2.xml
  input_tensor: nhwc
  input_pixel_format: bgr
  width: 300
  height: 300
  labelmap_path: /openvino-model/coco_91cl_bkgr.txt

detect:
  width: 1280
  height: 720
  fps: 5

cameras:
  test_camera:
    ffmpeg:
      inputs:
        - path: https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8
          roles:
            - detect
            - record
    detect:
      width: 1280
      height: 720
      fps: 5
    record:
      enabled: true
      retain:
        days: 7
        mode: active_objects
    snapshots:
      enabled: true
      timestamp: true
      bounding_box: true
    objects:
      track:
        - person
        - car
        - truck
        - cat
        - dog
      filters:
        person:
          min_area: 2000
          threshold: 0.7

record:
  enabled: true
  retain:
    days: 7
    mode: active_objects

snapshots:
  enabled: true
  timestamp: true
  bounding_box: true
  retain:
    default: 14

objects:
  track:
    - person
    - car
    - truck
    - cat
    - dog
  filters:
    person:
      min_area: 2000
      threshold: 0.7

ffmpeg:
  hwaccel_args: preset-cpu
  input_args: preset-rtsp-restream
  output_args:
    record: preset-record-generic-audio-copy
```

### 4.3 Monitor Frigate MQTT Messages

```bash
# Monitor all Frigate messages
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "frigate/#" -v

# Monitor specific events
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "frigate/+/events" -v

# Monitor detection stats
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "frigate/stats" -v
```

### 4.4 Create Node-RED Frigate Integration

Create flows in Node-RED:

1. **MQTT In** node listening to `frigate/+/events`
2. **JSON** node to parse the message
3. **Switch** node to filter events:
   - `msg.payload.type === "new"`
   - `msg.payload.label === "person"`
4. **Function** node to create notification:
   ```javascript
   msg.payload = {
       title: "Person Detected",
       message: `Person detected on ${msg.topic.split('/')[1]} at ${new Date().toLocaleTimeString()}`,
       camera: msg.topic.split('/')[1],
       confidence: msg.payload.score
   };
   return msg;
   ```
5. **Debug** node and **MQTT Out** node for notifications

## Part 5: Security Implementation

### 5.1 Add Authentication

Create `config/passwd`:

```bash
# Create password file
docker-compose exec mosquitto mosquitto_passwd -c /mosquitto/config/passwd admin
# Enter password: password123

# Add more users
docker-compose exec mosquitto mosquitto_passwd /mosquitto/config/passwd node-red
docker-compose exec mosquitto mosquitto_passwd /mosquitto/config/passwd frigate
```

### 5.2 Update Mosquitto Configuration

Update `config/mosquitto.conf`:

```conf
# Basic configuration
listener 1883
allow_anonymous false
password_file /mosquitto/config/passwd
connection_messages true
log_type all
log_dest stdout

# Access Control
acl_file /mosquitto/config/acl.conf

# Persistence
persistence true
persistence_location /mosquitto/data/
persistence_file mosquitto.db

# Logging
log_dest file /mosquitto/log/mosquitto.log
log_type error
log_type warning
log_type notice
log_type information
log_timestamp true

# Websockets
listener 9001
protocol websockets
```

### 5.3 Create Access Control List

Create `config/acl.conf`:

```conf
# Admin user has full access
user admin
topic readwrite #

# Node-RED user
user node-red
topic readwrite sensor/#
topic readwrite command/#
topic readwrite status/#
topic read frigate/#

# Frigate user
user frigate
topic readwrite frigate/#
topic read command/#
```

### 5.4 Add TLS Encryption

Generate certificates:

```bash
# Create certificates directory
mkdir -p config/certs

# Generate CA key
openssl genrsa -out config/certs/ca.key 2048

# Generate CA certificate
openssl req -new -x509 -days 3650 -key config/certs/ca.key -out config/certs/ca.crt -subj "/CN=MQTT-CA"

# Generate server key
openssl genrsa -out config/certs/server.key 2048

# Generate server certificate request
openssl req -new -key config/certs/server.key -out config/certs/server.csr -subj "/CN=mosquitto"

# Generate server certificate
openssl x509 -req -in config/certs/server.csr -CA config/certs/ca.crt -CAkey config/certs/ca.key -CAcreateserial -out config/certs/server.crt -days 3650
```

Update `config/mosquitto.conf`:

```conf
# TLS configuration
listener 8883
cafile /mosquitto/config/certs/ca.crt
certfile /mosquitto/config/certs/server.crt
keyfile /mosquitto/config/certs/server.key
require_certificate false
allow_anonymous false
password_file /mosquitto/config/passwd
```

## Part 6: Advanced Topics

### 6.1 Message Bridging

Configure bridge to external broker:

```conf
# Bridge configuration
connection remote-bridge
address remote-broker.example.com:1883
topic sensor/# out 0
topic command/# in 0
username bridge-user
password bridge-pass
```

### 6.2 Retained Messages and LWT

Create Last Will and Testament:

```bash
# Set LWT message
docker-compose exec mqtt-client mosquitto_pub -h mosquitto -t "device/status" -m "offline" --will-topic "device/status" --will-payload "offline" --will-retain
```

### 6.3 Performance Monitoring

Monitor MQTT performance:

```bash
# Check connection statistics
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "\$SYS/#" -v

# Monitor specific statistics
docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "\$SYS/broker/clients/connected" -v
```

## Part 7: Testing and Validation

### 7.1 Load Testing

```bash
# Multiple subscribers
for i in {1..10}; do
    docker-compose exec mqtt-client mosquitto_sub -h mosquitto -t "test/topic$i" &
done

# Multiple publishers
for i in {1..10}; do
    docker-compose exec mqtt-client mosquitto_pub -h mosquitto -t "test/topic$i" -m "Message $i" &
done
```

### 7.2 Message Validation

Create validation flow in Node-RED:

```javascript
// Message validation function
if (msg.payload.temperature && 
    typeof msg.payload.temperature === 'number' && 
    msg.payload.temperature > -50 && 
    msg.payload.temperature < 100) {
    
    msg.valid = true;
    return [msg, null];
} else {
    msg.error = "Invalid temperature value";
    return [null, msg];
}
```

## Lab Questions and Exercises

### Questions to Answer:

1. **How to configure Mosquitto with local file?**
   - Mount configuration directory as volume
   - Create mosquitto.conf with required settings
   - Use password files for authentication

2. **How to exchange messages between Node-RED and Frigate?**
   - Configure both services to use same MQTT broker
   - Use appropriate topic structure
   - Handle JSON message parsing

3. **What are MQTT QoS levels?**
   - QoS 0: At most once delivery
   - QoS 1: At least once delivery
   - QoS 2: Exactly once delivery

### Exercises:

1. **Create a dashboard** showing all sensor data
2. **Implement message persistence** for critical data
3. **Set up automated backups** for MQTT data
4. **Create alert system** for device offline status
5. **Implement message filtering** based on content
6. **Set up log rotation** for MQTT broker logs

## Troubleshooting

### Common Issues:

1. **Connection refused:**
   - Check firewall settings
   - Verify broker is running
   - Check authentication credentials

2. **Messages not received:**
   - Verify topic subscriptions
   - Check QoS settings
   - Ensure proper network connectivity

3. **High memory usage:**
   - Limit retained messages
   - Configure message persistence
   - Monitor connection counts

## Cleanup

```bash
# Stop all services
docker-compose down

# Remove data (optional)
sudo rm -rf data/ logs/ node-red-data/ frigate-*

# Remove images (optional)
docker rmi eclipse-mosquitto:2.0 nodered/node-red:latest ghcr.io/blakeblackshear/frigate:stable
```

## Next Steps

- Integrate with Home Assistant (Lab 4)
- Add ESP32 devices (Lab 5)
- Implement advanced automation rules
- Set up external broker bridging