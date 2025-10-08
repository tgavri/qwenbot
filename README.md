# 🤖 QwenBot - AI Chat Interface

A high-performance AI chat interface powered by **Qwen 2.5** models, running on **NVIDIA A100 80GB GPUs**. Features a beautiful web UI with real-time streaming, WebSocket support, and dynamic model switching.

## ✨ Features

- 🚀 **Multiple Qwen 2.5 Models** - Support for 0.5B to 72B parameter models
- 💬 **Real-time Streaming** - See responses as they're generated
- 🔄 **Dynamic Model Switching** - Change models on-the-fly via the UI
- 🎨 **Modern UI** - Beautiful, responsive interface with dark mode
- 🔌 **WebSocket Support** - Low-latency real-time communication
- 🐳 **Docker Ready** - Easy deployment with Docker Compose
- 🔒 **HTTPS Support** - Secure SSL/TLS connections
- 💾 **Persistent Model Cache** - Models cached locally for fast loading

## 📋 Available Models

| Model | Parameters | VRAM Usage | Speed | Best For |
|-------|-----------|-----------|-------|----------|
| **Qwen 2.5 0.5B** | 0.5B | ~1GB | 🚀 Fastest | Quick responses, testing |
| **Qwen 2.5 3B** | 3B | ~6GB | ⚡ Fast | General use, balanced |
| **Qwen 2.5 7B** | 7B | ~9GB | ⚡ Fast | Quality responses |
| **Qwen 2.5 14B** | 14B | ~28GB | 🔥 Powerful | Advanced tasks |
| **Qwen 2.5 32B** | 32B | ~62GB | 💎 Massive | High-quality outputs |
| **Qwen 2.5 72B** | 72B | ~75GB | 🌟 BEAST | Best quality, research |

## 🚀 Quick Start

### Prerequisites

- **NVIDIA GPU** with at least 6GB VRAM (80GB recommended for 72B model)
- **Docker** and **Docker Compose** installed
- **NVIDIA Container Toolkit** for GPU support

### 1. Clone and Setup

```bash
cd /root/qwenbot
```

### 2. Configure Model

Edit `model_config.json` to set the initial model:

```json
{"model": "Qwen/Qwen2.5-32B-Instruct"}
```

### 3. Start the Service

**Using Docker Compose (Recommended):**

```bash
docker-compose up -d qwenbot-backend
```

**Or use the quick start script:**

```bash
./start-docker.sh
```

### 4. Access the UI

Open your browser and navigate to:

- **HTTPS:** `https://YOUR_IP/chat` (recommended)
- **HTTP:** `http://YOUR_IP/chat`

For this server: **https://135.181.71.2/chat**

## 🔧 Configuration

### Model Configuration

The current model is stored in `model_config.json`. You can also switch models:

1. **Via Web UI:** Click "New Chat" → Select model → "Start New Chat"
2. **Via API:**
   ```bash
   curl -X POST http://localhost:8001/config/model \
     -H "Content-Type: application/json" \
     -d '{"model": "Qwen/Qwen2.5-72B-Instruct"}'
   ```

### Docker Compose Configuration

The `docker-compose.yml` file is configured for:
- **Port 8001:** Backend API and WebSocket
- **GPU Support:** NVIDIA GPU with CUDA
- **Volume Mounts:** 
  - `./model_cache` - Persistent model storage
  - `./logs` - Application logs
  - `./model_config.json` - Model configuration

### Environment Variables

You can set these in the Dockerfile or docker-compose.yml:

- `CUDA_VISIBLE_DEVICES` - GPU device ID (default: 0)
- `PYTHONUNBUFFERED` - Python output buffering (default: 1)

## 📁 Project Structure

```
qwenbot/
├── backend/
│   ├── app.py              # FastAPI backend application
│   ├── requirements.txt    # Python dependencies
│   └── start-backend.sh    # Backend startup script
├── model_cache/            # Cached model files (auto-created)
├── logs/                   # Application logs (auto-created)
├── chat.html               # Web UI frontend
├── prism*.js/css          # Syntax highlighting files
├── Dockerfile             # Docker image definition
├── docker-compose.yml     # Docker Compose configuration
├── model_config.json      # Current model configuration
├── start-docker.sh        # Quick start script
└── README.md              # This file
```

## 🔌 API Endpoints

### Health Check
```bash
GET /health
```

