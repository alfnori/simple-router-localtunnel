# Simple Router

A Docker-based proxy router that forwards HTTP requests (including headers, method, body, and query params) to a public tunnel URL using localtunnel.

## How It Works

1. **localtunnel** creates a public URL (e.g., `https://xxx.loca.lt`) that tunnels to your local service
2. **Proxy server** listens on `LISTEN_PORT` and forwards all incoming requests to the tunnel URL
3. Both run inside a Docker container using host networking

## Quick Start

```bash
# Build and run with defaults (LISTEN_PORT=3456, TUNNEL_PORT=3333)
docker-compose up -d

# View logs to get your public URL
docker logs <container_id>
```

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `LISTEN_PORT` | 3456 | Port where the proxy server listens |
| `TUNNEL_PORT` | 3333 | Local port that localtunnel connects to (your local service) |
| `TARGET_NAME` | default | Name for container/image (useful for multiple instances) |

### Usage Examples

```bash
# Default: proxy on 3456, tunnel to local service on 3333
docker-compose up -d

# Custom ports
LISTEN_PORT=8080 TUNNEL_PORT=3000 docker-compose up -d

# Multiple instances with different names
TARGET_NAME=api1 docker-compose up -d
TARGET_NAME=api2 docker-compose up -d

# With .env file
echo "TARGET_NAME=myapp" > .env
docker-compose up -d
```

## Architecture

```
[Internet] -> [localtunnel URL] -> [Docker: localtunnel] -> [Docker: Proxy] -> [localhost:TUNNEL_PORT]
```

- **localtunnel**: Creates public URL, forwards to TUNNEL_PORT
- **Proxy**: Listens on LISTEN_PORT, forwards to tunnel URL
- **network_mode: host**: Container uses host network (no port mapping needed)

## Files

- `server.js` - Node.js HTTP proxy server
- `entrypoint.sh` - Startup script that launches localtunnel and proxy
- `Dockerfile` - Container image definition
- `docker-compose.yml` - Docker Compose configuration

## Logs

Check logs to see the public tunnel URL:
```bash
docker logs -f <container_name>
```

Expected output:
```
[myapp] Tunnel: https://xxxxx.loca.lt
[myapp] Routes to local port: 3333
[myapp] Proxy listening on: 3456
```

## Notes

- localtunnel may have rate limits on the free tier
- The tunnel URL changes each time the container restarts
- Use `network_mode: host` so localhost in container = host localhost