#!/bin/bash

# Ensure ROS environment is loaded
source /opt/ros/noetic/setup.bash
source /dingo_ws/devel/setup.bash

echo "[start_dingo] waiting for DISPLAY $DISPLAY"

# Loop until X server accepts connections
for i in {1..20}; do
    if xset q > /dev/null 2>&1; then
        echo "[start_dingo] X server detected"
        break
    fi
    echo "[start_dingo] X not ready... retry $i"
    sleep 1
done

echo "[start_dingo] Launching Dingo controller..."
xterm -display "$DISPLAY" -hold -e "
    source /opt/ros/noetic/setup.bash;
    source /dingo_ws/devel/setup.bash;
    roslaunch dingo dingo.launch is_sim:=1 is_physical:=0 use_keyboard:=1
" &

sleep 5

echo "[start_dingo] Launching Gazebo..."
xterm -display "$DISPLAY" -hold -e "
    source /opt/ros/noetic/setup.bash;
    source /dingo_ws/devel/setup.bash;
    roslaunch dingo_gazebo simulation.launch
" &

# Keep container alive
tail -f /dev/null
