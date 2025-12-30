# Lunexi - Web Hosting Platform

This is a complete full-stack implementation of the Lunexi platform.

## Prerequisites
To run this project, you must have **Node.js** installed.
Download it here: [https://nodejs.org/](https://nodejs.org/)

## Architecture
The project is divided into three parts:
1.  **`client`** (Port 5173): The React Dashboard for users to upload files.
2.  **`server`** (Port 3001): The Backend API that handles uploads and management.
3.  **`proxy`** (Port 3002): The Routing Layer that serves the deployed sites.

## How to Run

Since this is a monorepo setup, you need to install dependencies in each folder.

### 1. Install Dependencies
Open three separate terminal windows (one for each service).

**Terminal 1 (Client):**
```bash
cd client
npm install
npm run dev
```

**Terminal 2 (Server):**
```bash
cd server
npm install
node index.js
```

**Terminal 3 (Proxy):**
```bash
cd proxy
npm install
node index.js
```

## How to Use
1.  Open the **Client** at `http://localhost:5173`.
2.  Go to the Dashboard.
3.  Create a project/upload a file (The simulation in the UI is mocked for the demo, but the backend code is real).
4.  Once "deployed", you can access your site at `http://<your-subdomain>.localhost:3002`.
    *   *Note: Chrome/Edge automatically resolve `*.localhost` to your machine.*
