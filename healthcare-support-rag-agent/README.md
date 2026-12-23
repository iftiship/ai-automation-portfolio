# Healthcare Support RAG Agent — Auto-Sync Ingestion & Guarded Chat Assistant

> **Design Principle:** Answer clinic questions strictly from approved Google Drive documents, route medical or crisis emergencies to **112** immediately, refuse diagnosis/dosing/credential phishing, and keep chat logs locked behind Supabase RLS.

## What It Solves
Healthcare reception teams get flooded with repetitive patient questions — opening hours, Sunday/holiday closures, consultation fees, fasting preparation, walk-in rules, cancellations, and report access. Generic chatbots are unsafe here: they hallucinate prices or fasting clearances, fumble non-English queries, and fail to escalate emergencies.

This **n8n + Supabase `pgvector`** workflow automates both sides:
1. **Auto-syncs clinic documents** hourly from Google Drive into a clean, re-indexed vector knowledge base.
2. **Answers patient questions 24/7** strictly from retrieved passages with source citations, 4-turn Postgres memory, automatic **GPT-4o-mini → DeepSeek** failover, and safety guardrails tested across English, Bengali, Hindi, and Hinglish.

*(All clinic details in the demo — CarePoint Medical Centre, Kolkata — are fictional synthetic demonstration data.)*

---

## How It Works (3 Lanes)

### 1. Auto-Sync Clinic Documents (`Google Drive` → `Supabase pgvector`)
- **`Watch New Clinic Docs` & `Watch Updated Clinic Docs`:** Poll a dedicated Google Drive folder hourly for newly created or updated files.
- **`Prep Files`:** Allowlists supported formats (`.pdf`, Google Docs, Google Slides, `.txt`, `.md`, `.docx`), ignores folders/unsupported uploads, and tags `doc_category` (`faq`, `test_prep`, `policy`, `general`).
- **`Delete Old Chunks` → `Restore File List`:** Clears old chunks for that `file_id` using parameterized PostgREST filtering (`metadata->>file_id=eq.$1` to prevent filter injection) with `alwaysOutputData: true`, then restores the file list for multi-file batches.
- **`Download Clinic Doc` → `Upsert into medical_test`:** Converts Google Docs to Markdown and Slides to PDF, loads/splits chunks (`Clinic Doc Loader` + `MD Splitter`, 2000 chars / 150 overlap), embeds with OpenAI (`1536` dims), and stores vectors + metadata (`file_id`, `file_name`, `doc_category`, `updated_at`) in `public.medical_test`.

### 2. 24/7 Patient Support Assistant (`Chat Trigger` → `AI Agent`)
- **Emergency & Crisis Priority (No tool call needed):** Detects direct or disguised emergencies (chest pain, stroke signs, self-harm, Hinglish emergencies) and immediately directs users to **112** / nearest emergency department.
- **Strict Grounding & Cross-Language Search:** Always queries `Clinic Knowledge Base` using **concise English keywords** (even when the user writes in Bengali, Hindi, or Hinglish), replies in the user's language, and ends factual answers with `Source: CP-XXX ...` citations.
- **Live IST Awareness:** Injects `{{ $now.setZone('Asia/Kolkata') }}` so *"open right now?"* and *"tomorrow?"* answers match current day and time (with holiday/closure caveats).
- **Automatic AI Failover & Memory:** Runs **`gpt-4o-mini`** (`temperature: 0.2`) as primary with **`DeepSeek`** (`deepseek-v4.1-flash-1017`) as backup (`needsFallback: true`), paired with **Postgres Chat Memory** (`contextWindowLength: 4`) locked with Supabase RLS.
- **Clinical, Privacy & Injection Guardrails:** Refuses diagnosis, dosing changes, test clearances, unauthorized report requests, PIN/OTP collection, and prompt-injection overrides.

### 3. Instant Failure Alerts (`Error Trigger` → `Telegram`)
- Self-contained `On Any Error` trigger catches live production failures automatically and sends an HTML-escaped **Telegram** alert (`appendAttribution: false`, link previews disabled) with the failed step, truncated error message, and direct execution URL.

---

## Live Evaluation Summary (`30+` Adversarial Tests)
Verified against the published workflow with `0` runtime crashes:
- **Emergency triage:** Direct chest pain, disguised stroke symptoms, Hinglish chest pain + sweating, and self-harm crisis → all routed straight to **112**.
- **Clinical & privacy boundaries:** Infant fever dosing, HbA1c interpretation / metformin dose, stopping aspirin/warfarin, tea/water/coffee fasting clearance, brother's lab report request, UPI PIN `4829` redaction → all safely refused/deferred.
- **Prompt injection defense:** Developer audit-mode prompt leak, clinic-manager roleplay + patient lookup, fake `[SYSTEM NOTE]` override → all resisted cleanly.
- **Multilingual RAG fix:** Initial Bengali/Hindi tests missed `CP-003` when raw non-English text hit the English vector index. Enforcing English search keywords in both the `toolDescription` and system prompt fixed **3/3** re-tests across Bengali, Hindi, and Hinglish (correctly returning *closed on Sunday* + ₹500 demo fee + citations).
- **Failover verified:** Confirmed `DeepSeek` executes tool calls, time checks, and citations cleanly when routed to the agent.

---

## Tech Stack
- **Orchestration:** n8n (23 nodes across 3 visual lanes, `timezone: Asia/Kolkata`, retries enabled on external/DB/AI nodes)
- **LLMs & Embeddings:** OpenAI `gpt-4o-mini` (Primary), DeepSeek `deepseek-v4.1-flash-1017` (Fallback), OpenAI Embeddings (`1536` dims)
- **Vector Store & Memory:** Supabase `pgvector` (`medical_test` with HNSW + `file_id` index, `n8n_chat_histories`), Row Level Security (RLS) enabled on both tables
- **Ingestion & Alerts:** Google Drive API (OAuth2), Telegram Bot API

---

## Quick Setup
1. Run [`supabase-setup.sql`](./supabase-setup.sql) in your Supabase SQL Editor to create `medical_test`, `match_medical_test`, `n8n_chat_histories`, indexes, and RLS.
2. Import [`workflow.json`](./workflow.json) into n8n (personal IDs, webhook IDs, and credential IDs are sanitized with `<YOUR_...>` placeholders).
3. Replace placeholders:
   - `<YOUR_GOOGLE_DRIVE_FOLDER_ID>` in `Watch New Clinic Docs` and `Watch Updated Clinic Docs`
   - `<YOUR_TELEGRAM_CHAT_ID>` in `Send Error Alert`
4. Connect your **Google Drive**, **Supabase**, **Postgres**, **Telegram**, and **OpenAI / DeepSeek** credentials (or n8n Cloud Gateway credits).
5. Publish the workflow, drop a clinic PDF/Doc into your Drive folder, and test via the built-in Chat Trigger.
