# Lab 4: Home Assistant with Docker Compose

## Objectives
- Deploy Home Assistant using Docker Compose
- Play around with Home Assistant interface and features
- Integrate Frigate with Home Assistant
- Set up device discovery and automation
- Create dashboards and manage integrations

## Prerequisites
- Docker and Docker Compose installed
- Completed Lab 2 (Frigate) and Lab 3 (MQTT)
- Basic understanding of home automation concepts

## Part 1: Home Assistant Setup

### 1.1 Create Directory Structure

```bash
mkdir -p homeassistant-lab/{config,media}
cd homeassistant-lab
```

### 1.2 Create Docker Compose File

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  homeassistant:
    container_name: homeassistant
    image: ghcr.io/home-assistant/home-assistant:stable
    volumes:
      - ./config:/config
      - ./media:/media
      - /etc/localtime:/etc/localtime:ro
    restart: unless-stopped
    privileged: true
    network_mode: host
    depends_on:
      - mosquitto
      - frigate

  mosquitto:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-broker-ha
    restart: unless-stopped
    ports:
      - "1883:1883"
      - "9001:9001"
    volumes:
      - ./mosquitto-config:/mosquitto/config
      - ./mosquitto-data:/mosquitto/data
      - ./mosquitto-logs:/mosquitto/log

  frigate:
    image: ghcr.io/blakeblackshear/frigate:stable
    container_name: frigate-ha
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

  node-red:
    image: nodered/node-red:latest
    container_name: node-red-ha
    restart: unless-stopped
    ports:
      - "1880:1880"
    volumes:
      - ./node-red-data:/data
    depends_on:
      - mosquitto
    environment:
      - TZ=America/Sao_Paulo

networks:
  default:
    name: homeassistant-network
```

### 1.3 Create Basic Configurations

Create `mosquitto-config/mosquitto.conf`:

```conf
listener 1883
allow_anonymous true
connection_messages true
log_type all
log_dest stdout

persistence true
persistence_location /mosquitto/data/
persistence_file mosquitto.db

listener 9001
protocol websockets
```

Create `frigate-config/config.yml`:

```yaml
mqtt:
  enabled: true
  host: localhost
  port: 1883
  topic_prefix: frigate
  client_id: frigate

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
  front_door:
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

### 1.4 Start Home Assistant

```bash
# Start all services
docker-compose up -d

# Check logs
docker-compose logs -f homeassistant
```

### 1.5 Initial Home Assistant Setup

1. Access Home Assistant: `http://localhost:8123`
2. Create your first account (admin user)
3. Set up your location and unit system
4. Skip mobile app setup for now
5. Complete the onboarding process

## Part 2: Exploring Home Assistant

### 2.1 Dashboard Overview

Explore the default dashboard:
- **Overview**: Main dashboard with discovered devices
- **Map**: Location-based view
- **Logbook**: Event history
- **History**: Graphs and charts
- **Developer Tools**: Testing and debugging

### 2.2 Add Test Devices

Add some virtual devices for testing:

Create `config/configuration.yaml`:

```yaml
# Basic configuration
homeassistant:
  name: "Home Lab"
  latitude: -23.5505
  longitude: -46.6333
  elevation: 760
  unit_system: metric
  time_zone: "America/Sao_Paulo"

# Enable default config
default_config:

# Test sensors
sensor:
  - platform: template
    sensors:
      living_room_temperature:
        friendly_name: "Living Room Temperature"
        unit_of_measurement: "°C"
        value_template: "{{ (20 + (now().hour * 0.5)) | round(1) }}"
      
      outdoor_humidity:
        friendly_name: "Outdoor Humidity"
        unit_of_measurement: "%"
        value_template: "{{ (50 + (now().minute * 0.8)) | round(0) }}"

# Test switches
switch:
  - platform: template
    switches:
      living_room_lights:
        friendly_name: "Living Room Lights"
        value_template: "{{ states('input_boolean.living_room_lights') }}"
        turn_on:
          service: input_boolean.turn_on
          target:
            entity_id: input_boolean.living_room_lights
        turn_off:
          service: input_boolean.turn_off
          target:
            entity_id: input_boolean.living_room_lights

# Input helpers
input_boolean:
  living_room_lights:
    name: "Living Room Lights State"
    initial: false

input_number:
  thermostat_temperature:
    name: "Thermostat Temperature"
    initial: 22
    min: 10
    max: 30
    step: 0.5
    unit_of_measurement: "°C"

input_select:
  house_mode:
    name: "House Mode"
    options:
      - "Home"
      - "Away"
      - "Sleep"
      - "Vacation"
    initial: "Home"

# Automations
automation:
  - alias: "Welcome Home"
    trigger:
      - platform: state
        entity_id: input_select.house_mode
        to: "Home"
    action:
      - service: switch.turn_on
        target:
          entity_id: switch.living_room_lights
      - service: notify.persistent_notification
        data:
          message: "Welcome home! Lights turned on."
          title: "Home Automation"

  - alias: "Leaving Home"
    trigger:
      - platform: state
        entity_id: input_select.house_mode
        to: "Away"
    action:
      - service: switch.turn_off
        target:
          entity_id: switch.living_room_lights
      - service: notify.persistent_notification
        data:
          message: "Goodbye! All lights turned off."
          title: "Home Automation"

# MQTT integration
mqtt:
  broker: localhost
  port: 1883
  discovery: true
  discovery_prefix: homeassistant

# Recorder (database)
recorder:
  purge_keep_days: 30
  include:
    domains:
      - sensor
      - switch
      - automation
      - camera
      - binary_sensor
```

