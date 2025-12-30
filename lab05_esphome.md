# Lab 5: ESPHome with Docker Compose

## Objectives
- Deploy ESPHome using Docker Compose
- Play around with ESPHome web interface
- Add and configure ESP32 devices
- Integrate ESP32 with Home Assistant
- Create sensors and automation with physical hardware

## Prerequisites
- Docker and Docker Compose installed
- Completed Lab 4 (Home Assistant)
- ESP32 development board
- Basic electronic components (LED, resistor, sensor)
- USB cable for ESP32 programming

## Part 1: ESPHome Setup

### 1.1 Create Directory Structure

```bash
mkdir -p esphome-lab/{config,cache}
cd esphome-lab
```

### 1.2 Create Docker Compose File

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  esphome:
    container_name: esphome
    image: ghcr.io/esphome/esphome:stable
    volumes:
      - ./config:/config
      - ./cache:/cache
      - /etc/localtime:/etc/localtime:ro
    restart: unless-stopped
    privileged: true
    network_mode: host
    environment:
      - USERNAME=admin
      - PASSWORD=admin123
      - ESPHOME_DASHBOARD_USE_PING=true

  homeassistant:
    container_name: homeassistant-esp
    image: ghcr.io/home-assistant/home-assistant:stable
    volumes:
      - ./ha-config:/config
      - ./ha-media:/media
      - /etc/localtime:/etc/localtime:ro
    restart: unless-stopped
    privileged: true
    network_mode: host
    depends_on:
      - mosquitto

  mosquitto:
    image: eclipse-mosquitto:2.0
    container_name: mqtt-broker-esp
    restart: unless-stopped
    ports:
      - "1883:1883"
      - "9001:9001"
    volumes:
      - ./mosquitto-config:/mosquitto/config
      - ./mosquitto-data:/mosquitto/data
      - ./mosquitto-logs:/mosquitto/log

networks:
  default:
    name: esphome-network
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

Create `ha-config/configuration.yaml`:

```yaml
# Basic Home Assistant configuration
homeassistant:
  name: "ESP Home Lab"
  latitude: -23.5505
  longitude: -46.6333
  elevation: 760
  unit_system: metric
  time_zone: "America/Sao_Paulo"

# Enable default config
default_config:

# ESPHome integration
esphome:

# MQTT integration
mqtt:
  broker: localhost
  port: 1883
  discovery: true
  discovery_prefix: homeassistant

# Logger
logger:
  default: info
  logs:
    homeassistant.components.esphome: debug
```

### 1.4 Start ESPHome

```bash
# Start services
docker-compose up -d

# Check logs
docker-compose logs -f esphome
```

### 1.5 Access ESPHome Dashboard

Open browser: `http://localhost:6052`

Login with:
- Username: `admin`
- Password: `admin123`

## Part 2: Creating Your First ESP32 Device

### 2.1 Add New Device in ESPHome

