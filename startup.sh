#!/bin/bash
source /opt/ros/humble/setup.bash
source /root/ros2_ws/install/setup.bash

# 启动仿真环境（后台运行）
# echo "Starting Piper Gazebo Simulation..."
# ros2 launch piper_gazebo piper_gazebo.launch.py &
echo "Starting Piper Gazebo Simulation with CUSTOM URDF..."
ros2 launch /root/Piper_ROS2_Gazebo_Env/piper_x_gazebo.launch.py &
LAUNCH_PID=$!

# 等待 Gazebo 启动 (简单等待 15 秒，也可以用更复杂的服务检测)
echo "Waiting for Gazebo to be ready (15s)..."
sleep 10

# 运行生成脚本 (注意：现在脚本在挂载目录下)
echo "Running Spawners..."
python3 /root/Piper_ROS2_Gazebo_Env/camera_spawner_depth.py
python3 /root/Piper_ROS2_Gazebo_Env/spawn_cube.py

# 挂起主进程，等待仿真结束
wait $LAUNCH_PID
