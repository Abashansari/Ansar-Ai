<div align="center">

# ANSAR AI

### AI-Assisted Website Hosting Management Platform

Turn natural-language ideas into responsive static websites—preview live, iterate conversationally, manage versions, and deploy to Cloudflare Pages from a single workspace.

[![Next.js](https://img.shields.io/badge/Next.js-16.3.8-000000?style=for-the-badge&logo=nextdotjs&logoColor=white)](https://nextjs.org)
[![React](https://img.shields.io/badge/React-19.2.8-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)](https://react.dev)
[![TypeScript](https://img.shields.io/badge/TypeScript-5-3178C6?style=for-the-badge&logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![Supabase](https://img.shields.io/badge/Supabase-Postgres%20%26%20Auth-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com)
[![Google Gemini](https://img.shields.io/badge/Google_Gemini-AI-4285F4?style=for-the-badge&logo=google&logoColor=white)](https://ai.google.dev)
[![Cloudflare Pages](https://img.shields.io/badge/Cloudflare-Pages-F38020?style=for-the-badge&logo=cloudflare&logoColor=white)](https://pages.cloudflare.com)

[Repository](https://github.com/Abashansari/Chat2Deploy) · [Report Issue](https://github.com/Abashansari/Chat2Deploy/issues)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Technology Stack](#technology-stack)
- [System Architecture](#system-architecture)
- [System Workflow](#system-workflow)
- [Project Structure](#project-structure)
- [Installation and Setup](#installation-and-setup)
- [API Overview](#api-overview)
- [Testing and Scripts](#testing-and-scripts)
- [Future Enhancements](#future-enhancements)
- [License](#license)
- [Author](#author)

---

## Overview

**Ansar AI** is a full-stack, AI-assisted website generation and hosting management platform built with Next.js, Supabase, Google Gemini, and Cloudflare Pages.

### The Problem It Addresses

Building and maintaining a website traditionally requires juggling disconnected tools and skills—writing HTML, CSS, and JavaScript, setting up hosting and deployment pipelines, tracking versions, and manually applying updates. Even when existing AI tools generate initial code from a prompt, deployment, iterative editing, and ongoing website management still fall back on separate manual workflows.

### How Ansar AI Solves It

Ansar AI unifies the entire static website lifecycle inside one authenticated workspace:

- **Create** responsive multi-file static websites (`HTML`, `CSS`, `JavaScript`) from natural-language prompts.
- **Preview** the generated output immediately across desktop, tablet, and mobile viewports.
- **Edit** conversationally with targeted AI file operations (`create`, `update`, `delete`, `rename`) rather than blind full-file rewrites.
- **Manage** automatic version snapshots, rollbacks, deployment records, and downloadable PDF analytics reports.
- **Deploy** directly to Cloudflare Pages and receive a live `.pages.dev` URL without exposing hosting credentials to the browser.

> **Note:** Generated websites are standard static `HTML`, `CSS`, and vanilla `JavaScript` projects. Ansar AI does not generate React or JSX source for deployed user sites.

---

## Key Features

- **Natural-Language Website Generation** — Converts user prompts into complete, responsive multi-file static websites using Google Gemini (`@google/genai`) with structured JSON schemas, multi-key failover, and model fallback (`gemini-3.5-flash` → `gemini-3.8-flash`).
- **Conversational Targeted Modifications** — Follow-up prompts read current project files and recent chat history to apply surgical `create`, `update`, `delete`, and `rename` operations while preserving existing layout and navigation.
- **Live Responsive Preview** — Serves stored project files via `/api/preview/[projectId]/[...path]` and renders them in an interactive preview panel with desktop, tablet, and mobile viewport toggles.
- **Automated Cloudflare Pages Deployment** — Validates `index.html` and blocks path traversal, then deploys static assets to Cloudflare Pages via Wrangler CLI and Cloudflare REST APIs, returning a live `.pages.dev` URL.
- **Website Hosting & Deployment Management** — Tracks deployment status, source version, timestamps, and public URLs in Supabase, with support for unpublishing/removing deployments back to draft state.
- **Version Management & Rollback** — Automatically creates versioned snapshots on every successful generation and lets users inspect or restore any prior version.
- **Authenticated User Dashboard & Analytics** — Provides project CRUD (create, rename, search, filter, delete), Recharts status visualizations, Redis cache purge controls, and downloadable PDF analytics reports via `PDFKit`.
- **Security & Performance** — Enforces Supabase Auth (`register`, `login`, password reset, `/auth/callback`) with Row Level Security (RLS), server-side ownership checks, and fail-open Upstash Redis caching with a built-in circuit breaker.
- **Additional Platform Modules** — Includes dark/light theme support (`next-themes`), validated contact form delivery (`Resend`), and a full careers application & admin notification workflow.

---

## Technology Stack

### Frontend

| Technology | Version / Package | Role |
|---|---|---|
| **Next.js** | `16.3.8` (`next`) | App Router UI, Server/Client Components |
| **React** | `19.2.8` (`react`, `react-dom`) | Interactive user interface |
| **Tailwind CSS** | `^4` (`tailwindcss`, `@tailwindcss/postcss`) | Utility-first styling and theming |
| **Lucide React** | `^1.52.0` (`lucide-react`) | UI icon system |
| **Recharts** | `^3.10.1` (`recharts`) | Dashboard project and deployment charts |
| **next-themes** | `^0.4.6` (`next-themes`) | Dark and light theme switching |

### Backend

| Technology | Version / Package | Role |
|---|---|---|
| **Next.js Route Handlers** | `16.3.8` | Server-side REST API endpoints (`app/api/**`) |
| **TypeScript** | `^5` (`typescript`) | End-to-end static type safety |
| **PDFKit** | `^0.20.2` (`pdfkit`) | Server-side PDF analytics report generation |
| **Resend** | `^6.32.1` (`resend`) | Contact and career notification emails |
| **mime** | `^4.1.0` (`mime`) | MIME type resolution for preview file serving |

### Database and Authentication

| Technology | Version / Package | Role |
|---|---|---|
| **Supabase PostgreSQL** | `@supabase/supabase-js` (`^2.117.3`) | Primary relational database for projects, files, versions, deployments, chats, and careers |
| **Supabase SSR & Auth** | `@supabase/ssr` (`^0.12.7`) | Cookie-based SSR sessions, login, registration, password reset, and route protection |
| **Row Level Security (RLS)** | PostgreSQL Policies | User-scoped data isolation across tables |
| **Upstash Redis** | `@upstash/redis` (`^1.39.0`) | Fail-open cache-aside layer with circuit breaker (`lib/redis.ts`) |

### AI Integration

| Technology | Version / Package | Role |
|---|---|---|
| **Google Gemini** | `@google/genai` (`^2.28.0`) | Natural-language website generation, targeted code modification, retry/failover pool (`lib/ai/gemini.ts`) |

### Hosting and Deployment

| Technology | Version / Package | Role |
|---|---|---|
| **Cloudflare Pages** | Cloudflare REST API | Global static-site hosting (`.pages.dev` URLs) and project cleanup |
| **Wrangler CLI** | `^4.149.0` (`wrangler`) | Automated static asset project creation and deployment (`lib/cloudflare.ts`) |

### Development Tools

| Technology | Version / Package | Role |
|---|---|---|
| **Playwright** | `^1.64.0` (`@playwright/test`) | End-to-end and integration testing |
| **ESLint** | `^9` (`eslint`, `eslint-config-next`) | Linting and code quality checks |
| **dotenv** | `^18.0.7` (`dotenv`) | Environment variable loading for scripts/tests |

---

## System Architecture

Ansar AI follows a full-stack client-server architecture centered on Next.js App Router and Route Handlers:

```mermaid
flowchart LR
    U[User / Browser] --> UI[Next.js 16 Frontend]
    UI --> AUTH[Supabase Auth]
    UI --> API[Next.js API Routes]

    API --> AI[Google Gemini API]
    AI --> GEN[Static HTML, CSS & JS]
    GEN --> DB[(Supabase PostgreSQL)]

    API --> CACHE[(Upstash Redis)]
    CACHE -. fail-open fallback .-> DB

    DB --> PREV["/api/preview/:projectId/*"]
    PREV --> IFRAME[Live Responsive Preview]

    API --> CF[Wrangler & Cloudflare Pages API]
    CF --> LIVE[Public .pages.dev Website]

    API --> EMAIL[Resend Email]
```

---

## System Workflow

The implemented end-to-end user and system lifecycle:

```mermaid
flowchart LR
    A[User Input] --> B[AI Website Generation]
    B --> C[Website Preview]
    C --> D[Conversational Editing]
    D --> C
    C --> E[Cloudflare Deployment]
    E --> F[Live Website]
    F --> G[Ongoing Management]
    G --> D
```

1. **User Input** — An authenticated user creates a project in `/dashboard` and enters a natural-language prompt in `/workspace/[projectId]`.
2. **AI Website Generation** — `/api/generate` validates ownership, invokes Google Gemini (`generateWebsite`), repairs navigation links if needed, persists files in `project_files`, and saves a version snapshot.
3. **Website Preview** — `PreviewPanel` renders the generated site inside an iframe served by `/api/preview/[projectId]/[...path]` with desktop, tablet, and mobile viewports.
4. **Conversational Editing** — Follow-up prompts invoke `modifyWebsite` with current project files and recent chat history, applying targeted file operations and creating a new version snapshot.
5. **Deployment** — Clicking **Deploy** calls `/api/deploy`, validates `index.html` and file paths, and publishes static files to Cloudflare Pages via `deployToCloudflarePages`.
6. **Live Website** — Cloudflare Pages returns the live `.pages.dev` URL, which is recorded in Supabase (`projects` and `deployments`).
7. **Ongoing Management** — Users monitor project status, restore earlier snapshots (`/api/versions/restore`), unpublish deployments (`/api/deployments/remove`), purge cache (`/api/dashboard/purge`), and export PDF analytics reports (`/api/dashboard/report`).

---

## Project Structure

```text
chat2deploy/
├── app/
│   ├── api/                         # Next.js Route Handlers
│   │   ├── admin/careers/           # Career admin review, selection & notifications
│   │   ├── careers/apply/           # Public career application submission
│   │   ├── contact/                 # Contact form submission handler
│   │   ├── dashboard/               # Stats, PDF report & Redis cache purge
│   │   ├── deploy/                  # Cloudflare Pages deployment endpoint
│   │   ├── deployments/             # Deployment listing & removal
│   │   ├── generate/                # Gemini generation & modification endpoint
│   │   ├── my-applications/         # Authenticated applicant status & notifications
│   │   ├── notifications/           # In-app notification read endpoints
│   │   ├── preview/[projectId]/     # Stored static-file preview server
│   │   ├── projects/                # Project CRUD endpoints
│   │   └── versions/                # Version history & rollback endpoints
│   ├── auth/callback/               # Supabase auth callback handler
│   ├── components/                  # Shared UI, auth, dashboard & workspace components
│   ├── dashboard/                   # Authenticated project & analytics dashboard
│   ├── workspace/[projectId]/       # AI chat, live preview, deploy & version workspace
│   ├── login/ register/             # Authentication pages
│   ├── forgot-password/ reset-password/
│   ├── careers/ my-applications/ admin/
│   └── about/ contact/ docs/ faq/ features/ guides/ pricing/ resources/ support/
├── lib/
│   ├── ai/gemini.ts                 # Gemini key pool, retry, model fallback & file ops
│   ├── cloudflare.ts                # Path validation, Wrangler deploy & Pages cleanup
│   ├── supabase/                    # Browser, server & middleware Supabase clients
│   ├── redis.ts                     # Upstash Redis cache-aside & circuit breaker
│   ├── versions.ts                  # Version snapshot creation & restoration
│   ├── dashboard.ts                 # Dashboard stats & deployment aggregation
│   ├── report-pdf.ts                # PDFKit analytics report builder
│   ├── career-email.ts              # Career application emails & notifications
│   ├── contact-email.ts             # Contact form email delivery
│   ├── notifications.ts             # In-app notification persistence
│   ├── admin-auth.ts                # Server-side careers admin verification
│   └── careers.ts                   # Career validation & domain helpers
├── supabase/
│   └── migrations/                  # Ordered SQL migrations (001 through 009)
├── docs/
│   └── REDIS_IMPLEMENTATION.md      # Redis caching & circuit-breaker documentation
├── public/                          # Static assets (logo, icons, demo video)
├── tests/                           # Playwright & TypeScript integration tests
├── next.config.ts                   # Next.js configuration
├── playwright.config.ts             # Playwright test configuration
├── proxy.ts                         # Route protection middleware helper
├── tsconfig.json                    # TypeScript configuration
└── package.json                     # Dependencies and npm scripts
```

---

## Installation and Setup

### Prerequisites

- **Node.js** `20+` and **npm**
- A **Supabase** project (URL + anon key)
- A **Google Gemini** API key
- A **Cloudflare** Account ID and API token with Pages permissions (for deployment)
- *Optional:* **Upstash Redis** REST credentials (for caching) and a **Resend** API key (for emails)

### 1. Clone the Repository

```bash
git clone https://github.com/Abashansari/Chat2Deploy.git
cd Chat2Deploy
```

### 2. Install Dependencies

```bash
npm ci
```

### 3. Apply Database Migrations

In your Supabase project's **SQL Editor**, run the migration files in `supabase/migrations/` in numerical order from `001_initial_schema.sql` through `009_in_app_notifications_and_careers.sql`.

### 4. Configure Environment Variables

Create a `.env.local` file in the project root (never commit real secrets):

```env
# Supabase (Required)
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key

# Google Gemini AI (Required for website generation)
GOOGLE_GENERATIVE_AI_API_KEY=your_primary_gemini_key
GOOGLE_GENERATIVE_AI_BACKUP1_API_KEY=
GEMINI_MODEL=gemini-3.5-flash
GEMINI_FALLBACK_MODEL=gemini-3.8-flash

# Cloudflare Pages (Required for deployment)
CLOUDFLARE_API_TOKEN=your_cloudflare_api_token
CLOUDFLARE_ACCOUNT_ID=your_cloudflare_account_id

# Upstash Redis (Optional — fails open to Supabase if omitted)
UPSTASH_REDIS_REST_URL=
UPSTASH_REDIS_REST_TOKEN=

# Resend Email & App URLs (Optional — for contact & career notifications)
RESEND_API_KEY=
APP_URL=http://localhost:3000
NEXT_PUBLIC_APP_URL=http://localhost:3000
CAREERS_ADMIN_EMAIL=
CAREERS_FROM_EMAIL=
CONTACT_ADMIN_EMAIL=
CONTACT_FROM_EMAIL=
```

In Supabase Auth settings, add `http://localhost:3000/**` and `/auth/callback` to your allowed redirect URLs.

### 5. Start the Development Server

```bash
npm run dev
```

Open **`http://localhost:3000`** in your browser.

---

## API Overview

Private endpoints require an authenticated Supabase session and verify resource ownership server-side.

| Area | Endpoints | Purpose |
|---|---|---|
| **Projects** | `GET/POST /api/projects`, `PATCH/DELETE /api/projects/[projectId]` | Create, list, rename, and delete projects |
| **AI Generation** | `POST /api/generate` | Generate new static sites or apply targeted modifications |
| **Preview** | `GET /api/preview/[projectId]/[...path]` | Serve stored static files with MIME type headers |
| **Deployments** | `POST /api/deploy`, `GET /api/deployments`, `POST /api/deployments/remove` | Deploy to Cloudflare Pages, list history, and unpublish |
| **Versions** | `GET /api/versions`, `GET /api/versions/[versionNumber]`, `POST /api/versions/restore` | List snapshots, inspect details, and restore versions |
| **Dashboard** | `GET /api/dashboard/stats`, `GET /api/dashboard/report`, `POST /api/dashboard/purge` | Retrieve stats, download PDF report, and purge Redis cache |
| **Notifications & Careers** | `/api/notifications/**`, `/api/careers/apply`, `/api/my-applications`, `/api/admin/careers/**` | Manage career applications and in-app notifications |
| **Contact** | `POST /api/contact` | Rate-limited contact form submission and email delivery |

---

## Testing and Scripts

```bash
# Run ESLint
npm run lint

# Create production build
npm run build

# Start production server
npm run start

# Run Playwright end-to-end tests
npx playwright test
```

---

## Future Enhancements

> The following improvements are **planned/proposed** and are **not yet implemented** in the current version:

- **Framework Support** — Extend website generation capabilities to support React, Next.js, and other modern web development frameworks.
- **Own AI Model** — Explore developing or integrating a dedicated AI model to reduce dependency on third-party APIs and provide greater control over generation.
- **Real-Time Collaboration** — Allow multiple users to work on the same project simultaneously.
- **Template Library** — Provide ready-made website templates for categories such as portfolios, business websites, blogs, and e-commerce platforms.
- **Enhanced Deployment Options** — Support additional hosting providers alongside Cloudflare Pages.

---

## License

No `LICENSE` file is currently present in this repository. All rights remain with the author unless an explicit open-source license is added.

---

## Author

- **Name:** Abash Ansari
- **GitHub:** [https://github.com/Abashansari](https://github.com/Abashansari)
