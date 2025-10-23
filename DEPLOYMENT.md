# Deployment Guide

This guide provides step-by-step instructions for deploying the Nocturne AI Trading Agent.

## Pre-Deployment Checklist

Before deploying, ensure you have:

- [ ] **API Keys Ready**
  - [ ] TAAPI API Key (from https://taapi.io)
  - [ ] Hyperliquid Private Key (Ethereum-compatible wallet)
  - [ ] OpenRouter API Key (from https://openrouter.ai)

- [ ] **Configuration Decided**
  - [ ] Trading assets selected (e.g., BTC, ETH, SOL)
  - [ ] Trading interval chosen (e.g., 5m, 1h, 4h)
  - [ ] LLM model selected (e.g., x-ai/grok-4, anthropic/claude-3.5-sonnet)

- [ ] **Environment Setup**
  - [ ] .env file created from .env.example
  - [ ] All required environment variables configured

## Deployment Options

### Option 1: EigenCloud Deployment (Recommended)

EigenCloud provides a Trusted Execution Environment (TEE) with secure key management.

#### Prerequisites

1. **Allowlisted Ethereum account** on Sepolia testnet
   - Request onboarding: https://onboarding.eigencloud.xyz

2. **Sepolia ETH** for deployment fees
   - Get testnet ETH from a faucet

3. **Docker** installed and running
   ```bash
   docker --version
   ```

#### Installation Steps

1. **Install EigenX CLI**

   macOS/Linux:
   ```bash
   curl -fsSL https://eigenx-scripts.s3.us-east-1.amazonaws.com/install-eigenx.sh | bash
   ```

   Windows:
   ```bash
   curl -fsSL https://eigenx-scripts.s3.us-east-1.amazonaws.com/install-eigenx.ps1 | powershell -
   ```

2. **Authenticate with Docker and EigenX**
   ```bash
   docker login
   eigenx auth login
   # Or if you don't have an account:
   # eigenx auth generate --store
   ```

3. **Configure Environment**
   ```bash
   cp .env.example .env
   # Edit .env with your API keys and configuration
   nano .env  # or vim .env
   ```

   Required variables:
   - `TAAPI_API_KEY`
   - `HYPERLIQUID_PRIVATE_KEY`
   - `OPENROUTER_API_KEY`
   - `ASSETS` (space-separated, e.g., "BTC ETH SOL")
   - `INTERVAL` (e.g., "5m", "1h", "4h")
   - `LLM_MODEL` (e.g., "x-ai/grok-4")

4. **Deploy the Agent**
   ```bash
   eigenx app deploy
   ```

5. **Monitor Deployment**
   ```bash
   # Watch application status
   eigenx app info --watch

   # Stream logs
   eigenx app logs --watch
   ```

#### Updating the Deployment

After making code or configuration changes:

```bash
eigenx app upgrade <app-name>
```

#### Getting Deployment Information

```bash
# List all deployed apps
eigenx app list

# Get specific app info
eigenx app info <app-name>
```

### Option 2: Docker Deployment

For local or cloud deployment using Docker.

#### Prerequisites

- Docker installed and running
- Docker Compose (optional, for easier management)

#### Build and Run

1. **Configure Environment**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

2. **Build Docker Image**
   ```bash
   docker build --platform linux/amd64 -t nocturne-trading-agent .
   ```

3. **Run Container**
   ```bash
   docker run -d \
     --name nocturne-agent \
     -p 3000:3000 \
     --env-file .env \
     nocturne-trading-agent
   ```

4. **View Logs**
   ```bash
   docker logs -f nocturne-agent
   ```

5. **Stop Container**
   ```bash
   docker stop nocturne-agent
   docker rm nocturne-agent
   ```

#### Custom Asset Configuration

To override assets and interval via command line:

```bash
docker run -d \
  --name nocturne-agent \
  -p 3000:3000 \
  --env-file .env \
  nocturne-trading-agent \
  --assets BTC ETH SOL \
  --interval 5m
```

## Post-Deployment Verification

### API Endpoints

Once deployed, the agent exposes these endpoints:

- **GET /diary?limit=200** - Recent trading diary entries (JSON)
- **GET /logs?path=llm_requests.log&limit=2000** - Log file tail

### Testing Endpoints

Local deployment:
```bash
curl http://localhost:3000/diary
curl http://localhost:3000/logs?path=llm_requests.log&limit=100
```

EigenCloud deployment:
```bash
# Get the app URL from eigenx app info
curl https://your-app-url.eigencloud.xyz/diary
```

### Monitoring Portfolio

Check your trading activity on HyperPurscan:
- Visit: https://hypurrscan.io/address/YOUR_WALLET_ADDRESS
- Replace YOUR_WALLET_ADDRESS with your Hyperliquid wallet address

## Environment Variables Reference

| Variable | Required | Description | Example |
|----------|----------|-------------|---------|
| TAAPI_API_KEY | Yes | TAAPI.io API key | `abc123...` |
| HYPERLIQUID_PRIVATE_KEY | Yes | Ethereum wallet private key | `0x123...` |
| OPENROUTER_API_KEY | Yes | OpenRouter API key | `sk-or-v1-...` |
| ASSETS | Yes | Space-separated assets | `BTC ETH SOL` |
| INTERVAL | Yes | Trading interval | `5m`, `1h`, `4h` |
| LLM_MODEL | Yes | OpenRouter model name | `x-ai/grok-4` |
| API_HOST | No | API bind host | `0.0.0.0` |
| API_PORT | No | API port | `3000` |
| OPENROUTER_BASE_URL | No | OpenRouter base URL | `https://openrouter.ai/api/v1` |
| OPENROUTER_REFERER | No | Referer header | `https://your-site.com` |
| OPENROUTER_APP_TITLE | No | App title header | `nocturne-trading-agent` |

## Troubleshooting

### EigenCloud Deployment Issues

**Issue**: `eigenx` command not found
- **Solution**: Ensure EigenX CLI is installed and in PATH. Restart terminal after installation.

**Issue**: Deployment fails with authentication error
- **Solution**: Run `eigenx auth login` and ensure your account is allowlisted on Sepolia.

**Issue**: Insufficient Sepolia ETH
- **Solution**: Get more testnet ETH from a Sepolia faucet.

### Docker Deployment Issues

**Issue**: Container exits immediately
- **Solution**: Check logs with `docker logs nocturne-agent`. Verify .env configuration.

**Issue**: Port 3000 already in use
- **Solution**: Change port mapping: `-p 3001:3000` or stop the conflicting service.

**Issue**: API endpoints not accessible
- **Solution**: Ensure container is running (`docker ps`) and port is correctly mapped.

### Trading Issues

**Issue**: No trades being executed
- **Solution**:
  - Check logs for errors
  - Verify Hyperliquid private key has sufficient balance
  - Ensure TAAPI API key has remaining quota
  - Check if LLM model is accessible via OpenRouter

**Issue**: API rate limits
- **Solution**:
  - Increase INTERVAL to reduce API calls
  - Upgrade TAAPI plan for higher limits
  - Monitor OpenRouter usage and credits

## Security Best Practices

1. **Never commit .env file** - Already in .gitignore
2. **Use separate wallets** - Don't use your main trading wallet
3. **Start with small amounts** - Test with minimal funds first
4. **Monitor regularly** - Check logs and portfolio dashboard frequently
5. **Set loss limits** - Consider maximum daily loss limits
6. **Rotate keys** - Periodically update API keys
7. **EigenCloud separation** - Use a different account for EigenCloud authentication than your trading wallet

## Support and Resources

- **Documentation**: [README.md](README.md)
- **Architecture**: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- **EigenX CLI Reference**: https://github.com/Layr-Labs/eigenx-cli
- **TAAPI Documentation**: https://taapi.io/documentation/
- **OpenRouter Models**: https://openrouter.ai/models

## Disclaimer

**There is no guarantee of any returns. This code has not been audited. Please use at your own risk.**

Trading cryptocurrencies involves significant risk. Only trade with funds you can afford to lose.
