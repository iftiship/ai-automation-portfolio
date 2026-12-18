# AI Invoice Scanner Agent

## Workflow Preview
<img width="1150" height="690" alt="Screenshot 2026-12-18 191353" src="https://github.com/user-attachments/assets/a953e281-2272-42f0-a0b6-50391c13f061" />


> **Design Principle:** Validate files before calling AI, let Claude read verbatim figures, audit all INR/GST math deterministically in code, and report every outcome honestly.

## The Problem It Solves
Finance teams regularly receive mixed batches of PDFs, phone photos, and non-invoice uploads (receipts, screenshots, corrupted files):
1. **Wasted AI Credits & Dropped Files:** Sending oversized/invalid files to an LLM burns tokens, while naive loops silently drop rejected files in mixed batches.
2. **LLM Math Errors & Formula Injection:** Relying on AI to verify GST totals misses subtle arithmetic mismatches, and unescaped vendor strings starting with `=`, `+`, `-`, or `@` can inject formulas into Google Sheets.
3. **Silent Delivery Failures:** If Google Sheets or Slack rate-limits (`429`) mid-batch, forms shouldn't falsely claim everything succeeded.

I built this **18-functional-node n8n + Claude Sonnet 4.6 + Google Sheets + Slack** pipeline to handle batches up to **15 PDFs/images** via an authenticated **Form** or **`X-API-Key` Webhook**, verify Indian GST arithmetic (`±₹1.00` round-off), deduplicate and upsert into Google Sheets, alert Slack on flagged/rejected items, and catch delivery errors cleanly.

---

## How It Works

1. **Intake & File Routing (`Upload Invoice` / `Invoice Webhook` → `Prepare Files` → `PDF or Photo?`)**
   - Accepts up to 15 files per batch via n8n Form (`n8nUserAuth`) or `POST /webhook/invoice-scanner-webhook` (`headerAuth`).
   - Validates MIME type and size (PDFs ≤ 15 MB, images ≤ 5 MB, ≥ 100 bytes), tagging bad files as `invalid` so they bypass Claude and proceed straight to audit/rejection.
2. **Claude Vision & PDF Scan (`Scan PDF (Claude)` / `Scan Photo (Claude)` → `Combine Scans`)**
   - Uses native multimodal **Claude Sonnet 4.6** (`document` and `image` modes) with `3x` automatic retries (`retryOnFail`) and `continueRegularOutput`, keeping prompt-injection guardrails intact.
3. **INR/GST Audit, Sheets Upsert & Slack Alerts (`Audit & Normalize` → `Valid Invoice?` → `Log to Google Sheets` → `Needs Review?`)**
   - Enforces **INR-only** policy, validates calendar dates, checks pre-/post-discount GST math and line-item sums (`±₹1.00` INR tolerance), normalizes Indian corporate vendor suffixes (`Pvt. Ltd.` / `Private Limited`) into `dedupe_key`, and escapes spreadsheet formulas.
   - Upserts valid invoices (`appendOrUpdate` on `dedupe_key`) to Google Sheets and posts Slack alerts for `NEEDS_REVIEW` and `REJECTED` items—with `onError: continueErrorOutput` wired on Sheets and both Slack nodes.
4. **Merge Branches & Dynamic Reply (`Merge Results` → `Finalize Response` → `Form Trigger?`)**
   - Reconciles all normal and error branches (`inputs 0–5`) and renders either a tailored Form completion screen (`Show Form Result`) or a structured JSON summary (`Return Webhook Reply`).

---

## Tech Stack
- **Orchestration:** n8n (18 functional nodes + 4 color-coded stages, `binaryMode: "separate"`)
- **Document & Vision AI:** Anthropic Claude Sonnet 4.6 (`claude-sonnet-4-6`)
- **Ledger & Deduplication:** Google Sheets (`appendOrUpdate` on `dedupe_key`, 15 columns)
- **Alerts & Intake:** Slack OAuth2, n8n Form Trigger, Header-Auth POST Webhook

---

## Google Sheets Setup (Required `Invoices` Tab Columns)
Create a tab named `Invoices` (`gid=0`) with these 15 columns:
`dedupe_key`, `invoice_number`, `invoice_date`, `due_date`, `vendor_name`, `category`, `currency`, `subtotal`, `tax_amount`, `total_amount`, `audit_status`, `source_filename`, `submitted_by`, `line_items`, `notes`

## Known Limitations
- **Single-model AI:** Uses Claude Sonnet 4.6 with `3x` retry (`retryOnFail`) and routes parse/API errors cleanly to `REJECTED`, without a secondary LLM fallback.
- **Sync batch window:** Processing 10–15 large PDFs synchronously in a single request can approach reverse-proxy (~100s) HTTP timeouts.
- **Error workflow:** Attach your own n8n `errorWorkflow` in workflow settings after import for uncaught execution alerts.

## Quick Setup
1. Import [`workflow.json`](./workflow.json) into n8n.
2. Create the Google Sheet above and set `YOUR_GOOGLE_SHEET_ID` in **Log to Google Sheets** and the ledger link inside **Alert Slack (Needs Review)**.
3. Set `YOUR_SLACK_CHANNEL_ID` in **Alert Slack (Needs Review)** and **Alert Slack (Rejected)**.
4. Connect your **Anthropic**, **Google Sheets**, **Slack**, and **Header Auth** credentials, then publish the workflow.