### 2.3 Restart Home Assistant

```bash
# Restart to apply configuration
docker-compose restart homeassistant

# Check logs for errors
docker-compose logs -f homeassistant
```

## Part 3: Integrating Frigate

### 3.1 Add Frigate Integration

1. Go to **Settings** → **Devices & Services**
2. Click **Add Integration**
3. Search for "Frigate"
4. Enter Frigate URL: `http://localhost:5000`
5. Complete the integration setup

### 3.2 Configure Frigate in Home Assistant

Add to `config/configuration.yaml`:

```yaml
# Frigate integration
frigate:
  url: http://localhost:5000

# Camera entities
camera:
  - platform: frigate
    name: "Front Door Camera"
    camera_name: "front_door"
    
# Binary sensors for object detection
binary_sensor:
  - platform: frigate
    name: "Front Door Person"
    camera_name: "front_door"
    object_type: "person"
    
  - platform: frigate
    name: "Front Door Car"
    camera_name: "front_door"
    object_type: "car"

# Sensors for detection statistics
sensor:
  - platform: frigate
    name: "Front Door Detection FPS"
    camera_name: "front_door"
    sensor_type: "detection_fps"
    
  - platform: frigate
    name: "Front Door Process FPS"
    camera_name: "front_door"
    sensor_type: "process_fps"
```

### 3.3 Create Frigate Automations

Add automations for Frigate events:

```yaml
automation:
  - alias: "Person Detected at Front Door"
    trigger:
      - platform: state
        entity_id: binary_sensor.front_door_person
        to: "on"
    action:
      - service: notify.persistent_notification
        data:
          message: "Person detected at front door!"
          title: "Security Alert"
      - service: light.turn_on
        target:
          entity_id: light.front_door_light
        data:
          brightness: 255
      - delay: "00:05:00"
      - service: light.turn_off
        target:
          entity_id: light.front_door_light

  - alias: "Car Detected"
    trigger:
      - platform: state
        entity_id: binary_sensor.front_door_car
        to: "on"
    action:
      - service: notify.persistent_notification
        data:
          message: "Vehicle detected!"
          title: "Driveway Alert"
```

### 3.4 Create Frigate Dashboard

1. Go to **Overview** dashboard
2. Click **Edit Dashboard**
3. Add cards:
   - **Picture Entity Card** for camera feed
   - **Entity Card** for detection sensors
   - **History Graph Card** for detection timeline
   - **Logbook Card** for events

## Part 4: Advanced Home Assistant Features

### 4.1 Create Custom Dashboard

Create a new dashboard:

1. Go to **Overview** → **Edit Dashboard**
2. Add a new view called "Security"
3. Add cards:

```yaml
# Example dashboard configuration
views:
  - title: "Security"
    cards:
      - type: "picture-entity"
        entity: "camera.front_door_camera"
        camera_view: "live"
        
      - type: "entities"
        title: "Detection Status"
        entities:
          - binary_sensor.front_door_person
          - binary_sensor.front_door_car
          - sensor.front_door_detection_fps
          - sensor.front_door_process_fps
          
      - type: "history-graph"
        title: "Detection History"
        entities:
          - binary_sensor.front_door_person
          - binary_sensor.front_door_car
        hours_to_show: 24
        
      - type: "logbook"
        title: "Recent Events"
        entities:
          - binary_sensor.front_door_person
          - binary_sensor.front_door_car
        hours_to_show: 6
```