1. Click **+ NEW DEVICE**
2. Choose **Continue**
3. Enter device name: `esp32-sensor-node`
4. Select **ESP32**
5. Choose your board type (e.g., ESP32 Dev Module)
6. Enter WiFi credentials
7. Click **SKIP** for encryption key (we'll set it later)

### 2.2 Basic ESP32 Configuration

The generated configuration will look like this:

```yaml
esphome:
  name: esp32-sensor-node
  friendly_name: ESP32 Sensor Node

esp32:
  board: esp32dev
  framework:
    type: arduino

# Enable logging
logger:

# Enable Home Assistant API
api:
  encryption:
    key: "YOUR_ENCRYPTION_KEY_HERE"

ota:
  password: "YOUR_OTA_PASSWORD_HERE"

wifi:
  ssid: "YOUR_WIFI_SSID"
  password: "YOUR_WIFI_PASSWORD"

  # Enable fallback hotspot (captive portal) in case wifi connection fails
  ap:
    ssid: "Esp32-Sensor-Node Fallback Hotspot"
    password: "YOUR_FALLBACK_PASSWORD"

captive_portal:
```

### 2.3 Add Sensors and Components

Edit the configuration to add sensors:

```yaml
esphome:
  name: esp32-sensor-node
  friendly_name: ESP32 Sensor Node

esp32:
  board: esp32dev
  framework:
    type: arduino

# Enable logging
logger:
  level: DEBUG

# Enable Home Assistant API
api:
  encryption:
    key: "YOUR_ENCRYPTION_KEY_HERE"

ota:
  password: "YOUR_OTA_PASSWORD_HERE"

wifi:
  ssid: "YOUR_WIFI_SSID"
  password: "YOUR_WIFI_PASSWORD"

  # Enable fallback hotspot
  ap:
    ssid: "Esp32-Sensor-Node Fallback Hotspot"
    password: "YOUR_FALLBACK_PASSWORD"

captive_portal:

# Web server for debugging
web_server:
  port: 80

# Status LED
status_led:
  pin: GPIO2

# I2C bus for sensors
i2c:
  sda: GPIO21
  scl: GPIO22
  scan: true
  id: bus_a

# SPI bus for other sensors
spi:
  clk_pin: GPIO18
  mosi_pin: GPIO23
  miso_pin: GPIO19

# Internal sensors
sensor:
  # WiFi Signal Strength
  - platform: wifi_signal
    name: "WiFi Signal"
    update_interval: 60s
    
  # Uptime
  - platform: uptime
    name: "Uptime"
    
  # Internal temperature (if available)
  - platform: internal_temperature
    name: "Internal Temperature"
    
  # ADC sensor (analog reading)
  - platform: adc
    pin: GPIO34
    name: "Analog Sensor"
    update_interval: 2s
    attenuation: auto
    
  # DHT22 temperature and humidity sensor
  - platform: dht
    pin: GPIO4
    model: DHT22
    temperature:
      name: "Temperature"
      filters:
        - offset: -2.0  # Calibration offset
    humidity:
      name: "Humidity"
      filters:
        - offset: 5.0   # Calibration offset
    update_interval: 30s
    
  # Ultrasonic distance sensor
  - platform: ultrasonic
    trigger_pin: GPIO12
    echo_pin: GPIO13
    name: "Distance"
    update_interval: 5s
    timeout: 3m
    filters:
      - filter_out: nan
      - median:
          window_size: 5
          send_every: 5

# Binary sensors
binary_sensor:
  # Status
  - platform: status
    name: "Status"
    
  # GPIO button/switch
  - platform: gpio
    pin: 
      number: GPIO0
      mode: INPUT_PULLUP
      inverted: true
    name: "Button"
    filters:
      - delayed_on: 10ms
      - delayed_off: 10ms
      
  # Motion sensor (PIR)
  - platform: gpio
    pin: GPIO14
    name: "Motion Sensor"
    device_class: motion
    filters:
      - delayed_on: 100ms
      - delayed_off: 2s

# Switches
switch:
  # GPIO switch for LED or relay
  - platform: gpio
    pin: GPIO5
    name: "LED"
    restore_mode: RESTORE_DEFAULT_OFF
    
  # Restart switch
  - platform: restart
    name: "Restart"

# Lights
light:
  - platform: binary
    name: "Status Light"
    output: light_output
    
output:
  - platform: gpio
    pin: GPIO16
    id: light_output

# Text sensors
text_sensor:
  # Device info
  - platform: version
    name: "ESPHome Version"
    
  - platform: wifi_info
    ip_address:
      name: "IP Address"
    ssid:
      name: "WiFi SSID"
    mac_address:
      name: "MAC Address"

# Time synchronization
time:
  - platform: sntp
    id: sntp_time
    timezone: America/Sao_Paulo
```

### 2.4 Validate and Install

1. Click **VALIDATE** to check configuration
2. Fix any errors if they appear
3. Click **INSTALL**
4. Choose **Plug into the computer running ESPHome Dashboard**
5. Connect ESP32 via USB
6. Select the correct COM port
7. Click **INSTALL**

## Part 3: Physical Hardware Setup

### 3.1 Basic Circuit Connections

For the configuration above, connect:

```
ESP32 Pin  -> Component
GPIO4      -> DHT22 Data pin
GPIO5      -> LED + Resistor (220Ω) -> GND
GPIO0      -> Button -> GND (with pullup)
GPIO14     -> PIR Motion Sensor OUT
GPIO12     -> Ultrasonic Trigger
GPIO13     -> Ultrasonic Echo
GPIO16     -> LED (Status Light)
GPIO34     -> Potentiometer/Analog Sensor
3.3V       -> DHT22 VCC, PIR VCC, Ultrasonic VCC
GND        -> All GND connections
```

### 3.2 DHT22 Sensor Wiring

```
DHT22 Pin 1 (VCC) -> ESP32 3.3V
DHT22 Pin 2 (DATA) -> ESP32 GPIO4
DHT22 Pin 3 (NC) -> Not connected
DHT22 Pin 4 (GND) -> ESP32 GND
```

### 3.3 Ultrasonic Sensor (HC-SR04) Wiring

```
HC-SR04 VCC -> ESP32 3.3V
HC-SR04 Trig -> ESP32 GPIO12
HC-SR04 Echo -> ESP32 GPIO13
HC-SR04 GND -> ESP32 GND
```

### 3.4 PIR Motion Sensor Wiring

```
PIR VCC -> ESP32 3.3V
PIR OUT -> ESP32 GPIO14
PIR GND -> ESP32 GND
```

## Part 4: Testing and Monitoring

### 4.1 Monitor Device Logs

```bash
# Check ESPHome logs
docker-compose logs -f esphome

# Monitor device directly
# Access http://[ESP32_IP_ADDRESS] in browser
```

### 4.2 Test Sensors

1. Access the ESP32 web interface
2. Monitor sensor readings
3. Test physical inputs (button, motion, distance)
4. Verify WiFi connectivity

### 4.3 Check Home Assistant Integration

1. Open Home Assistant: `http://localhost:8123`
2. Go to **Settings** → **Devices & Services**
3. Look for **ESPHome** integration
4. Your ESP32 should appear automatically
5. Click **CONFIGURE** to add the device

## Part 5: Home Assistant Integration

### 5.1 Add Device to Home Assistant

1. In Home Assistant, go to **Devices & Services**
2. ESPHome integration should show your device
3. Click **CONFIGURE**
4. Enter the encryption key from your ESPHome config
5. Click **SUBMIT**

### 5.2 Create Dashboard for ESP32

Add cards to your dashboard:

```yaml
# Example dashboard cards
cards:
  - type: "entities"
    title: "ESP32 Sensors"
    entities:
      - sensor.esp32_sensor_node_temperature
      - sensor.esp32_sensor_node_humidity
      - sensor.esp32_sensor_node_distance
      - sensor.esp32_sensor_node_analog_sensor
      - sensor.esp32_sensor_node_wifi_signal
      
  - type: "entities"
    title: "ESP32 Controls"
    entities:
      - switch.esp32_sensor_node_led
      - light.esp32_sensor_node_status_light
      - binary_sensor.esp32_sensor_node_button
      - binary_sensor.esp32_sensor_node_motion_sensor
      
  - type: "history-graph"
    title: "Temperature & Humidity"
    entities:
      - sensor.esp32_sensor_node_temperature
      - sensor.esp32_sensor_node_humidity
    hours_to_show: 24
    
  - type: "gauge"
    title: "Distance"
    entity: sensor.esp32_sensor_node_distance
    min: 0
    max: 400
    severity:
      green: 0
      yellow: 100
      red: 300
```

### 5.3 Create Automations

Add automations in Home Assistant:

```yaml
automation:
  - alias: "Motion Detected"
    trigger:
      - platform: state
        entity_id: binary_sensor.esp32_sensor_node_motion_sensor
        to: "on"
    action:
      - service: switch.turn_on
        target:
          entity_id: switch.esp32_sensor_node_led
      - service: notify.persistent_notification
        data:
          message: "Motion detected by ESP32 sensor!"
          title: "Security Alert"
      - delay: "00:00:30"
      - service: switch.turn_off
        target:
          entity_id: switch.esp32_sensor_node_led
          
  - alias: "High Temperature Alert"
    trigger:
      - platform: numeric_state
        entity_id: sensor.esp32_sensor_node_temperature
        above: 30
    action:
      - service: notify.persistent_notification
        data:
          message: "Temperature is high: {{ states('sensor.esp32_sensor_node_temperature') }}°C"
          title: "Temperature Alert"
          
  - alias: "Button Pressed"
    trigger:
      - platform: state
        entity_id: binary_sensor.esp32_sensor_node_button
        to: "on"
    action:
      - service: light.toggle
        target:
          entity_id: light.esp32_sensor_node_status_light
      - service: notify.persistent_notification
        data:
          message: "ESP32 button was pressed!"
          title: "Button Event"
```

## Part 6: Advanced ESPHome Features

### 6.1 Add More Sensors

Extend your configuration with additional sensors:

```yaml
# Additional sensors
sensor:
  # BMP280 pressure sensor
  - platform: bmp280
    temperature:
      name: "BMP280 Temperature"
      oversampling: 16x
    pressure:
      name: "BMP280 Pressure"
    address: 0x76
    update_interval: 60s
    
  # Light sensor (BH1750)
  - platform: bh1750
    name: "Light Intensity"
    address: 0x23
    update_interval: 30s
    
  # Rotary encoder
  - platform: rotary_encoder
    name: "Rotary Encoder"
    pin_a: GPIO25
    pin_b: GPIO26
    min_value: 0
    max_value: 100
    publish_initial_value: true

# PWM outputs for servo or dimmer
output:
  - platform: ledc
    pin: GPIO17
    id: pwm_output
    frequency: 1000Hz
    
# Servo motor control
servo:
  - id: my_servo
    output: pwm_output
    
# Cover/blind control
cover:
  - platform: template
    name: "Window Blind"
    open_action:
      - servo.write:
          id: my_servo
          level: 100%
    close_action:
      - servo.write:
          id: my_servo
          level: 0%
    stop_action:
      - servo.detach: my_servo
```

### 6.2 Add Display Support

Add an OLED display:

```yaml
# SSD1306 OLED Display
display:
  - platform: ssd1306_i2c
    model: "SSD1306 128x64"
    address: 0x3C
    lambda: |-
      it.printf(0, 0, id(font1), "ESP32 Sensor Node");
      it.printf(0, 16, id(font1), "Temp: %.1f°C", id(temp_sensor).state);
      it.printf(0, 32, id(font1), "Humidity: %.1f%%", id(humidity_sensor).state);
      it.printf(0, 48, id(font1), "IP: %s", id(ip_address).state.c_str());

# Fonts for display
font:
  - file: "fonts/arial.ttf"
    id: font1
    size: 12
```

### 6.3 Add Deep Sleep Mode

For battery-powered projects:

```yaml
# Deep sleep configuration
deep_sleep:
  run_duration: 30s
  sleep_duration: 5min
  id: deep_sleep_1
  
# Wake up on GPIO
  wakeup_pin: GPIO0
  wakeup_pin_mode: INVERT_WAKEUP
  
# Or wake up on timer
  wakeup_pin: 
    number: GPIO33
    mode: INPUT_PULLUP
```

## Part 7: Over-the-Air Updates

### 7.1 Enable OTA Updates

OTA is already enabled in the basic configuration. To update:

1. Make changes to your ESPHome configuration
2. Click **VALIDATE** to check for errors
3. Click **INSTALL**
4. Choose **Wirelessly** (if device is connected to WiFi)
5. Select your device from the list
6. Click **INSTALL**

### 7.2 Create Update Automation

```yaml
# In Home Assistant configuration.yaml
automation:
  - alias: "ESP32 Update Available"
    trigger:
      - platform: state
        entity_id: update.esp32_sensor_node_firmware
        to: "on"
    action:
      - service: notify.persistent_notification
        data:
          message: "ESPHome update available for ESP32 Sensor Node"
          title: "Update Available"
```

## Part 8: Multiple ESP32 Devices

### 8.1 Add Second ESP32 Device

Create a new device configuration:

```yaml
# esp32-controller.yaml
esphome:
  name: esp32-controller
  friendly_name: ESP32 Controller

esp32:
  board: esp32dev
  framework:
    type: arduino

logger:
api:
  encryption:
    key: "DIFFERENT_KEY_HERE"

ota:
  password: "DIFFERENT_PASSWORD_HERE"

wifi:
  ssid: "YOUR_WIFI_SSID"
  password: "YOUR_WIFI_PASSWORD"

# Controller-specific components
switch:
  - platform: gpio
    pin: GPIO5
    name: "Relay 1"
    
  - platform: gpio
    pin: GPIO18
    name: "Relay 2"
    
  - platform: gpio
    pin: GPIO19
    name: "Relay 3"
    
  - platform: gpio
    pin: GPIO21
    name: "Relay 4"

binary_sensor:
  - platform: gpio
    pin: 
      number: GPIO0
      mode: INPUT_PULLUP
      inverted: true
    name: "Control Button"
    
sensor:
  - platform: wifi_signal
    name: "Controller WiFi Signal"
    
  - platform: uptime
    name: "Controller Uptime"
```

### 8.2 Manage Multiple Devices

In ESPHome dashboard:
1. Each device appears as a separate card
2. You can update them independently
3. Monitor logs for each device separately
4. Use different configurations for different purposes

## Lab Questions and Exercises

### Questions to Answer:

1. **How does ESPHome integrate with Home Assistant?**
   - Through the Home Assistant API
   - Automatic device discovery
   - Real-time sensor data updates
   - Remote control capabilities

2. **What are the advantages of ESPHome over Arduino IDE?**
   - YAML configuration (no C++ coding required)
   - Automatic Home Assistant integration
   - Over-the-air updates
   - Built-in sensor libraries

3. **How do you update ESP32 firmware remotely?**
   - Through ESPHome dashboard
   - Over-the-air (OTA) updates
   - WiFi connection required
   - Automatic backup and rollback

### Exercises:

1. **Create a weather station** with multiple sensors
2. **Build a smart switch** with manual override
3. **Implement a security system** with multiple sensors
4. **Create a plant monitoring system** with soil moisture
5. **Build a garage door controller** with position feedback
6. **Implement a multi-room temperature monitor**

## Troubleshooting

### Common Issues:

1. **Device not connecting to WiFi:**
   - Check SSID and password
   - Verify WiFi signal strength
   - Use fallback hotspot to debug

2. **Compilation errors:**
   - Verify YAML syntax
   - Check pin assignments
   - Update ESPHome version

3. **Home Assistant not discovering device:**
   - Check encryption keys
   - Verify network connectivity
   - Restart Home Assistant

### Debugging Commands:

```bash
# Check device logs
docker-compose logs -f esphome

# Monitor device serial output
docker-compose exec esphome esphome logs config/esp32-sensor-node.yaml

# Validate configuration
docker-compose exec esphome esphome config config/esp32-sensor-node.yaml
```

## Performance Optimization

### 8.1 Reduce Update Intervals

```yaml
# Optimize for battery life
sensor:
  - platform: dht
    pin: GPIO4
    model: DHT22
    temperature:
      name: "Temperature"
    humidity:
      name: "Humidity"
    update_interval: 300s  # 5 minutes instead of 30s
```

### 8.2 Use Efficient Components

```yaml
# Use internal sensors when possible
sensor:
  - platform: internal_temperature
    name: "Internal Temperature"
    
  - platform: wifi_signal
    name: "WiFi Signal"
    update_interval: 300s  # Less frequent updates
```

## Cleanup

```bash
# Stop all services
docker-compose down

# Remove data (optional)
sudo rm -rf config/ ha-config/ mosquitto-*

# Remove images (optional)
docker rmi ghcr.io/esphome/esphome:stable
docker rmi ghcr.io/home-assistant/home-assistant:stable
```

## Next Steps

- Create more complex automations
- Add voice control integration
- Implement energy monitoring
- Build custom components
- Create mobile dashboards
- Add security features (encryption, authentication)