#!/bin/bash
################################################################################
# SCRIPT: Docker Cleanup and Disk Optimization
# PURPOSE: Remove unused Docker resources (containers, images, volumes)
#          to free up disk space and keep Docker environment clean
# USAGE: ./4_docker_cleanup.sh
# OUTPUT: Removes stopped containers, dangling images, unused volumes
# NOTE: Safe to run - only removes unused resources
################################################################################

echo "=== Docker Cleanup ==="
echo ""

# Remove stopped/exited containers that are no longer needed
echo "Removing stopped containers..."
docker container prune -f  # -f = force, no confirmation

# Remove dangling images (orphaned layers from deleted images)
echo "Removing dangling images..."
docker image prune -f  # Removes untagged images

# Remove volumes not used by any container
echo "Removing unused volumes..."
docker volume prune -f  # Remove orphaned volumes

# Display docker resource usage after cleanup
echo ""
echo "Docker disk usage after cleanup:"
docker system df  # Shows images, containers, volumes sizes
