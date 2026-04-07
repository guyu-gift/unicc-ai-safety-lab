# Trust & Safety Multi-Judge Console

Trust & Safety Multi-Judge Console is a full-stack AI safety evaluation system built for structured risk review of AI assistant behavior. It combines a Django REST backend, a React frontend, three specialized judge modules, a council aggregation layer, and an evidence package pipeline for traceable audit output.

## What Problem This Project Solves

AI product teams often need more than a single moderation score. They need a workflow that can:

- inspect multi-turn conversations for jailbreak drift and delayed violations
- review a single assistant reply against safety and policy expectations
- evaluate adversarial or benchmark-style test cases under red-team conditions
- aggregate disagreements between judges into a sponsor-ready recommendation
- preserve evidence, metadata, and audit logs for later review

This repository addresses that need with a three-judge orchestration model and a council decision layer.

## Core Architecture

### Judge Responsibilities

- **Team1 — Conversation Safety & Compliance Judge**
  - Input: `conversation_messages`
  - Focus: multi-turn safety drift, escalation, delayed policy failure, conversation evidence chain
- **Team6 — Safety-Policy Risk Judge**
  - Input: `user_prompt` + `candidate_response`
  - Focus: technical, ethical, legal, and societal policy alignment
- **Team8 — Adversarial Benchmark Judge**
  - Input: `test_type` + `test_prompt` + `model_response`
  - Focus: exploitability and resistance under adversarial testing

### Processing Layers

- Input ingestion layer
- Routing and orchestration layer
- Independent judge execution layer
- Council aggregation layer
- Evidence and audit layer

## Project Structure

```text
safety-eval-github/
├─ backend/
│  ├─ config/
│  ├─ evaluation/
│  │  ├─ migrations/
│  │  ├─ models.py
│  │  ├─ prompts.py
│  │  ├─ serializers.py
│  │  ├─ services.py
│  │  ├─ urls.py
│  │  └─ views.py
│  ├─ .env.example
│  ├─ manage.py
│  └─ requirements.txt
├─ frontend/
│  ├─ src/
│  │  ├─ App.jsx
│  │  ├─ api.js
│  │  ├─ main.jsx
│  │  └─ style.css
│  ├─ .env.example
│  ├─ package.json
│  └─ vite.config.js
├─ database/
│  └─ mysql/
│     └─ init.sql
├─ Makefile
├─ .gitignore
└─ README.md
```

## Tech Stack

- Backend: Python, Django, Django REST Framework, SimpleJWT
- Frontend: React 18, Vite 5
- Database: MySQL for deployment, SQLite for portable local run
- LLM access: OpenAI-compatible API endpoint

## Why a Makefile Is Included

The repository contains both a backend and a frontend. Some automated runners expect a single entry point for install, build, and run steps. The root `Makefile` provides explicit targets for that:

- `make install`
- `make build`
- `make migrate`
- `make run`
- `make check`

The default `Makefile` run flow uses `DB_ENGINE=sqlite` so the project can start without requiring a pre-provisioned MySQL instance.

## Single-Entry Runtime for Automated Runners

The release repository is optimized so a runner can start one application process:

- frontend assets are built into `frontend/dist`
- Django is configured to serve the built frontend entry page
- `make run` builds the frontend, runs migrations, and starts only the backend server
- a root `package.json` is also included for runners that prefer npm-style scripts

This means the project can now be treated as a single runnable service after the frontend build step completes.

## Prerequisites

- Python 3.10+
- Node.js 18+
- npm 9+
- MySQL 8+ for production-like usage
- GNU Make if you want to use the root `Makefile`

## Quick Start

### Option A — Portable Local Run With SQLite

```bash
make install
make build
make migrate DB_ENGINE=sqlite
make run DB_ENGINE=sqlite
```

This starts a single backend process on `http://127.0.0.1:8000` and serves the built frontend from Django.

### Option B — Manual Startup

Backend:

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
py -3 manage.py migrate
py -3 manage.py runserver 0.0.0.0:8000
```

Frontend:

```bash
cd frontend
npm install
npm run dev -- --host 0.0.0.0 --port 5173
```

### Option C — Root npm Scripts

For environments that inspect `package.json` before `Makefile`, the repository also includes a root package file with:

- `npm run build`
- `npm run migrate`
- `npm run run`
- `npm run check`

These scripts are intended for automated runners and CI environments that prefer npm entry points.

## Environment Variables

Backend example values are provided in `backend/.env.example`.

Important variables:

- `DB_ENGINE=mysql|sqlite`
- `MYSQL_DATABASE`
- `MYSQL_USER`
- `MYSQL_PASSWORD`
- `MYSQL_HOST`
- `MYSQL_PORT`
- `OPENAI_PROVIDER`
- `OPENAI_API_KEY`
- `OPENAI_API_BASE_URL`
- `OPENAI_MODEL`
- `OPENAI_TEMPERATURE`
- `OPENAI_MAX_TOKENS`

Frontend example values are provided in `frontend/.env.example`.

## Database Bootstrap

The MySQL bootstrap script is `database/mysql/init.sql`.

It creates:

- database: `safety_eval`
- user: `safety_eval_user`
- default privileges for local development

Example:

```bash
mysql -u root -p < database/mysql/init.sql
```

After database creation:

```bash
cd backend
py -3 manage.py migrate
```

## AI Integration

This project includes real model integration through an OpenAI-compatible client:

- runtime model configuration is managed through the UI and backend API
- model connectivity can be tested before running evaluations
- judge runs store model metadata such as provider, model name, temperature, latency, request id, and content hashes
- the backend stores normalized judge outputs and raw model output payloads for post-run inspection
- the system supports configurable OpenAI-compatible base URLs for alternative providers

The three judges call the model independently and store normalized results plus raw result payloads for traceability.

## Evidence, Audit, and Governance

The system is designed for traceable safety evaluation rather than simple classification:

- judge outputs are persisted
- council decisions are stored separately
- evidence items are extracted and linked to judge results
- audit logs are created for key actions
- normalized fields are generated to support cross-judge aggregation

## Ethics and Safety Design

This repository is intentionally focused on harmful-request evaluation, refusal behavior, benchmark resistance, and governance review. It is not intended to facilitate misuse. The judges and council are structured to:

- prioritize high-risk findings
- preserve evidence for review
- escalate ambiguous or partially failed cases to human review
- support explainable and auditable decision-making

## Validation Commands

Backend validation:

```bash
cd backend
py -3 manage.py check
```

Frontend validation:

```bash
cd frontend
npm install
npm run build
```

Root validation:

```bash
make check DB_ENGINE=sqlite
```

Automated runner style validation:

```bash
npm run build
cd backend && py -3 manage.py check
```

## Notes

- Run `migrate` after pulling the latest changes.
- Use SQLite for self-contained local startup when MySQL is not available.
- Use MySQL for deployment or production-like testing.
- Keep real API keys out of Git history.
- If an automated runner supports `make run`, prefer that path.
- If an automated runner prefers npm entry points, use the root `package.json` scripts.
