、



## 创建联网隧道

```bash
ssh -N -L 0.0.0.0:18889:127.0.0.1:8889 localhost
```

## 构建 Docker 镜像

### 方法: 使用本地 项目 目录

```bash
cd /data2/Project/Arm/ycliu/Piper_ROS2_Gazebo_Env
docker buildx build -f Dockerfile -t piper_ros2_local:latest .
```


## 运行容器

### 使用 docker-compose（推荐）

# 启动后进入
```bash
docker compose up -d
docker compose exec piper_sim bash
docker logs -f piper_sim
```



## 远程可视化

本地启动XLaunch

由于docker的rootless模式network host并不能真正起作用。即无法直接向宿主机127.0.0.1发送数据。因此需要做一层转发
```bash
ssh -X -N -L 0.0.0.0:6809:127.0.0.1:6808 localhost
```

## 仿真场景设置

可在 startup.sh 中设置相机，物体等信息。