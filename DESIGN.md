# Lunexi - Static Web Hosting Platform Design Document

## 1. Executive Summary
Lunexi is a web-based hosting platform designed to simplify static website deployment. It allows users to upload HTML/CSS/JS files (single files or ZIP archives) and creates instant, live public URLs with custom subdomains (e.g., `portfolio.lunexi.site`). The platform focuses on speed, simplicity, and a premium user experience.

---

## 2. System Architecture

The architecture is designed for scalability, security, and low-latency delivery.

### **Frontend (Client)**
*   **Framework**: React.js (Vite) or Next.js (for SEO on marketing pages).
*   **Styling**: Tailwind CSS (clean, modern SaaS UI).
*   **State Management**: Zustand or React Query.
*   **Hosting**: Surged to CDN or served via Nginx.

### **Backend (API & Orchestrator)**
*   **Runtime**: Node.js with Express or Fastify.
*   **Role**: Handles user auth, file uploads, deployment coordination, and domain management.
*   **API Style**: RESTful API.

### **Database & Storage**
*   **Primary DB**: PostgreSQL (Relational data for Users, Projects, Deployments).
*   **Object Storage**: AWS S3 (or compatible like MinIO/DigitalOcean Spaces) for storing user deployment artifacts (HTML/CSS/JS).
*   **Cache**: Redis (for fast domain lookup during request routing).

### **Deployment & Routing Layer**
*   **Reverse Proxy / Edge**: Nginx or Caddy.
*   **Function**:
    *   Listens for wildcard subdomains `*.lunexi.site`.
    *   Maps the incoming `Host` header to a specific deployment artifact in Storage.
    *   Serves static content.

---

## 3. User Flow

1.  **Landing Page**: User visits `lunexi.site`. Sees "Upload HTML → Get Live Link".
2.  **Auth**: User signs up/logs in via Email/Password or OAuth (GitHub/Google).
3.  **Dashboard**: User sees empty state or list of existing projects. Clicks "New Project".
4.  **Configuration**:
    *   User enters Project Name (e.g., `sumesh-portfolio`).
    *   System checks `sumesh-portfolio.lunexi.site` availability in real-time.
5.  **Upload**:
    *   User drags & drops `index.html` or `website.zip`.
6.  **Processing**:
    *   Frontend uploads file to Backend/Presigned S3 URL.
    *   Backend validates file types, size, and sanitizes input.
    *   Backend extracts contents (if Zip) to a versioned storage path.
7.  **Deployment**:
    *   Backend marks deployment as "Live".
    *   Domain routing (Redis/Nginx) is updated to point `sumesh-portfolio` to the new artifact path.
8.  **Result**:
    *   User gets `https://sumesh-portfolio.lunexi.site`.
    *   Confetti animation triggers.

---

## 4. Database Schema

### `Users` Table
| Column | Type | Description |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `email` | VARCHAR | Unique, Indexed |
| `password_hash` | VARCHAR | Bcrypt hash |
| `created_at` | TIMESTAMP | Signup date |

### `Projects` Table
| Column | Type | Description |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `user_id` | UUID | FK to Users |
| `name` | VARCHAR | Project display name |
| `subdomain` | VARCHAR | The `xyz` in `xyz.lunexi.site`. Unique. |
| `status` | ENUM | 'active', 'archived' |

### `Deployments` Table
| Column | Type | Description |
| :--- | :--- | :--- |
| `id` | UUID | Primary Key |
| `project_id` | UUID | FK to Projects |
| `storage_path` | VARCHAR | Path in S3/Disk (e.g., `projects/123/v4/`) |
| `created_at` | TIMESTAMP | Deployment time |
| `status` | ENUM | 'live', 'failed', 'building' |

---

## 5. Deployment & Routing Logic

### **The Upload Process**
1.  **Validation**: Limit max file size (e.g., 50MB). Reject dangerous extensions (`.php`, `.exe`, `.sh`). accepted: `.html`, `.css`, `.js`, `.png`, `.jpg`, `.json`, `.txt`.
2.  **Sanatization**: Scan HTML files for malicious scripts if high security is needed (though isolation is better).
3.  **Storage Structure**:
    ```
    /bucket-name
      /project-id
        /deployment-id
          index.html
          style.css
          app.js
    ```

### **The Routing Process (Wildcard Subdomains)**
The distinct feature of Lunexi is dynamic subdomains.
1.  **DNS Record**: An `A` record for `*.lunexi.site` points to the Load Balancer IP.
2.  **Request Handling**:
    *   User requests `portfolio.lunexi.site`.
    *   Nginx receives request.
    *   **Lua Module / Sidecar App**: Extracts `portfolio` subdomain.
    *   **Lookup**: Queries Redis/DB: "Which deployment path is active for 'portfolio'?"
    *   **Response**: Redis returns `s3://bucket/project-123/deploy-456/index.html`.
    *   Nginx fetches (or proxies) the content and serves it.

---

## 6. Security Considerations

1.  **Isolation (Critical)**:
    *   User content is served on `*.lunexi.site`.
    *   Main dashboard is on `lunexi.site` or `app.lunexi.site`.
    *   Cookies for the dashboard are scoped to the dashboard domain only, preventing XSS on a user's site from stealing session cookies.
2.  **Rate Limiting**:
    *   Prevent DDoS via Nginx limits (req/sec per IP).
3.  **File Validation**:
    *   Strict allowlist of MIME types.
    *   Virus scanning (ClamAV) on upload (optional for V1).
4.  **HTTPS**:
    *   Wildcard SSL Certificate (Let's Encrypt) for `*.lunexi.site`.

---

## 7. Sample UI/UX

### **1. Landing Page**
*   **Hero Section**: Large typography "Deploy Static Sites in Seconds".
*   **Action**: A massive "Drop your HTML file here" zone that immediately simulates the flow.
*   **Visuals**: Glassmorphism cards showing code snippets transforming into a browser window.

### **2. Dashboard**
*   **Layout**: Sidebar (Projects, Domains, Settings) + Main Content.
*   **Project Card**: Shows preview screenshot (generated via headless browser), Status (Green dot), Last Deployed info.
*   **Top Bar**: "Create New Project" button (Primary action).

### **3. Project Details**
*   **Header**: Project Name + Live Link (clickable).
*   **Tabs**: Overview, Deployments, Settings.
*   **Deployments Tab**: List of past versions with "Rollback" button.

---

## 8. Future Enhancements
*   **GitHub Integration**: Auto-deploy on `git push`.
*   **Custom Domains**: Allow users to point `www.their-domain.com` via CNAME.
*   **Serverless Functions**: Allow `/api` backend logic.
*   **Analytics**: View counters and traffic stats.
