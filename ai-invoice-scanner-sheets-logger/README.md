# AI Invoice Scanner Agent

## Workflow Preview
<img width="1150" height="690" alt="Screenshot 2026-12-18 191353" src="https://github.com/user-attachments/assets/a953e281-2272-42f0-a0b6-50391c13f061" />

> **Design Principle:** Validate files first, let Claude read printed numbers verbatim, verify all GST math in code, and alert Slack only on exceptions.

## The Problem It Solves
Every week, finance and operations teams lose hours dealing with vendor bills arriving as mixed PDFs, scans, and phone photos:
1. **Manual Data Entry:** Typing vendor names, invoice numbers, dates, tax amounts, and line items into spreadsheets is slow and error-prone.
2. **Silent Billing & Tax Mistakes:** Missing GST errors, duplicate bills (`Pvt. Ltd.` vs. `Private Limited`), or non-INR invoices causes overpayments and compliance headaches.
3. **Unreliable AI Scripts:** Naive AI automations waste tokens on junk files, quietly drop failed uploads in mixed batches, or fail silently when Sheets/Slack hits a rate limit.

### Clear ROI
- **Up to 15 invoices per batch → structured 15-column Google Sheet** in seconds via an authenticated team **Form** or **API Webhook**.
- **Zero wasted AI credits or duplicate ledger rows:** Junk/invalid files skip Claude automatically, and duplicate invoices update cleanly instead of creating repeat rows.
- **Exception-only review:** Clean INR/GST invoices log automatically with zero noise; only math mismatches, low-confidence scans, or rejected files ping **Slack**.

---

## How It Works

1. **Intake & File Check:** Accepts up to 15 PDFs or photos via n8n Form (user login required) or `X-API-Key` Webhook, checking size and file format before touching AI.
2. **AI Document & Vision Extraction:** Uses **Claude Sonnet 4.6** (with 3× automatic retries) to extract vendor, dates, category, line items, and exact printed totals from PDFs and photos—invalid files bypass AI completely.
3. **INR & GST Math Audit:** Verifies INR currency rules, GST arithmetic (`±₹1` round-off), line-item sums, valid dates, and formula-injection safety in deterministic code—then upserts valid bills into **Google Sheets**.
4. **Slack Alerts & Clear Batch Summary:** Sends detailed Slack alerts for `NEEDS_REVIEW` or `REJECTED` items, catches any Sheets/Slack outage without dropping the batch, and returns an exact status screen (or JSON summary) showing what succeeded or failed.

---

## Tech Stack
- **Orchestration:** n8n (18 functional nodes, 4 color-coded stages)
- **Document & Vision AI:** Anthropic Claude Sonnet 4.6 (`claude-sonnet-4-6`)
- **Ledger & Deduplication:** Google Sheets (`Invoices` tab, 15 columns, upsert on `dedupe_key`)
- **Intake & Alerts:** Authenticated n8n Form, Header-Auth POST Webhook (`X-API-Key`), Slack OAuth2

---

## Google Sheets Setup (Required `Invoices` Tab Columns)
Create a tab named `Invoices` (`gid=0`) with these 15 columns:
`dedupe_key`, `invoice_number`, `invoice_date`, `due_date`, `vendor_name`, `category`, `currency`, `subtotal`, `tax_amount`, `total_amount`, `audit_status`, `source_filename`, `submitted_by`, `line_items`, `notes`

## Known Limitations
- **Single-model AI:** Uses Claude Sonnet 4.6 with `3x` retry (`retryOnFail`) and routes parse/API errors cleanly to `REJECTED`, without a secondary LLM fallback.
- **Sync batch window:** Processing 10–15 large PDFs synchronously in one request can approach reverse-proxy (~100s) HTTP timeouts.
- **Error workflow:** Attach your own n8n `errorWorkflow` in workflow settings after import for uncaught execution alerts.

## Quick Setup
1. Import [`workflow.json`](./workflow.json) into n8n.
2. Create the Google Sheet above and set `YOUR_GOOGLE_SHEET_ID` in **Log to Google Sheets** and the ledger link inside **Alert Slack (Needs Review)**.
3. Set `YOUR_SLACK_CHANNEL_ID` in **Alert Slack (Needs Review)** and **Alert Slack (Rejected)**.
4. Connect your **Anthropic**, **Google Sheets**, **Slack**, and **Header Auth** credentials, then publish the workflow.
