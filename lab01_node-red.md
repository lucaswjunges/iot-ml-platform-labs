# Lab 1: Node-RED with Docker Compose

## Objectives
- Practice Node-RED deployment with Docker Compose
- Understand flow file storage and backup
- Learn port mapping and container management
- Deploy multiple instances without conflicts

## Prerequisites
- Docker and Docker Compose installed
- Basic understanding of YAML syntax

## Part 1: Single Node-RED Instance

### 1.1 Create Docker Compose File

Create `docker-compose-lab1.yml`:

```yaml
version: '3.8'

services:
  node-red:
    image: nodered/node-red:latest
    container_name: node-red-lab1
    restart: unless-stopped
    ports:
      - "1880:1880"
    volumes:
      - ./node-red-data:/data
    environment:
      - TZ=America/Sao_Paulo
```

### 1.2 Start the Container

```bash
# Create data directory
mkdir -p node-red-data

# Start Node-RED
docker-compose -f docker-compose-lab1.yml up -d

# Check logs
docker-compose -f docker-compose-lab1.yml logs -f node-red
```

### 1.3 Access Node-RED

Open browser: `http://localhost:1880`

### 1.4 Create Test Flows

Create a simple flow:
1. Add an **Inject** node (timestamp every 5 seconds)
2. Add a **Function** node with code:
   ```javascript
   msg.payload = "Hello from Node-RED at " + new Date().toLocaleString();
   return msg;
   ```
3. Add a **Debug** node
4. Connect them and **Deploy**

### 1.5 Understanding Flow Storage

**Question 1**: Where are the flow files stored?

```bash
# Check the data directory
ls -la node-red-data/
cat node-red-data/flows.json
```

**Answer**: Flow files are stored in `/data/flows.json` inside the container, which maps to `./node-red-data/flows.json` on the host.

### 1.6 Backup Flows and Config

```bash
# Create backup directory
mkdir -p backups

# Backup flows and settings
cp node-red-data/flows.json backups/flows-backup-$(date +%Y%m%d).json
cp node-red-data/settings.js backups/settings-backup-$(date +%Y%m%d).js

# Alternative: Backup entire data directory
tar -czf backups/node-red-complete-backup-$(date +%Y%m%d).tar.gz node-red-data/
```

### 1.7 Test Container Restart

```bash
# Stop the container
docker-compose -f docker-compose-lab1.yml down

# Start it again
docker-compose -f docker-compose-lab1.yml up -d

# Check if flows are preserved
# Access http://localhost:1880 and verify your flows are still there
```

## Part 2: Multiple Node-RED Instances

### 2.1 Create Second Instance

Create `docker-compose-multi.yml`:

```yaml
version: '3.8'

services:
  node-red-1:
    image: nodered/node-red:latest
    container_name: node-red-instance-1
    restart: unless-stopped
    ports:
      - "1880:1880"
    volumes:
      - ./node-red-data-1:/data
    environment:
      - TZ=America/Sao_Paulo

  node-red-2:
    image: nodered/node-red:latest
    container_name: node-red-instance-2
    restart: unless-stopped
    ports:
      - "2880:1880"  # Different external port
    volumes:
      - ./node-red-data-2:/data  # Different data directory
    environment:
      - TZ=America/Sao_Paulo
```

### 2.2 Deploy Multiple Instances

```bash
# Create separate data directories
mkdir -p node-red-data-1 node-red-data-2

# Stop single instance first
docker-compose -f docker-compose-lab1.yml down

# Start multiple instances
docker-compose -f docker-compose-multi.yml up -d
```

### 2.3 Access Both Instances

- Instance 1: `http://localhost:1880`
- Instance 2: `http://localhost:2880`

### 2.4 Create Different Flows

**Instance 1 (port 1880):**
- Create a flow that generates random numbers
- Add a **Function** node:
  ```javascript
  msg.payload = Math.random() * 100;
  msg.topic = "instance1";
  return msg;
  ```

**Instance 2 (port 2880):**
- Create a flow that generates timestamps
- Add a **Function** node:
  ```javascript
  msg.payload = new Date().toISOString();
  msg.topic = "instance2";
  return msg;
  ```

### 2.5 Check Logs from Each Instance

```bash
# Instance 1 logs
docker logs node-red-instance-1 -f

# Instance 2 logs (open in another terminal)
docker logs node-red-instance-2 -f

# Or using docker-compose
docker-compose -f docker-compose-multi.yml logs -f node-red-1
docker-compose -f docker-compose-multi.yml logs -f node-red-2
```

## Part 3: Docker Compose Lifecycle

### 3.1 Test `docker-compose down` and `up`

```bash
# Stop all services
docker-compose -f docker-compose-multi.yml down

# Check what happens to data
ls -la node-red-data-1/
ls -la node-red-data-2/

# Start services again
docker-compose -f docker-compose-multi.yml up -d

# Verify flows are preserved
# Access both instances and check if your flows are still there
```

**Question 2**: What happens to your config files when you run `docker-compose down && docker-compose up -d`?

**Answer**: Configuration files are preserved because they're stored in mounted volumes on the host filesystem.

## Part 4: Advanced Configuration

### 4.1 Custom Settings

Create `node-red-data-1/settings.js`:

```javascript
module.exports = {
    uiPort: process.env.PORT || 1880,
    httpAdminRoot: '/admin',
    httpNodeRoot: '/api',
    userDir: '/data',
    flowFile: 'flows.json',
    functionGlobalContext: {
        instanceName: "Node-RED Instance 1"
    },
    logging: {
        console: {
            level: "info",
            metrics: false,
            audit: false
        }
    }
}
```

### 4.2 Install Additional Nodes

Access Node-RED UI → Menu → Manage Palette → Install:
- `node-red-contrib-ui-led`
- `node-red-dashboard`

## Lab Questions and Exercises

### Questions to Answer:

1. **Where are the flow files stored?**
   - Container path: `/data/flows.json`
   - Host path: `./node-red-data/flows.json`

2. **How to backup flows and config?**
   - Copy `flows.json` and `settings.js` from data directory
   - Or backup entire data directory as tar.gz

3. **How is the port mapping done?**
   - Format: `"host_port:container_port"`
   - Example: `"1880:1880"` maps host port 1880 to container port 1880

4. **How to observe the logs?**
   - `docker logs <container_name>`
   - `docker-compose logs -f <service_name>`

5. **How do you read the logs from each instance?**
   - Use container names or service names in docker-compose logs command

### Exercises:

1. **Create a third instance** on port 3880
2. **Implement a flow** that reads system time every minute
3. **Export flows** as JSON and import them to another instance
4. **Configure authentication** for one of the instances
5. **Create a backup script** that runs automatically

## Cleanup

```bash
# Stop all services
docker-compose -f docker-compose-multi.yml down

# Remove volumes (optional)
sudo rm -rf node-red-data-1 node-red-data-2

# Remove images (optional)
docker rmi nodered/node-red:latest
```

## Next Steps

- Integrate with MQTT broker (Lab 3)
- Connect to Home Assistant (Lab 4)
- Create automation flows for IoT devices