Returns server status and GPU information.

### Chat Completion (Non-streaming)
```bash
POST /chat
Content-Type: application/json

{
  "messages": [
    {"role": "user", "content": "Hello!"}
  ],
  "max_tokens": 2048,
  "temperature": 0.7
}
```

### WebSocket (Streaming)
```javascript
const ws = new WebSocket('wss://YOUR_IP/qwen/ws/');

ws.onopen = () => {
  ws.send(JSON.stringify({
    messages: [
      {role: "user", content: "Hello!"}
    ],
    max_tokens: 2048,
    temperature: 0.7
  }));
};

ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  // Handle: {type: 'start'}, {type: 'token', content: '...'}, {type: 'end'}
};
```

### Model Switching
```bash
POST /config/model
Content-Type: application/json

{
  "model": "Qwen/Qwen2.5-72B-Instruct"
}
```

## 🔍 Monitoring

### Check Logs
```bash
# Docker logs
docker logs qwenbot-backend -f

# Or check log files
tail -f logs/qwenbot.log
```

### GPU Usage
```bash
nvidia-smi
watch -n 1 nvidia-smi
```

### Container Status
```bash
docker ps
docker stats qwenbot-backend
```

## 🛠️ Troubleshooting

### Model Loading Issues

If a model fails to load:

1. **Check VRAM:** Ensure you have enough GPU memory
   ```bash
   nvidia-smi
   ```

2. **Check logs:** Look for error messages
   ```bash
   docker logs qwenbot-backend --tail 100
   ```

3. **Try a smaller model:** Start with 3B or 7B model

### WebSocket Connection Failed

1. **Check nginx configuration:** Ensure WebSocket proxy is configured
2. **Check backend is running:** `curl http://localhost:8001/health`
3. **Check firewall:** Ensure port 443/80 is open

### Container Won't Start

1. **Check Docker daemon:** `systemctl status docker`
2. **Check GPU access:** `docker run --rm --gpus all nvidia/cuda:11.8.0-base-ubuntu22.04 nvidia-smi`
3. **Rebuild image:** `docker-compose build --no-cache qwenbot-backend`

## 🔄 Updates and Maintenance

### Update Models
Models are cached in `./model_cache`. To update:
```bash
rm -rf model_cache/models--Qwen--Qwen2.5-*
# Restart to download fresh models
docker-compose restart qwenbot-backend
```

### Restart Service
```bash
docker-compose restart qwenbot-backend
```

### Stop Service
```bash
docker-compose down
```

### Clean Up
```bash
# Remove stopped containers
docker-compose down

# Remove unused images
docker image prune -a

# Clean model cache (saves disk space)
rm -rf model_cache/
```

## 🌐 Nginx Configuration

The service is configured to run behind nginx with HTTPS. Key routes:

- `/chat` - Web UI
- `/qwen/ws/` - WebSocket endpoint
- `/api/` - REST API
- `/qwen/health` - Health check

Nginx configuration is in `/etc/nginx/sites-available/skynet` and includes:
- SSL/TLS termination
- WebSocket proxy support
- Static file serving
- Request buffering disabled for streaming

## 📊 Performance Tips

1. **Use Flash Attention 2:** Install for better memory efficiency (requires compilation)
2. **Adjust max_tokens:** Lower values = faster responses
3. **Temperature:** Lower values (0.5-0.7) = more focused, faster
4. **Batch size:** For multiple requests, process in batches
5. **Model selection:** Use smallest model that meets your needs

## 🔐 Security Considerations

- Default setup uses **self-signed SSL certificate**
- For production, use **Let's Encrypt** or proper SSL certificate
- Configure firewall rules appropriately
- Consider adding authentication for production use

## 🤝 Integration with Skynet

This service runs alongside **Skynet** on the same server:
- **QwenBot:** Port 8001 (this service)
- **Skynet:** Port 8000 (AI assistant service)

Both are proxied through nginx on port 443 with different routes.

## 📝 License

This project uses the Qwen 2.5 models from Alibaba Cloud. Please refer to their licensing terms.

## 🙋 Support

For issues or questions:
1. Check the logs: `docker logs qwenbot-backend`
2. Verify GPU: `nvidia-smi`
3. Test health: `curl http://localhost:8001/health`

---

**Made with ❤️ for high-performance AI inference on NVIDIA A100 GPUs**
