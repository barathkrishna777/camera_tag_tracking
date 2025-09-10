#!/bin/bash

# Name of the tmux session
SESSION_NAME="ros_tracker"

# Source your ROS 2 workspace
# --- IMPORTANT: CHANGE THIS PATH IF YOUR WORKSPACE IS LOCATED ELSEWHERE ---
source ~/realsense/install/setup.bash

# Check if the tmux session already exists
tmux has-session -t $SESSION_NAME 2>/dev/null

if [ $? != 0 ]; then
    # Create a new detached tmux session
    tmux new-session -d -s $SESSION_NAME

    # --- Create the Pane Layout ---
    # 1. Split the window vertically into two panes (left and right)
    tmux split-window -h

    # 2. Select the left pane (pane 0)
    tmux select-pane -t 0

    # 3. Split the left pane horizontally (top and bottom)
    tmux split-window -v

    # --- Run the Commands in Each Pane ---
    # Pane 0 (top-left): RealSense Camera
    echo "Launching RealSense camera in top-left pane..."
    tmux send-keys -t 0 'ros2 launch realsense2_camera rs_launch.py' C-m
    
    # Wait a few seconds for the camera driver to initialize
    sleep 5

    # Pane 1 (bottom-left): AprilTag Detector
    echo "Launching AprilTag detector in bottom-left pane..."
    tmux send-keys -t 1 'ros2 launch apriltag_ros detector_node.launch.py' C-m
    
    # Wait a couple of seconds for the detector to start
    sleep 2

    # Pane 2 (right): Interactive Tracking Script
    echo "Launching tracking script in right pane..."
    tmux send-keys -t 2 'ros2 run apriltag_ros track_movement.py' C-m

    # Select the interactive pane for the user
    tmux select-pane -t 2
fi

# Attach to the tmux session
echo "Attaching to tmux session '$SESSION_NAME'. (Use 'Ctrl-b d' to detach)"
tmux attach-session -t $SESSION_NAME
