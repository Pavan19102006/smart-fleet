# 🚛 SMART FLEET (LogiFleet) - Cloud-Native Fleet Management Microservices

A modern, production-ready microservices-based Fleet & Logistics Management System built with **Spring Boot**, **Spring Cloud (Netflix Eureka + Gateway MVC)**, **PostgreSQL (Neon Serverless DB)**, **Docker**, and configured for seamless deployment on **Render**.

---

## 🏗️ Architecture Overview

The platform uses a microservices pattern where all client traffic enters through the **API Gateway** and routes dynamically to downstream microservices discovered via **Netflix Eureka Server** (or direct service URLs).

```mermaid
flowchart TD
    Client["Client / Frontend / Postman"] -->|HTTP / REST| Gateway["API Gateway (Port 8080)"]
    
    Gateway -->|lb://auth-service| Auth["Auth Service (Port 8084)"]
    Gateway -->|lb://vehicle-service| Vehicle["Vehicle Service (Port 8081)"]
    Gateway -->|lb://trip-service| Trip["Trip Service (Port 8082)"]
    Gateway -->|lb://maintenance-service| Maintenance["Maintenance Service (Port 8083)"]

    Auth -.->|Register & Discover| Eureka["Eureka Server (Port 8761)"]
    Vehicle -.->|Register & Discover| Eureka
    Trip -.->|Register & Discover| Eureka
    Maintenance -.->|Register & Discover| Eureka
    Gateway -.->|Fetch Registry| Eureka

    Auth ==>|JDBC + SSL| NeonDB[("Neon Serverless PostgreSQL")]
    Vehicle ==>|JDBC + SSL| NeonDB
    Trip ==>|JDBC + SSL| NeonDB
    Maintenance ==>|JDBC + SSL| NeonDB
```

### Microservices Summary

| Service | Port | Database Table | Key Responsibilities |
|---|---|---|---|
| **`eureka-server2`** | `8761` | — | Service discovery & heartbeat registry |
| **`api-gateway`** | `8080` | — | Reverse proxy, dynamic routing, load balancing |
| **`auth-service`** | `8084` | `users` | User registration, JWT token generation, BCrypt hashing |
| **`vehicle-service`** | `8081` | `vehicle` | Fleet vehicle inventory management & tracking |
| **`trip-service`** | `8082` | `trip` | Trip scheduling, source/destination routes, dispatch status |
| **`maintenance-service`**| `8083` | `maintenance` | Fleet maintenance scheduling, service logs, repair costs |

---

## 🐘 Neon DB (PostgreSQL) Setup Guide

