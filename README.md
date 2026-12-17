# Wisecow – Kubernetes DevOps Deployment

A containerized Wisecow application deployed on Kubernetes with Docker, Kubernetes Deployment and Service, NGINX Ingress, HTTPS/TLS encryption, and GitHub Actions CI/CD automation.

This project was implemented as part of a DevOps practical assessment to demonstrate containerization, orchestration, networking, secure communication, and automation.

## Project Overview

Wisecow is a simple web application that generates random fortune messages displayed with ASCII cow artwork.

The application is containerized using Docker and deployed to a Kubernetes cluster. A Kubernetes Service exposes the application, while NGINX Ingress provides external HTTP/HTTPS access with TLS termination.

GitHub Actions automatically builds and pushes a Docker image to Docker Hub whenever changes are pushed to the main branch.

## Architecture

```text
Developer
   |
   | Git Push
   v
GitHub Repository
   |
   v
GitHub Actions CI Pipeline
   |
   | Build Docker Image
   | Push Image
   v
Docker Hub
   |
   v
Kubernetes Cluster (Minikube)
   |
   v
NGINX Ingress
   |
   | HTTPS / TLS
   v
Kubernetes Service
   |
   v
Wisecow Deployment
   |
   v
Wisecow Application Container
   |
   v
Port 4499
```

## Technologies Used

- Ubuntu Linux
- Bash
- Docker
- Kubernetes
- Minikube
- kubectl
- NGINX Ingress Controller
- Git and GitHub
- GitHub Actions
- Docker Hub
- TLS / HTTPS
- Shell scripting
- curl

## Repository Structure

```text
Wisecow/
├── .github/
│   └── workflows/
│       └── ci-cd.yaml
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── scripts/
│   ├── system_health.sh
│   └── app_health_check.sh
├── Dockerfile
├── README.md
├── LICENSE
└── wisecow.sh
```

## 1. Docker Containerization

The Dockerfile uses Ubuntu 24.04 as the base image and installs the required application dependencies.

### Build the Docker image

```bash
docker build -t ashxdali/wisecow:1.0 .
```

### Run the container

```bash
docker run -d --name wisecow -p 4499:4499 ashxdali/wisecow:1.0
```

### Test the application

```bash
curl http://localhost:4499
```

### View running containers

```bash
docker ps
```

## 2. Kubernetes Deployment

The application is deployed to Kubernetes using a Deployment and NodePort Service.

### Start Minikube

```bash
minikube start
```

### Load the Docker image

```bash
minikube image load ashxdali/wisecow:1.0
```

### Apply Kubernetes manifests

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

### Verify deployment

```bash
kubectl get deployments
kubectl get pods
kubectl get services
```

### Access the application

```bash
minikube service wisecow-service --url
```

Use the returned URL to access the application.

## 3. HTTPS / TLS Configuration

NGINX Ingress is configured to provide HTTPS access to the Wisecow application.

A self-signed TLS certificate was generated for local testing.

### Enable the Ingress addon

```bash
minikube addons enable ingress
```

### Create a TLS secret

After generating a certificate and private key:

```bash
kubectl create secret tls wisecow-tls \
  --cert=wisecow.crt \
  --key=wisecow.key
```

### Apply the Ingress manifest

```bash
kubectl apply -f k8s/ingress.yaml
```

### Verify Ingress

```bash
kubectl get ingress
kubectl get pods -n ingress-nginx
```

### Test HTTPS

```bash
curl -k --resolve wisecow.local:443:192.168.49.2 https://wisecow.local
```

The `-k` option allows curl to test HTTPS using a self-signed certificate without validating its trust chain.

**Note:** This self-signed certificate is for local testing only. A production deployment should use a trusted certificate authority such as Let's Encrypt.

The certificate and private key are not included in the repository.

## 4. GitHub Actions CI/CD

A GitHub Actions workflow is configured at:

`.github/workflows/ci-cd.yaml`

The workflow runs when code is pushed to the `main` branch or when manually triggered.

### Workflow steps

1. Checkout the repository.
2. Set up Docker Buildx.
3. Authenticate to Docker Hub using GitHub repository secrets.
4. Build the Docker image.
5. Push the image to Docker Hub.

### GitHub repository secrets

Configure the following secrets under:

GitHub Repository → Settings → Secrets and variables → Actions

| Secret | Description |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username |
| `DOCKERHUB_TOKEN` | Docker Hub access token |

The workflow publishes the image using the following tags:

```text
ashxdali/wisecow:latest
ashxdali/wisecow:<commit-sha>
```

The pipeline automates image building and publishing. Deployment to the local Minikube cluster is performed separately.

## 5. Bash Automation Scripts

Two Bash scripts are included to demonstrate system and application monitoring.

### System Health Monitoring

File:

`scripts/system_health.sh`

Features:

- Displays hostname and current date.
- Checks system load against CPU core count.
- Reports memory usage.
- Checks root filesystem disk usage.
- Warns when memory or disk usage exceeds 80%.
- Displays the top five CPU-consuming processes.

Run:

```bash
bash scripts/system_health.sh
```

### Application HTTP Health Checker

File:

`scripts/app_health_check.sh`

Features:

- Accepts an application URL as an argument.
- Checks the HTTP response code using curl.
- Reports HEALTHY for HTTP 2xx or 3xx responses.
- Reports UNHEALTHY for failed connections or other response codes.
- Returns an appropriate exit status for automation.

Run against the local application:

```bash
bash scripts/app_health_check.sh http://localhost:4499
```

Run against the Kubernetes application:

```bash
bash scripts/app_health_check.sh http://192.168.49.2:30499
```

Example output:

```text
APPLICATION HEALTH CHECK

Application URL: http://192.168.49.2:30499
HTTP Status Code: 200
Application Status: HEALTHY
```

## 6. Testing and Verification

The following components were tested during implementation:

- Docker image build and container execution.
- Application HTTP response through curl.
- Kubernetes Deployment and Pod status.
- Kubernetes Service connectivity.
- NGINX Ingress configuration.
- HTTPS access using TLS.
- GitHub Actions image build and push workflow.
- System health monitoring script.
- Application health checker for successful and failed requests.

## 7. Important Notes

- Minikube is used as a local Kubernetes environment for this demonstration.
- The TLS certificate is self-signed and intended for testing.
- GitHub Actions builds and pushes the image to Docker Hub; it does not automatically deploy to the local Minikube cluster.
- Docker Hub and GitHub credentials are stored securely as GitHub Actions secrets.
- The Kubernetes image reference and Docker Hub repository should be updated if deploying under a different account.

## Author

Ashhad Ali M P

GitHub: https://github.com/ashxdali

Project Repository: https://github.com/ashxdali/Wisecow
