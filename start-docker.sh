#!/bin/bash

# QwenBot Docker Startup Script
set -e

echo "🐳 Starting QwenBot with Docker..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    print_error "Docker is not running. Please start Docker first."
    exit 1
fi

# Check if nvidia-docker is available
if ! docker run --rm --gpus all nvidia/cuda:11.8-base-ubuntu22.04 nvidia-smi > /dev/null 2>&1; then
    print_warning "NVIDIA Docker runtime not available. GPU acceleration may not work."
fi

# Stop any existing containers
print_status "Stopping existing containers..."
docker-compose down 2>/dev/null || true

# Build the backend image
print_status "Building QwenBot backend image..."
docker-compose build qwenbot-backend

# Start the services
print_status "Starting QwenBot services..."
docker-compose up -d

# Wait for backend to be ready
print_status "Waiting for backend to be ready..."
for i in {1..60}; do
    if curl -s http://localhost:8000/health > /dev/null 2>&1; then
        print_success "Backend is ready!"
        break
    fi
    if [ $i -eq 60 ]; then
        print_error "Backend failed to start after 5 minutes"
        print_error "Check logs: docker-compose logs qwenbot-backend"
        exit 1
    fi
    sleep 5
done

# Display final information
echo ""
echo "🎉 QwenBot Docker Setup Complete!"
echo ""
echo "📊 System Information:"
echo "  • Backend: Docker container with GPU support"
echo "  • Frontend: Nginx container"
echo "  • Model: $(cat model_config.json | grep -o '"[^"]*"' | tail -1 | tr -d '"')"
echo ""
echo "🌐 Access Points:"
echo "  • Chat Interface: http://localhost/chat"
echo "  • API Health: http://localhost/health"
echo "  • Direct Backend: http://localhost:8000"
echo ""
echo "🔧 Management Commands:"
echo "  • View logs: docker-compose logs -f"
echo "  • Stop: docker-compose down"
echo "  • Restart: docker-compose restart"
echo "  • Update: docker-compose pull && docker-compose up -d"
echo ""

print_success "QwenBot is ready to use! 🚀"