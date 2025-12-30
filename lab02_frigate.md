# Lab 2: Frigate with Docker Compose

## Objectives
- Deploy Frigate NVR with Docker Compose
- Configure camera streams and object detection
- Store motion events and person detection videos
- Explore AI classification capabilities
- Work with Frigate configuration files

## Prerequisites
- Docker and Docker Compose installed
- Camera with RTSP stream (IP camera, webcam, or test stream)
- Basic understanding of video formats and networking

## Part 1: Basic Frigate Setup

### 1.1 Create Directory Structure

```bash
mkdir -p frigate-lab/{config,media,database}
cd frigate-lab
```

### 1.2 Create Basic Configuration

Create `config/config.yml`:

```yaml
mqtt:
  enabled: false  # We'll enable this in Lab 3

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
  enabled: true

cameras:
  # Test camera using Big Buck Bunny stream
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
      retain:
        default: 14
    objects:
      track:
        - person
        - car
        - truck
        - bicycle
        - motorcycle
        - cat
        - dog
        - bird
      filters:
        person:
          min_area: 2000
          threshold: 0.7
        car:
          min_area: 5000
          threshold: 0.7

record:
  enabled: true
  retain:
    days: 7
    mode: active_objects
  events:
    retain:
      default: 14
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
    - bicycle
    - motorcycle
    - cat
    - dog
    - bird
  filters:
    person:
      min_area: 2000
      threshold: 0.7

ffmpeg:
  hwaccel_args: preset-cpu  # Use CPU acceleration
  input_args: preset-rtsp-restream
  output_args:
    record: preset-record-generic-audio-copy
```

### 1.3 Create Docker Compose File

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  frigate:
    container_name: frigate
    image: ghcr.io/blakeblackshear/frigate:stable
    restart: unless-stopped
    privileged: true
    shm_size: 256mb
    devices:
      - /dev/dri/renderD128  # Intel GPU (optional)
    volumes:
      - /etc/localtime:/etc/localtime:ro
      - ./config:/config
      - ./media:/media/frigate
      - ./database:/database
      - type: tmpfs
        target: /tmp/cache
        tmpfs:
          size: 1000000000
    ports:
      - "5000:5000"
      - "8971:8971"  # RTMP feed
    environment:
      - FRIGATE_RTSP_PASSWORD=password123
    depends_on:
      - mqtt
    profiles:
      - all

  mqtt:
    container_name: mqtt
    image: eclipse-mosquitto:2.0
    restart: unless-stopped
    ports:
      - "1883:1883"
    volumes:
      - ./mosquitto.conf:/mosquitto/config/mosquitto.conf
    profiles:
      - all

networks:
  default:
    name: frigate-network
```

### 1.4 Create Mosquitto Configuration

Create `mosquitto.conf`:

```conf
listener 1883
allow_anonymous true
connection_messages true
log_type all
log_dest stdout
```

### 1.5 Start Frigate

```bash
# Start without MQTT first
docker-compose up frigate -d

# Check logs
docker-compose logs -f frigate
```

### 1.6 Access Frigate Web Interface

Open browser: `http://localhost:5000`

## Part 2: Camera Configuration

### 2.1 Add Real IP Camera (if available)

If you have an IP camera, replace the test camera in `config/config.yml`:

```yaml
cameras:
  front_door:
    ffmpeg:
      inputs:
        - path: rtsp://username:password@192.168.1.100:554/stream1
          roles:
            - detect
            - record
        - path: rtsp://username:password@192.168.1.100:554/stream2
          roles:
            - record
    detect:
      width: 1280
      height: 720
      fps: 5
    zones:
      entrance:
        coordinates: 100,100,400,100,400,400,100,400
        objects:
          - person
          - car
```

### 2.2 Add USB Webcam

If using a USB webcam:

```yaml
cameras:
  usb_camera:
    ffmpeg:
      inputs:
        - path: /dev/video0
          input_args: -f v4l2 -video_size 1280x720 -i
          roles:
            - detect
            - record
```

### 2.3 Reload Configuration

```bash
# Restart to apply new configuration
docker-compose restart frigate
```

## Part 3: Object Detection and Events

### 3.1 Configure Object Detection

Update `config/config.yml` to fine-tune detection:

```yaml
objects:
  track:
    - person
    - car
    - truck
    - bicycle
    - motorcycle
    - cat
    - dog
    - bird
    - backpack
    - handbag
    - suitcase
    - sports ball
    - kite
    - baseball bat
    - tennis racket
    - bottle
    - cup
    - fork
    - knife
    - spoon
    - bowl
    - banana
    - apple
    - sandwich
    - orange
    - chair
    - couch
    - bed
    - dining table
    - tv
    - laptop
    - mouse
    - remote
    - keyboard
    - cell phone
    - book
    - clock
    - vase
    - scissors
    - teddy bear
    - hair drier
    - toothbrush
  filters:
    person:
      min_area: 2000
      max_area: 1000000
      threshold: 0.7
      min_score: 0.6
    car:
      min_area: 5000
      threshold: 0.7
    cat:
      min_area: 1000
      threshold: 0.6
    dog:
      min_area: 1000
      threshold: 0.6
```

### 3.2 Set up Motion Detection

```yaml
motion:
  threshold: 25
  contour_area: 100
  delta_alpha: 0.2
  frame_alpha: 0.2
  frame_height: 180
  mask:
    - 0,0,0,100,100,100,100,0  # Mask unwanted areas
```

