# Project Bouncer: Secure mTLS API Gateway Prototype

This project implements a secure API Gateway using Nginx. It is designed to strictly enforce Mutual TLS (mTLS) authentication for client-side connections and sanitize HTTP headers before forwarding requests to an upstream vendor. A minimal Python FastAPI application is only used as a mock vendor to echo back the headers it receives to prove the gateway is working.

## 🚀 Getting Started

Follow these steps to get the system up and running in minutes.

### Prerequisites
- Docker & Docker Compose
- OpenSSL
- Curl

### 1. Generate Certificates
We use a self-signed Certificate Authority (CA) for this prototype. Run the helper script to generate the CA, Server, and Client certificates:

```bash
./setup_certs.sh
```

### 2. Configure Environment
Set up your environment variables (specifically the Vendor API Key).

```bash
cp .env.example .env
# Optional: Edit .env to change the VENDOR_API_KEY
```

### 3. Start the Stack
Launch the Gateway and Mock Vendor services:

```bash
docker compose up -d --build
```

### 4. Verify Access
Use the generated client certificate (`client.p12` format is available, but `curl` uses the PEM files) to access the secured endpoint:

```bash
curl -v -k \
  --cert certs/client.crt \
  --key certs/client.key \
  https://localhost:8443/test-endpoint
```
**Success:** You should receive a JSON response echoing your headers (including the injected Authorization).
**Failure:** Accessing `https://localhost:8443/test-endpoint` without certs will result in a `400 Bad Request`.

---

## 📂 Project Structure & Reasoning

Here is a breakdown of the files in this repository and why they exist.

### Core Infrastructure
*   **`docker-compose.yml`**: Orchestrates the two main services: `gateway` (Nginx) and `mock_vendor` (Python). It handles port mapping (`8443:443`), volume mounting for certs, and injects the `VENDOR_API_KEY` environment variable.
*   **`setup_certs.sh`**: A shell script that automates the complex OpenSSL commands required to generate a valid Root CA, logical Server certificate, and a Client certificate for authentication. This ensures reproducible testing environments.
*   **`.env` / `.env.example`**: Manages secrets. The `VENDOR_API_KEY` is kept out of the source code and injected at runtime, following 12-Factor App methodology.

### The Gateway (Nginx)
*   **`nginx.conf.template`**: The configuration for the API Gateway.
    *   **Reasoning**: We use a `.template` file instead of a static `.conf` so we can use `envsubst` to inject the `${VENDOR_API_KEY}` at container start time.
    *   **Key Features**:
        *   `ssl_verify_client on`: Enforces mTLS.
        *   `proxy_pass_request_headers off`: **Security Critical**. Drops all incoming headers from the client to prevent header spoofing or leakage.
        *   `proxy_set_header Authorization ...`: Injects the secret key only at the gateway level.

### The Mock Vendor (Application)
*   **`vendor_app.py`**: A minimal FastAPI application acting as the upstream service.
    *   **Reasoning**: It echos back the headers it receives. This allows us to verify that Nginx is correctly stripping "bad" headers and injecting the "good" ones.
*   **`Dockerfile`**: Builds the environment for the Mock Vendor.
    *   **Stack**: Python 3.14 (Slim), `fastapi[standard]`.
    *   **Command**: Uses `fastapi run` for a production-ready server invocation.

## 🛡️ Security Features

1.  **Mutual TLS (mTLS)**: Only clients possessing a certificate signed by our internal CA can establish a connection.
2.  **Header Sanitization**: The gateway operates on a strict "allowlist" model for headers. Even if a client sends a malicious header (e.g., `X-Admin: true`), Nginx drops it before it reaches the upstream application.
3.  **Secret Injection**: The downstream client never knows the upstream Vendor API Key. It is injected solely by the Gateway.