### 4.2 Set Up Notifications

Configure notification services:

```yaml
notify:
  - name: "file_notifications"
    platform: file
    filename: "/config/notifications.log"
    
  - name: "email_notifications"
    platform: smtp
    server: smtp.gmail.com
    port: 587
    timeout: 15
    sender: your-email@gmail.com
    encryption: starttls
    username: your-email@gmail.com
    password: your-app-password
    recipient: recipient@gmail.com
    sender_name: "Home Assistant"
```

### 4.3 Create Scenes

Add scenes for different situations:

```yaml
scene:
  - name: "Movie Night"
    entities:
      switch.living_room_lights:
        state: "off"
      input_select.house_mode:
        state: "Home"
        
  - name: "Security Mode"
    entities:
      switch.living_room_lights:
        state: "on"
      input_select.house_mode:
        state: "Away"
        
  - name: "Good Night"
    entities:
      switch.living_room_lights:
        state: "off"
      input_select.house_mode:
        state: "Sleep"
```

### 4.4 Add Scripts

Create reusable scripts:

```yaml
script:
  security_check:
    alias: "Perform Security Check"
    sequence:
      - service: camera.snapshot
        target:
          entity_id: camera.front_door_camera
        data:
          filename: "/config/www/security_snapshot.jpg"
      - service: notify.persistent_notification
        data:
          message: "Security check completed. Snapshot saved."
          title: "Security System"
          
  arm_security:
    alias: "Arm Security System"
    sequence:
      - service: input_select.select_option
        target:
          entity_id: input_select.house_mode
        data:
          option: "Away"
      - service: script.security_check
      - service: notify.persistent_notification
        data:
          message: "Security system armed."
          title: "Security System"
```

## Part 5: MQTT Integration

### 5.1 Test MQTT Sensors

Add MQTT sensors to `configuration.yaml`:

```yaml
sensor:
  - platform: mqtt
    name: "Living Room Temperature"
    state_topic: "sensor/livingroom/temperature"
    unit_of_measurement: "°C"
    value_template: "{{ value_json.temperature }}"
    
  - platform: mqtt
    name: "Living Room Humidity"
    state_topic: "sensor/livingroom/humidity"
    unit_of_measurement: "%"
    value_template: "{{ value_json.humidity }}"

switch:
  - platform: mqtt
    name: "Living Room Lights"
    state_topic: "switch/livingroom/lights/state"
    command_topic: "switch/livingroom/lights/set"
    payload_on: "ON"
    payload_off: "OFF"
    state_on: "ON"
    state_off: "OFF"
    optimistic: false
    retain: true
```

### 5.2 Publish Test Data

```bash
# Publish sensor data
docker-compose exec mosquitto mosquitto_pub -h localhost -t "sensor/livingroom/temperature" -m '{"temperature": 23.5}'
docker-compose exec mosquitto mosquitto_pub -h localhost -t "sensor/livingroom/humidity" -m '{"humidity": 45}'

# Test switch commands
docker-compose exec mosquitto mosquitto_pub -h localhost -t "switch/livingroom/lights/state" -m "OFF"
```

### 5.3 Create MQTT Automations

```yaml
automation:
  - alias: "High Temperature Alert"
    trigger:
      - platform: numeric_state
        entity_id: sensor.living_room_temperature
        above: 30
    action:
      - service: notify.persistent_notification
        data:
          message: "Temperature is too high: {{ states('sensor.living_room_temperature') }}°C"
          title: "Temperature Alert"
          
  - alias: "MQTT Light Control"
    trigger:
      - platform: state
        entity_id: input_boolean.living_room_lights
    action:
      - service: mqtt.publish
        data:
          topic: "switch/livingroom/lights/set"
          payload: "{{ 'ON' if trigger.to_state.state == 'on' else 'OFF' }}"
          retain: true
```

## Part 6: Device Discovery and Integration

### 6.1 Enable Device Discovery

Add to `configuration.yaml`:

```yaml
# Enable discovery
discovery:
  ignore:
    - apple_tv
    - google_cast

# Enable Zero-conf/Bonjour
zeroconf:

# Enable SSDP
ssdp:

# Enable USB device discovery
usb:
```

### 6.2 Add Network Devices