[Neon](https://neon.tech) is a serverless PostgreSQL database with instant provisioning, autoscaling, and branching.

### Step 1: Create a Neon Project
1. Log in to [Neon Console](https://console.neon.tech).
2. Click **New Project** and name it `smart-fleet` (or any preferred name).
3. Select your region (e.g., `AWS US East (Ohio)` or closest to your Render deployment region).
4. Save the generated credentials (`host`, `database`, `user`, `password`).

### Step 2: Connection String Format
In the Neon Dashboard, choose **Connection string** and select **JDBC**:
```
jdbc:postgresql://ep-your-endpoint.us-east-2.aws.neon.tech/neondb?sslmode=require
```

> [!IMPORTANT]
> - Neon strictly requires **`?sslmode=require`** in the connection URL.
> - Ensure the protocol prefix is `jdbc:postgresql://` when providing it to Spring Boot's `SPRING_DATASOURCE_URL`.
> - All 4 services can safely share the default `neondb` database because their table names (`users`, `vehicle`, `trip`, `maintenance`) do not conflict.

### Step 3: Initialize Database Schema (Optional)
Spring Data JPA has `spring.jpa.hibernate.ddl-auto=update` enabled, so tables will be auto-created on first launch. If you prefer manual pre-creation or seeding, run the provided script in the Neon SQL Editor:
```bash
# Execute the SQL queries located in:
neon_schema.sql
```

---

## 🐳 Docker & Local Orchestration

Each microservice contains an optimized, multi-stage `Dockerfile` (Java 21 / Alpine JRE) with JVM memory guards (`-Xms128m -Xmx300m`).

### Option 1: Quick Run with Docker Compose & Neon DB
1. Copy the environment file template:
   ```bash
   cp .env.example .env
   ```
2. Open `.env` and fill in your Neon DB credentials:
   ```env
   SPRING_DATASOURCE_URL=jdbc:postgresql://ep-xxxx.us-east-2.aws.neon.tech/neondb?sslmode=require
   SPRING_DATASOURCE_USERNAME=neondb_owner
   SPRING_DATASOURCE_PASSWORD=your_neon_password
   ```
3. Build and launch all 6 containers:
   ```bash
   docker-compose up --build -d
   ```
4. Verify running containers:
   ```bash
   docker-compose ps
   ```
5. View logs of any service:
   ```bash
   docker-compose logs -f api-gateway
   docker-compose logs -f auth-service
   ```
6. Stop all services:
   ```bash
   docker-compose down
   ```

---

## 🚀 Deploying to Render

Render supports declarative Infrastructure as Code using **Render Blueprints** (`render.yaml`).

### Method A: One-Click Render Blueprint (Recommended)
1. **Push your code to GitHub / GitLab**:
   ```bash
   git add .
   git commit -m "feat: complete containerization, Neon DB and Render blueprint"
   git remote add origin https://github.com/<your-username>/<your-repo-name>.git
   git branch -M main
   git push -u origin main
   ```
2. Log in to [Render Dashboard](https://dashboard.render.com).
3. Click **New +** $\rightarrow$ **Blueprint**.
4. Select your `smart-fleet` repository.
5. Render will detect `render.yaml` and configure the 6 services:
   - `smartfleet-eureka`
   - `smartfleet-auth`
   - `smartfleet-vehicle`
   - `smartfleet-trip`
   - `smartfleet-maintenance`
   - `smartfleet-gateway`
6. Under **Environment Variables**, provide your Neon DB credentials:
   - `SPRING_DATASOURCE_URL` $\rightarrow$ `jdbc:postgresql://ep-xxxx.neon.tech/neondb?sslmode=require`
   - `SPRING_DATASOURCE_USERNAME` $\rightarrow$ `neondb_owner`
   - `SPRING_DATASOURCE_PASSWORD` $\rightarrow$ `your-neon-password`
7. Click **Apply**. Render will automatically build the Docker images and launch your services!

### Method B: Render Free-Tier Direct Routing
On Render's Free Tier, services spin down after 15 minutes of inactivity. For maximum reliability without relying on persistent Eureka discovery across sleeping containers, `api-gateway` supports direct routing fallback:
- In Render Dashboard for `smartfleet-gateway`, you can set:
  - `AUTH_SERVICE_URL` = `https://smartfleet-auth.onrender.com`
  - `VEHICLE_SERVICE_URL` = `https://smartfleet-vehicle.onrender.com`
  - `TRIP_SERVICE_URL` = `https://smartfleet-trip.onrender.com`
  - `MAINTENANCE_SERVICE_URL` = `https://smartfleet-maintenance.onrender.com`

---

## 📡 API Endpoints Reference

All API calls can be routed directly through the **API Gateway** (`http://localhost:8080` locally or `https://smartfleet-gateway.onrender.com` on Render).

### 1. Authentication Service (`/auth/**`)
- **Register User**:
  ```bash
  curl -X POST http://localhost:8080/auth/register \
    -H "Content-Type: application/json" \
    -d '{
      "username": "fleet_admin",
      "password": "SecurePassword123!",
      "role": "ADMIN"
    }'
  ```
- **Login (Get JWT Token)**:
  ```bash
  curl -X POST http://localhost:8080/auth/login \
    -H "Content-Type: application/json" \
    -d '{
      "username": "fleet_admin",
      "password": "SecurePassword123!"
    }'
  ```

### 2. Vehicle Service (`/vehicles/**`)
- **Add Vehicle**:
  ```bash
  curl -X POST http://localhost:8080/vehicles \
    -H "Content-Type: application/json" \
    -d '{
      "vehicleNumber": "FL-101",
      "type": "TRUCK",
      "driver": "John Doe",
      "status": "AVAILABLE"
    }'
  ```
- **List All Vehicles**:
  ```bash
  curl http://localhost:8080/vehicles
  ```
- **Get Vehicle By ID**:
  ```bash
  curl http://localhost:8080/vehicles/1
  ```

### 3. Trip Service (`/trips/**`)
- **Schedule a Trip**:
  ```bash
  curl -X POST http://localhost:8080/trips \
    -H "Content-Type: application/json" \
    -d '{
      "vehicleNumber": "FL-101",
      "driver": "John Doe",
      "source": "New York, NY",
      "destination": "Boston, MA",
      "status": "SCHEDULED"
    }'
  ```
- **List All Trips**:
  ```bash
  curl http://localhost:8080/trips
  ```

### 4. Maintenance Service (`/maintenance/**`)
- **Log Maintenance**:
  ```bash
  curl -X POST http://localhost:8080/maintenance \
    -H "Content-Type: application/json" \
    -d '{
      "vehicleNumber": "FL-101",
      "maintenanceDate": "2026-11-29",
      "description": "Engine diagnostics and brake pad replacement",
      "cost": 340.50,
      "status": "COMPLETED"
    }'
  ```
- **List Maintenance Records**:
  ```bash
  curl http://localhost:8080/maintenance
  ```

---

## 🛠️ Environment Variables Configuration Reference

| Environment Variable | Default Value | Description |
|---|---|---|
| `PORT` | Service specific (`8080`, `8761`, etc.) | HTTP listening port (injected automatically by Render) |
| `SPRING_DATASOURCE_URL` | `jdbc:postgresql://localhost:5432/...` | Full JDBC URL including `?sslmode=require` for Neon DB |
| `SPRING_DATASOURCE_USERNAME` | `postgres` | Database username |
| `SPRING_DATASOURCE_PASSWORD` | `2007mohith` | Database password |
| `EUREKA_CLIENT_SERVICEURL_DEFAULTZONE` | `http://localhost:8761/eureka` | Eureka registry URL |
| `JWT_SECRET` | Pre-configured secret key | Secret string used for signing and verifying JWT tokens |
| `JWT_EXPIRATION` | `3600000` (1 hour in ms) | JWT token lifespan |
| `JAVA_OPTS` | `-Xms128m -Xmx300m -XX:+UseG1GC` | JVM heap limit to fit within Render 512MB RAM free plan |
