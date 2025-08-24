# 🚀 My-lab IoT API - Node.js Application

A simple Node.js Express server for the IoT platform.

## 📁 Files Created
- `package.json` - Dependencies and scripts
- `server.js` - Main Express server
- `env.example` - Environment variables template

## 🚀 Quick Start

### 1. Install Dependencies
```bash
npm install
```

### 2. Set Up Environment
```bash
# Copy example environment file
cp env.example .env

# Edit if needed (optional for now)
nano .env
```

### 3. Start the Server
```bash
# Production mode
npm start

# Development mode (with auto-restart)
npm run dev
```

### 4. Test the API
```bash
# Health check
curl http://localhost:3000/health

# Root endpoint
curl http://localhost:3000/
```

## 📋 Available Endpoints

### ✅ Health Check
- **GET** `/health`
- **Response**: Server status and version info

### ✅ Root
- **GET** `/`
- **Response**: Welcome message and available endpoints

### 🔄 Coming Soon
- **GET** `/api/devices` - List IoT devices
- **POST** `/api/devices` - Register new device
- **GET** `/api/telemetry` - Get device data

## 🧪 Testing Locally

### Using curl:
```bash
# Health check
curl http://localhost:3000/health

# Root endpoint
curl http://localhost:3000/
```

### Using browser:
- Open: http://localhost:3000/health
- Open: http://localhost:3000/

## 📊 Expected Output

### Health Check Response:
```json
{
  "status": "OK",
  "timestamp": "2025-01-23T14:30:00.000Z",
  "service": "My-lab IoT API",
  "version": "1.0.0"
}
```

### Root Response:
```json
{
  "message": "Welcome to My-lab IoT Platform API",
  "endpoints": {
    "health": "/health",
    "devices": "/api/devices (coming soon)",
    "telemetry": "/api/telemetry (coming soon)"
  }
}
```

## 🔧 Development

### Auto-restart (Development):
```bash
npm run dev
```

#### Manual restart:
```bash
# Stop: Ctrl+C
# Start: npm start
```

## 📝 Next Steps
1. ✅ Basic server (Complete)
2. 🔄 Add IoT Hub connection
3. ⏳ Add Cosmos DB connection
4. ⏳ Add device management endpoints
