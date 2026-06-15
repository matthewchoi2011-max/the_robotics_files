# ==============================================================================
# STAGE 1: Base Image & Dependencies
# ==============================================================================
FROM osrf/ros:humble-desktop-full AS base
ARG USERNAME=developer
ARG USER_UID=1000
ARG USER_GID=$USER_UID

ENV DEBIAN_FRONTEND=noninteractive

# Install essential system-level utilities
RUN apt-get update && apt-get install -y --no-install-recommends \
    tmux \
    python3-pip \
    git \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user matching the host machine UID/GID for permission sanity
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Setup workspace directory
WORKDIR /home/$USERNAME/workspace_ws

# ==============================================================================
# STAGE 2: Development Environment (Local Coding & Sim)
# ==============================================================================
FROM base AS development
USER $USERNAME

# Copy entrypoint script to automatically source ROS variables
COPY --chown=$USERNAME:$USERNAME docker/entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]

# ==============================================================================
# STAGE 3: Production Build (CI Execution & Target Deployment)
# ==============================================================================
FROM base AS builder
USER $USERNAME

# Copy workspace source files into the container
COPY --chown=$USERNAME:$USERNAME src ./src

# Install dependencies defined in your package.xml files using rosdep
RUN apt-get update && rosdep update && \
    rosdep install --from-paths src --ignore-src -r -y \
    && rm -rf /var/lib/apt/lists/*

# Build your packages natively
RUN . /opt/ros/humble/setup.sh && colcon build --symlink-install