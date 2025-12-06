# Piper ROS2 Gazebo Environment

A standalone Dockerized environment for simulating the AgileX Piper robotic arm in Gazebo with ROS2 Humble. This environment is designed to be lightweight and decoupled from upper-level algorithms (like VLM), focusing solely on the physics simulation and robot control interfaces.

![Simulation Environment](./image.png)

## Features

- **Pure Simulation Environment**: Contains only ROS2, Gazebo, and the Piper robot description/control packages.
- **One-Click Startup**: Uses `docker-compose` to launch the simulation, spawn the robot, and add objects/cameras automatically.
- **Hot-Reloading**: The current directory is mounted into the container, allowing you to modify startup scripts (`startup.sh`) or spawning scripts (`spawn_cube.py`) without rebuilding the image.
- **GPU Acceleration**: Full NVIDIA GPU support for Gazebo rendering.

## Prerequisites

- Docker Engine
- NVIDIA Driver
- [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html) (required for GPU support)

## Configuration

### 1. Network Proxy Settings (Important for Build)

If you are behind a firewall or in a region with restricted internet access (e.g., China), you **MUST** configure the proxy settings in the `Dockerfile` before building.

Open `Dockerfile` and modify the `ENV` variables at the top:

```dockerfile
# Set your proxy address here
ENV http_proxy="http://YOUR_PROXY_IP:PORT"
ENV https_proxy="http://YOUR_PROXY_IP:PORT"
# Keep uppercase versions for compatibility
ENV HTTP_PROXY="http://YOUR_PROXY_IP:PORT"
ENV HTTPS_PROXY="http://YOUR_PROXY_IP:PORT"
```

> **Note**: The `Dockerfile` is pre-configured with a sample proxy (`10.5.20.132:18889`) and Tsinghua mirrors for APT/PyPI. Please adjust them according to your network environment.

### 2. Visualization (X11 Forwarding)

To see the Gazebo GUI, the container needs access to your host's X11 server.

1.  **Allow X11 Connections**:
    On your host machine, run:
    ```bash
    xhost +local:docker
    ```
    *(Note: You may need to run this after every reboot)*

2.  **Check `DISPLAY` Variable**:
    The `docker-compose.yml` attempts to use your host's `DISPLAY` environment variable.
    - If you are running locally, `DISPLAY=:0` or `DISPLAY=:1` usually works.
    - If you are using SSH X11 forwarding or a remote desktop, ensure the `DISPLAY` value in `docker-compose.yml` matches your setup (e.g., `10.5.20.132:809` as seen in the current config).

    **Edit `docker-compose.yml` if necessary:**
    ```yaml
    environment:
      - DISPLAY=${DISPLAY}  # Or hardcode it like: - DISPLAY=10.5.20.132:0
    ```

## Usage

### 1. Build and Start

Navigate to the project directory and run:

```bash
cd /path/to/Piper_ROS2_Gazebo_Env
docker compose up -d --build
```

- `--build`: Forces a rebuild of the Docker image (recommended for the first time or after changing Dockerfile).
- `-d`: Runs the container in detached mode (background).

### 2. What Happens Next?

1.  The container starts.
2.  `startup.sh` is executed automatically.
3.  **Gazebo** launches with the Piper robot.
4.  After a few seconds (configured in `startup.sh`), the script spawns:
    - A **Depth Camera** (`camera_spawner_depth.py`)
    - A **Red Cube** (`spawn_cube.py`) for manipulation tasks.
5. You will see the launched **Gazebo with Piper roboarm, Red cube and a Depth camera** in the scene.

### 3. View Logs

To check if Gazebo started correctly or to debug spawning issues:

```bash
docker compose logs -f piper_sim
```

### 4. Modify Environment (Hot-Reload)

Since the current directory is mounted to `/root/Piper_ROS2_Gazebo_Env` inside the container:

1.  Edit `spawn_cube.py` or `startup.sh` locally on your host.
2.  Restart the container to apply changes (no rebuild needed):
    ```bash
    docker compose restart piper_sim
    ```

### 5. Stop

```bash
docker compose down
```

## Directory Structure

```text
Piper_ROS2_Gazebo_Env/
├── Dockerfile                # Defines the environment (ROS2, Gazebo, Dependencies)
├── docker-compose.yml        # Orchestration (GPU, Network, Volumes)
├── startup.sh                # Entry script: launches Gazebo -> waits -> spawns objects
├── camera_spawner_depth.py   # Script to spawn an RGB-D camera
├── spawn_cube.py             # Script to spawn a test cube
└── README.md                 # This file
```

## Integration with VLM Algorithms

This environment is designed to run alongside a separate VLM (Vision-Language Model) container.
- Both containers should use `network_mode: host`.
- The VLM container can subscribe to camera topics (e.g., `/sim_cam/rgb_camera/image_raw`) and publish joint commands to control the robot.

## Acknowledgment

https://github.com/agilexrobotics/piper_ros