```yaml
# Network device tracking
device_tracker:
  - platform: ping
    hosts:
      admin_laptop: 192.168.1.100
      admin_phone: 192.168.1.101
    
# Wake on LAN
wake_on_lan:

switch:
  - platform: wake_on_lan
    name: "Office Computer"
    mac: "00:11:22:33:44:55"
    host: 192.168.1.150
```

### 6.3 Create Presence Detection

```yaml
binary_sensor:
  - platform: template
    sensors:
      someone_home:
        friendly_name: "Someone Home"
        value_template: >-
          {{ is_state('device_tracker.admin_laptop', 'home') or
             is_state('device_tracker.admin_phone', 'home') }}

automation:
  - alias: "Someone Arrives Home"
    trigger:
      - platform: state
        entity_id: binary_sensor.someone_home
        to: "on"
    action:
      - service: scene.turn_on
        target:
          entity_id: scene.welcome_home
      - service: notify.persistent_notification
        data:
          message: "Welcome home!"
          title: "Presence Detection"
```

## Part 7: System Monitoring

### 7.1 Add System Monitoring

```yaml
sensor:
  - platform: systemmonitor
    resources:
      - type: disk_use_percent
        arg: /
      - type: memory_use_percent
      - type: processor_use
      - type: last_boot
      
  - platform: command_line
    name: "Docker Containers"
    command: "docker ps --format 'table {{.Names}}' | wc -l"
    
  - platform: file
    name: "Home Assistant Log Size"
    file_path: /config/home-assistant.log
    value_template: "{{ (value | int / 1024 / 1024) | round(2) }}"
    unit_of_measurement: "MB"
```

### 7.2 Create System Alerts

```yaml
automation:
  - alias: "High CPU Usage"
    trigger:
      - platform: numeric_state
        entity_id: sensor.processor_use
        above: 80
        for: "00:05:00"
    action:
      - service: notify.persistent_notification
        data:
          message: "High CPU usage detected: {{ states('sensor.processor_use') }}%"
          title: "System Alert"
          
  - alias: "Low Disk Space"
    trigger:
      - platform: numeric_state
        entity_id: sensor.disk_use_percent
        above: 85
    action:
      - service: notify.persistent_notification
        data:
          message: "Low disk space: {{ states('sensor.disk_use_percent') }}% used"
          title: "Storage Alert"
```

## Lab Questions and Exercises

### Questions to Answer:

1. **What can you do with Home Assistant?**
   - Home automation and device control
   - Data visualization and monitoring
   - Integration with hundreds of services
   - Custom automation rules and scripts

2. **How does Frigate integrate with Home Assistant?**
   - Through MQTT messages for events
   - Camera entities for live streams
   - Binary sensors for object detection
   - Automation triggers for security events

3. **What are the main components of Home Assistant?**
   - Entities (devices, sensors, switches)
   - Services (actions that can be called)
   - Automations (event-driven actions)
   - Scripts (reusable action sequences)

### Exercises:

1. **Create a weather dashboard** using online weather APIs
2. **Set up energy monitoring** with virtual power sensors
3. **Create a security system** with multiple cameras and sensors
4. **Build a plant monitoring system** with moisture sensors
5. **Implement a morning routine** automation
6. **Create a mobile-friendly dashboard** for remote control

## Troubleshooting

### Common Issues:

1. **Configuration errors:**
   - Check YAML syntax
   - Validate configuration in Developer Tools
   - Review home-assistant.log

2. **Integration problems:**
   - Verify network connectivity
   - Check service URLs and ports
   - Restart integrations

3. **Performance issues:**
   - Monitor system resources
   - Optimize database settings
   - Reduce automation frequency

### Debugging Tools:

```yaml
# Enable debug logging
logger:
  default: info
  logs:
    homeassistant.components.mqtt: debug
    homeassistant.components.frigate: debug
    homeassistant.components.automation: debug
```

## Cleanup

```bash
# Stop all services
docker-compose down

# Remove data (optional)
sudo rm -rf config/ mosquitto-* frigate-* node-red-data/

# Remove images (optional)
docker rmi ghcr.io/home-assistant/home-assistant:stable
docker rmi ghcr.io/blakeblackshear/frigate:stable
docker rmi eclipse-mosquitto:2.0
```

## Next Steps

- Add ESP32 devices (Lab 5)
- Create advanced automations
- Set up remote access with SSL
- Implement voice control
- Add more integrations and sensors