### 3.3 Configure Recording

```yaml
record:
  enabled: true
  retain:
    days: 7
    mode: active_objects
  events:
    pre_capture: 5
    post_capture: 5
    retain:
      default: 14
      mode: active_objects
      objects:
        person: 30
        car: 10
```

## Part 4: AI Classification Exploration

### 4.1 Understanding What Frigate Can Detect

Frigate can classify these objects using the COCO dataset:

**People and Animals:**
- person, cat, dog, bird, horse, sheep, cow, elephant, bear, zebra, giraffe

**Vehicles:**
- car, truck, bus, train, motorcycle, bicycle, airplane, boat

**Common Objects:**
- backpack, umbrella, handbag, tie, suitcase, frisbee, skis, snowboard, sports ball, kite, baseball bat, baseball glove, skateboard, surfboard, tennis racket

**Electronics:**
- tv, laptop, mouse, remote, keyboard, cell phone

**Furniture:**
- chair, couch, potted plant, bed, dining table, toilet

**Kitchen Items:**
- bottle, wine glass, cup, fork, knife, spoon, bowl, banana, apple, sandwich, orange, broccoli, carrot, hot dog, pizza, donut, cake

### 4.2 Create Detection Zones

```yaml
cameras:
  test_camera:
    zones:
      entrance:
        coordinates: 100,100,400,100,400,400,100,400
        objects:
          - person
          - car
      parking:
        coordinates: 500,200,800,200,800,600,500,600
        objects:
          - car
          - truck
          - bicycle
```

### 4.3 Test Detection with Different Objects

Place various objects in front of your camera and observe:
- Person detection
- Vehicle detection
- Pet detection (if you have cats/dogs)
- Common objects (bottles, cups, phones, etc.)

## Part 5: Advanced Configuration

### 5.1 Configure Masks

Create a mask to ignore certain areas:

```yaml
cameras:
  test_camera:
    motion:
      mask:
        - 0,0,0,100,1280,100,1280,0  # Top area
        - 0,620,1280,620,1280,720,0,720  # Bottom area
```

### 5.2 Set up Notifications

```yaml
cameras:
  test_camera:
    review:
      alerts:
        required_zones:
          - entrance
        labels:
          - person
      detections:
        required_zones: []
        labels:
          - car
          - truck
```

### 5.3 Configure Snapshots

```yaml
snapshots:
  enabled: true
  timestamp: true
  bounding_box: true
  crop: true
  height: 270
  quality: 95
  retain:
    default: 14
    objects:
      person: 30
      car: 7
```

## Part 6: Testing and Monitoring

### 6.1 Monitor Performance

```bash
# Check CPU and memory usage
docker stats frigate

# Check logs for errors
docker-compose logs -f frigate | grep -i error

# Check detection statistics
curl http://localhost:5000/api/stats
```

### 6.2 Test Events

1. Access the Frigate web interface
2. Go to the Events tab
3. Create motion in front of the camera
4. Check recorded events and snapshots

### 6.3 Review Recordings

1. Go to the Recordings tab
2. Select date and time
3. Review recorded clips
4. Check object detection accuracy

## Part 7: Integration Preparation

### 7.1 Enable MQTT

Update `config/config.yml`:

```yaml
mqtt:
  enabled: true
  host: mqtt
  port: 1883
  topic_prefix: frigate
  client_id: frigate
  stats_interval: 60
```

### 7.2 Start Full Stack

```bash
# Start both Frigate and MQTT
docker-compose --profile all up -d

# Check all services
docker-compose ps
```

## Lab Questions and Exercises

### Questions to Answer:

1. **What else does the AI classify?**
   - 80 different objects from the COCO dataset
   - People, vehicles, animals, common household items
   - Electronics, furniture, kitchen items, sports equipment

2. **How are camera streams configured?**
   - RTSP streams for IP cameras
   - USB video devices for webcams
   - Test streams for development

3. **Where are events stored?**
   - Database: SQLite in `/database/frigate.db`
   - Videos: `/media/frigate/recordings/`
   - Snapshots: `/media/frigate/clips/`

### Exercises:

1. **Add multiple cameras** to the configuration
2. **Create detection zones** for different areas
3. **Configure object filtering** to reduce false positives
4. **Set up motion masks** to ignore unwanted areas
5. **Test different detection thresholds** for accuracy
6. **Create a backup script** for recordings and database

## Troubleshooting

### Common Issues:

1. **High CPU usage:**
   - Reduce detection FPS
   - Lower resolution
   - Use hardware acceleration

2. **Missing detections:**
   - Lower threshold values
   - Increase min_area
   - Check lighting conditions

3. **False positives:**
   - Increase threshold values
   - Use motion masks
   - Set appropriate min_area

### Performance Optimization:

```yaml
# Optimized configuration for lower-end hardware
detect:
  width: 640
  height: 480
  fps: 3

model:
  width: 320
  height: 320
```

## Cleanup

```bash
# Stop services
docker-compose down

# Remove data (optional)
sudo rm -rf media/ database/

# Remove images (optional)
docker rmi ghcr.io/blakeblackshear/frigate:stable
```

## Next Steps

- Connect to MQTT broker (Lab 3)
- Integrate with Home Assistant (Lab 4)
- Set up notifications and alerts
- Configure advanced AI features