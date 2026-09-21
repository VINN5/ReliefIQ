# ReliefIQ

**An AI-powered knowledge and governance assistant for NGO staff — grounded answers, gap detection, and policy conflict detection, all traceable back to your organisation's own documents.**

ReliefIQ lets NGO staff ask natural-language questions and get answers cited directly from internal policy documents — with role-based access, an audit trail, and governance-focused features (compliance gap detection, policy conflict detection, and structured spreadsheet analysis) that go beyond simple document Q&A.

**Live demo:** _add your Vercel URL here once deployment is fully confirmed_

---

## Why ReliefIQ

Most "chat with your documents" tools stop at retrieval-augmented Q&A. ReliefIQ was built around a stricter premise: **an answer is only useful if it's traceable, permission-aware, and honest about what it doesn't know.** Every design decision follows from that:

- Answers are generated **only** from retrieved organisational content, never the model's general knowledge
- Every claim is cited; answers without verifiable citations are rejected server-side, not just requested via prompt
- Access is role-aware — a field worker and a program manager can ask the same question and legitimately get different results
- Every meaningful action is recorded in an audit trail an admin can actually review
- If an answer is low-confidence, ungrounded, or touches a sensitive category, the system says so and points to a human — it doesn't guess
- Where a computation can be done deterministically (spreadsheet diffs, gap/conflict counts), it's computed in code and only *narrated* by the LLM — never left for the model to calculate itself

## Key Features

### Core Q&A
- **Hybrid retrieval** over your own document library using pgvector similarity search
- **Grounded, cited generation** — every factual claim is traceable to a numbered source excerpt
- **Confidence scoring** (High / Medium / Low) based on retrieval match quality
- **Threaded chat interface** — ChatGPT-style sidebar with conversation history, grouped by recency, fully persisted across sessions

### Resilience
- **Multi-provider LLM fallback chain** (Gemini → Groq → Anthropic, OpenAI optional) with automatic cooldown and self-healing recovery
- Clean, user-facing error handling if every provider is temporarily unavailable — no raw server errors reach the UI

### Guardrails
- **Citation enforcement** — an LLM response with no verifiable citations is discarded and replaced with a safe fallback, never silently trusted
- **Prompt-injection defense**, applied at two points: primarily at ingestion time (when a document is first chunked), with a second defense-in-depth pass at query time
- **Human escalation** — low-confidence answers, rejected/ungrounded responses, and sensitive-category questions (safeguarding, legal, HR) are flagged with a suggested contact, not just answered blindly

### Access Control
- **Role-based access** across three tiers — `field_staff`, `manager`, `admin` — enforced at the API layer, not just hidden in the UI
- **Document-level restriction** — individual documents can be marked manager/admin-only and are excluded from retrieval entirely for other roles, not just hidden from the document list

### Document Management
- **Versioning** — replacing a document creates a new version linked to the old one; the old version is excluded from retrieval but preserved for audit history
- Upload validation, background processing pipeline (extraction → chunking → embedding), and live status tracking

### Structured Data (Spreadsheets)
- **Excel (.xlsx) and CSV ingestion** — each sheet is parsed into a real structured table (not flattened prose) and made queryable through Chat alongside your PDF/DOCX documents
- **Deterministic version-to-version comparison** — reuses the existing document versioning system: replace a spreadsheet with a new version, then get an exact, code-computed diff (rows added, rows removed, columns added/removed) per sheet. No LLM narrates the numbers — the diff itself is guaranteed accurate

### Governance Intelligence
- **Gap detection** — upload or paste a donor's policy requirements; ReliefIQ compares each requirement against your existing internal policies and flags what's covered, partially covered, or missing entirely
- **Conflict detection** — for any document, finds topically related content elsewhere in your knowledge base and flags genuine contradictions (e.g. one policy permitting something another prohibits), with a confidence score and explanation

### Observability
- **Full audit logging** — every sign-in, upload, query, and governance-tool run is recorded
- **Admin-only audit log viewer** with filtering by action type and user, not just raw database access

---

## Architecture

```mermaid
flowchart TD
    U[User] --> FE[React + TypeScript Frontend — Vercel]
    FE --> API[FastAPI Backend — Render]
    API --> AUTH[Auth + RBAC]
    API --> RET[Retrieval Service]
    API --> GEN[Generation Service]
    RET --> PG[(Supabase Postgres + pgvector)]
    GEN --> LLM{Provider Fallback Chain}
    LLM --> GEMINI[Gemini]
    LLM --> GROQ[Groq]
    LLM --> ANTHROPIC[Anthropic]
    API --> WORKER[Ingestion Worker]
    WORKER --> STORE[Supabase Storage]
    WORKER --> EXTRACT[Extraction / Spreadsheet Parsing]
    EXTRACT --> CHUNK[Chunking + Injection Filter] --> EMBED[Embedding] --> PG
    API --> AUDIT[(Audit Log)]
```

## Tech Stack

| Layer | Technology |
|---|---|
| Backend | FastAPI, SQLAlchemy, Alembic, Pydantic v2 |
| Database | PostgreSQL with `pgvector` (hosted on Supabase) |
| File Storage | Supabase Storage |
| Spreadsheet Parsing | `openpyxl` (xlsx), Python `csv` (csv) |
| Embeddings | sentence-transformers (`all-MiniLM-L6-v2`, 384-dim) |
| LLM Providers | Google Gemini, Groq, Anthropic Claude (OpenAI optional) |
| Frontend | React, TypeScript, Vite, Tailwind CSS |
| Auth | JWT-based, bcrypt password hashing, rate-limited endpoints |
| Hosting | Vercel (frontend), Render (backend), Supabase (database + file storage) |

