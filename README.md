# PPTP VPN Server for Docker

[![Build and Test](https://github.com/ErcinDedeoglu/pptp-vpn-server/actions/workflows/build-and-test.yml/badge.svg)](https://github.com/ErcinDedeoglu/pptp-vpn-server/actions/workflows/build-and-test.yml)
[![Docker Image Size](https://img.shields.io/docker/image-size/ercindedeoglu/vpn-pptp/latest)](https://hub.docker.com/r/ercindedeoglu/vpn-pptp)
[![License](https://img.shields.io/github/license/ErcinDedeoglu/pptp-vpn-server)](LICENSE)

**Author:** Ercin Dedeoglu  
**Email:** e.dedeoglu@gmail.com  
**GitHub:** https://github.com/ErcinDedeoglu  
**LinkedIn:** https://www.linkedin.com/in/ercindedeoglu  
**Repository:** https://github.com/ErcinDedeoglu/pptp-vpn-server

## ⚠️ Security Warning

**PPTP is a legacy VPN protocol with known security vulnerabilities.** It should only be used for:
- Testing and development purposes
- Legacy systems that require PPTP compatibility
- Networks where modern protocols are not available

**For production use, consider:**
- [WireGuard](https://www.wireguard.com/) - Modern, fast, and secure
- [OpenVPN](https://openvpn.net/) - Mature and well-tested
- [IKEv2/IPSec](https://www.strongswan.org/) - Good mobile support

---

## 📋 Overview

This is a Docker image with a simple PPTP VPN server using `chap-secrets` authentication. Built on Ubuntu 22.04 LTS with automated testing and CI/CD pipeline.

**Features:**
- 🚀 Easy deployment with Docker or Docker Compose
- 🔧 Automated build and testing with GitHub Actions
- 📝 Comprehensive test suite included
- 🐧 Based on Ubuntu 22.04 LTS (supported until 2027)
- 📦 Small image size (~84MB)
- 🔄 Hot-reload credentials without restart

## 🚀 Quick Start

### Using Docker Run

```bash
# 1. Create credentials file
cat > chap-secrets << EOF
# username * password *
myuser * SecurePass123! *
EOF
chmod 600 chap-secrets

# 2. Run the server
docker run -d \
  --name pptp-vpn-server \
  --privileged \
  --net=host \
  -v $(pwd)/chap-secrets:/etc/ppp/chap-secrets:ro \
  ercindedeoglu/vpn-pptp
```

### Using Docker Compose

```bash
# 1. Create credentials
cp chap-secrets.example chap-secrets
# Edit chap-secrets with your credentials

# 2. Start the server
docker-compose up -d

# 3. View logs
docker-compose logs -f
```

### Test the Server

```bash
# Run automated test (safe for SSH connections)
sudo -E ./test.sh
```

## 📝 Credentials File Format

The `chap-secrets` file format:

```
# client    server      secret      acceptable local IP addresses
username    *           password    *
```

**Example:**
**Example:**

```
# Production users (use strong passwords!)
admin * SuperSecure123!@# *
user1 * AnotherPass456!$ *
user2 * YetAnotherPass789!% *
```

**Security Tips:**
- Use passwords with at least 16 characters
- Include uppercase, lowercase, numbers, and symbols
- Never commit `chap-secrets` to version control
- Use different passwords for each user
- Rotate passwords regularly

## 🔌 Connecting to VPN

### Windows

1. Open "Network & Internet Settings"
2. Click "VPN" → "Add a VPN connection"
3. Choose "Windows (built-in)" as VPN provider
4. Enter server IP/hostname
5. Select "Point to Point Tunneling Protocol (PPTP)"
6. Enter your username and password from `chap-secrets`

### macOS

1. Open "System Preferences" → "Network"
2. Click "+" to add new connection
3. Interface: VPN, VPN Type: PPTP
4. Enter server IP and authentication details

### Linux

```bash
# Install PPTP client
sudo apt-get install pptp-linux

# Create VPN connection
sudo pptpsetup --create myvpn \
  --server YOUR_SERVER_IP \
  --username myuser \
  --password mypassword \
  --encrypt

# Connect
sudo pon myvpn

# Disconnect
sudo poff myvpn
```

### Mobile (iOS/Android)

Both iOS and Android have built-in PPTP support:
1. Go to VPN settings
2. Add new VPN configuration
3. Select PPTP
4. Enter server details and credentials

## 🧪 Testing

The project includes a comprehensive automated test that runs both server and client in isolated Docker containers.

### Run the Test

```bash
# Run the automated test (requires sudo)
sudo -E ./test.sh
```

**What the test does:**
1. ✅ Builds VPN server Docker image
2. ✅ Builds VPN client Docker image
3. ✅ Creates isolated Docker network
4. ✅ Starts VPN server in Docker
5. ✅ Starts VPN client in Docker
6. ✅ Client connects to server via PPTP
7. ✅ Tests VPN tunnel connectivity
8. ✅ Tests DNS resolution
9. ✅ Tests internet connectivity
10. ✅ Verifies host machine is unaffected
11. ✅ Cleans up everything automatically

**Safety:** The test uses isolated Docker containers with a dedicated network. Your host machine's network configuration (including SSH) will not be affected.

**Test output:**
- Shows detailed progress for each step
- Verifies VPN tunnel establishment
- Confirms connectivity through the VPN
- Reports success/failure clearly

## 🔄 CI/CD Pipeline

GitHub Actions automatically runs on every push and pull request:

1. **Build Job:**
   - Builds Docker image
   - Uses build cache for speed
   - Scans for vulnerabilities (Trivy)
   - Reports image size and layers

2. **Test Job:**
   - Installs PPTP client
   - Starts VPN server
   - Connects and verifies functionality
   - Tests network connectivity
   - Collects logs on failure

3. **Multi-arch Build:**
   - Tests amd64 and arm64 builds
   - Runs on master branch only

See [.github/workflows/build-and-test.yml](.github/workflows/build-and-test.yml) for details.

## 🛠️ Configuration

### Network Settings

Default IP ranges (configured in `/etc/pptpd.conf`):
- VPN gateway: `10.99.99.1`
- Client IP pool: `10.99.99.100-200`

To customize, create your own `pptpd.conf`:

```bash
docker run -d \
  --name pptp-vpn-server \
  --privileged \
  --net=host \
  -v $(pwd)/chap-secrets:/etc/ppp/chap-secrets:ro \
  -v $(pwd)/custom-pptpd.conf:/etc/pptpd.conf:ro \
  ercindedeoglu/vpn-pptp
```

### DNS Settings

Default DNS servers (configured in `/etc/ppp/pptpd-options`):
- Primary: `8.8.8.8` (Google DNS)
- Secondary: `8.8.4.4` (Google DNS)

### Firewall Rules

The entrypoint automatically configures:
- IP forwarding
- NAT masquerading for VPN subnet
- MSS clamping for proper MTU
- PPP interface forwarding rules

## 📊 Makefile Commands

```bash
make help          # Show all available commands
make build         # Build Docker image
make run           # Start VPN server
make stop          # Stop VPN server
make restart       # Restart VPN server
make logs          # View container logs
make shell         # Open shell in container
make quick-test    # Run quick test
make test          # Run full test suite
make clean         # Clean up containers and images
make status        # Show container status
make check-deps    # Check dependencies
```

## 📦 Image Details

- **Base:** Ubuntu 22.04 LTS (Jammy Jellyfish)
- **Size:** ~84MB
- **Support:** Until April 2027 (Extended to 2032 with Ubuntu Pro)
- **Architecture:** amd64, arm64

## 🔧 Advanced Usage

### Custom Entrypoint Script

Mount your own entrypoint for custom configuration:

```bash
docker run -d \
  --name pptp-vpn-server \
  --privileged \
  --net=host \
  -v $(pwd)/chap-secrets:/etc/ppp/chap-secrets:ro \
  -v $(pwd)/custom-entrypoint.sh:/entrypoint.sh:ro \
  ercindedeoglu/vpn-pptp
```

### Port Mapping (Bridge Network)

If you can't use host network mode:

```bash
docker run -d \
  --name pptp-vpn-server \
  --privileged \
  -p 1723:1723 \
  -v $(pwd)/chap-secrets:/etc/ppp/chap-secrets:ro \
  ercindedeoglu/vpn-pptp
```

**Note:** Host network mode is recommended for best performance.

### Environment Variables

Currently, the container doesn't use environment variables for configuration. All settings are file-based for security and simplicity.

## 🐛 Troubleshooting## 🐛 Troubleshooting

### Container Won't Start

```bash
# Check Docker logs
docker logs pptp-vpn-server

# Verify privileged mode is enabled
docker inspect pptp-vpn-server | grep -i privileged

# Check if chap-secrets file exists and has correct permissions
ls -la chap-secrets
```

### Can't Connect from Client

```bash
# Verify port 1723 is accessible
nc -zv YOUR_SERVER_IP 1723

# Check firewall rules
sudo iptables -L -n -v
sudo iptables -t nat -L -n -v

# View server logs
docker logs -f pptp-vpn-server
```

### Connection Drops Immediately

- Verify credentials in `chap-secrets` match client config
- Check client logs: `sudo cat /var/log/syslog | grep ppp`
- Ensure MPPE encryption is enabled on both sides

### No Internet Access Through VPN

```bash
# Check IP forwarding is enabled
docker exec pptp-vpn-server sysctl net.ipv4.ip_forward

# Verify NAT rules
docker exec pptp-vpn-server iptables -t nat -L -n -v

# Check routing on client
ip route show
```

### PPP Module Not Available

```bash
# Load PPP modules (on host)
sudo modprobe ppp_mppe
sudo modprobe ppp_async

# Verify modules loaded
lsmod | grep ppp
```

## 🔒 Security Considerations

⚠️ **Important Security Notes:**

1. **PPTP Protocol:**
   - Known vulnerabilities in MS-CHAPv2 authentication
   - Can be cracked with modern tools
   - Not recommended for sensitive data
   - Consider using WireGuard or OpenVPN instead

2. **Container Security:**
   - Requires `--privileged` flag (security risk)
   - Runs as root inside container
   - Has access to host network and kernel features

3. **Best Practices:**
   - Use strong passwords (16+ characters)
   - Limit access with firewall rules
   - Use only on trusted networks
   - Enable logging and monitoring
   - Keep the image updated
   - Never expose to public internet without additional security

4. **Credential Management:**
   - Never commit `chap-secrets` to git
   - Use environment-specific credential files
   - Rotate passwords regularly
   - Implement account lockout after failed attempts (external)

## 📚 Documentation

- [Testing Documentation](tests/README.md) - Detailed testing guide
- [GitHub Actions Workflow](.github/workflows/build-and-test.yml) - CI/CD pipeline
- [Docker Compose Example](docker-compose.yml) - Compose configuration
- [Credentials Example](chap-secrets.example) - Sample credentials file

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Ensure all tests pass: `make test`
6. Submit a pull request

## 📄 License

See [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Based on Ubuntu PPTP server package
- Inspired by various PPTP Docker implementations
- Thanks to the open source community

## 📧 Support

- **Issues:** [GitHub Issues](https://github.com/ErcinDedeoglu/pptp-vpn-server/issues)
- **Email:** e.dedeoglu@gmail.com
- **LinkedIn:** [Ercin Dedeoglu](https://www.linkedin.com/in/ercindedeoglu)

---

⭐ **If this project helps you, please give it a star!** ⭐