## Project Structure

```
ReliefIQ/
├── backend/
│   ├── app/
│   │   ├── api/v1/          # Route handlers (auth, documents, query, conversations,
│   │   │                       gap_detection, conflict_detection, spreadsheets,
│   │   │                       admin_audit_log)
│   │   ├── models/          # SQLAlchemy models
│   │   ├── schemas/         # Pydantic request/response schemas
│   │   ├── services/        # Business logic (retrieval, generation, chunking,
│   │   │                       embedding, audit, content safety, ingestion,
│   │   │                       storage, spreadsheet parsing/comparison)
│   │   ├── workers/         # Background ingestion pipeline
│   │   ├── config.py
│   │   ├── database.py
│   │   └── main.py
│   └── alembic/              # Database migrations
└── frontend/
    └── src/
        ├── components/       # ChatPanel, ConversationSidebar, DocumentsPanel,
        │                       GapDetectionPanel, ConflictDetectionPanel,
        │                       SpreadsheetAnalysisPanel, AuditLogPanel
        ├── pages/             # Dashboard, SignIn, SignUp
        └── lib/               # API client, theme tokens
```

## Getting Started

### Prerequisites
- Python 3.12+
- Node.js 18+
- A Supabase project (Postgres with `pgvector` enabled, plus a private Storage bucket named `documents`)
- API keys for at least one LLM provider (Gemini, Groq, or Anthropic)

### Backend

```bash
cd backend
python -m venv venv

# Windows
venv\Scripts\Activate
# macOS/Linux
source venv/bin/activate

pip install -r requirements.txt
cp .env.example .env   # then fill in your own values — see below
alembic upgrade head
uvicorn app.main:app --reload
```

### Frontend

```bash
cd frontend
npm install
npm run dev
```

The app will be available at `http://localhost:5173`, talking to the API at `http://127.0.0.1:8000`.

### Environment Variables

| Variable | Description |
|---|---|
| `DATABASE_URL` | Supabase PostgreSQL connection string (use the Session Pooler URI if your network doesn't resolve the direct-connection hostname) |
| `JWT_SECRET_KEY` | Secret used to sign auth tokens — generate a real random value, never use a placeholder |
| `SUPABASE_URL` | Your Supabase project URL |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase service_role key — server-side only, never expose to the frontend |
| `SUPABASE_STORAGE_BUCKET` | Storage bucket name for uploaded documents (default: `documents`) |
| `GENERATION_PROVIDER` | Primary LLM provider (`gemini`, `groq`, or `anthropic`) |
| `FALLBACK_PROVIDERS` | Comma-separated fallback order, e.g. `groq,anthropic` |
| `GEMINI_API_KEY` / `GROQ_API_KEY` / `ANTHROPIC_API_KEY` | Provider API keys — only the ones you intend to use need to be set |
| `MAX_UPLOAD_SIZE_MB` | Max document upload size (default: 25) |

## Roles & Permissions

| Capability | Field Staff | Manager | Admin |
|---|:---:|:---:|:---:|
| Ask questions / view chat history | ✅ | ✅ | ✅ |
| View/upload/version documents & spreadsheets | ❌ | ✅ | ✅ |
| Restrict documents to manager/admin | ❌ | ✅ | ✅ |
| Compare spreadsheet versions | ❌ | ✅ | ✅ |
| Run gap detection | ❌ | ✅ | ✅ |
| Run conflict detection | ❌ | ✅ | ✅ |
| View the audit log | ❌ | ❌ | ✅ |

## Deployment

Currently deployed as:
- **Frontend** — Vercel
- **Backend** — Render (Web Service)
- **Database + File Storage** — Supabase (Postgres with `pgvector`, plus Storage for uploaded documents)

A note on the free-tier hosting choices here, for anyone reading this as a reference: Render's free Postgres expires permanently after 30 days, and its free web services have an ephemeral filesystem that's wiped on every idle spin-down — both of which shaped the decision to move the database and file storage to Supabase rather than relying on Render for either.

## Known Limitations

Being upfront about what's intentionally out of scope or still in progress:

- **Single point of failure in practice** — while three providers are supported, only one may be genuinely available at a given time depending on account status/region; this is an external dependency issue, not a code limitation
- **No automated test suite** yet
- **PII masking** and an **analytics dashboard** are planned but not yet implemented
- Requirement/chunk splitting in gap and conflict detection is heuristic-based, not a true document-structure parser
- Spreadsheet row comparison is whole-row-based (added/removed), not per-cell — a single changed value in a row shows as that row being removed and a new version added, rather than a highlighted single-cell change

## Roadmap

- [ ] Policy version comparison for prose documents (diff two versions of a PDF/DOCX policy — spreadsheet version comparison is already implemented)
- [ ] Duplicate document detection
- [ ] Compliance scoring by department/program
- [ ] Policy expiry and review reminders
- [ ] Policy impact analysis (what else might a policy change affect)
- [ ] Org-wide compliance dashboard
- [ ] PII masking on ingestion
- [ ] Usage analytics dashboard
- [ ] Document author + richer citation metadata (version, upload date, author shown per citation)
- [ ] Automated test suite

## License
