# n8n AI & Retail Automation Portfolio

Built by **Iftikar Rahman** · [LinkedIn](https://linkedin.com/in/ifti-ahmed-ai)

Production-grade **n8n** workflows engineered with structured JSON outputs, pre-flight validation, automatic LLM fallback routing, human-in-the-loop (HITL) approvals, and audit logging.

## Flagship Automations

| # | Project | Stack | Status |
|---|---|---|---|
| 1 | **[Product Attribute Tagger](./product-attribute-tagger/)** | n8n, Gemini 3 Flash Vision, OpenAI `gpt-4o-mini` Fallback, Google Drive, Google Sheets, Telegram HITL | **Working Demo** |
| 2 | **[Retail Support RAG Agent](./retail-support-rag-agent/)** | n8n, Supabase `pgvector`, OpenAI `text-embedding-3-small`, Gemini 2.5 Flash + `gpt-4o-mini` Fallback, Telegram Escalation | **Working Demo** |
| 3 | **[Store Inventory & Coaching Agent](./store-inventory-coaching-agent/)** | n8n, Supabase, Gemini 2.5 Flash + `gpt-4o-mini` Fallback, Telegram HITL Transfer Approvals | **Working Demo** |
| 4 | **[Ask-Your-Sales-Data Agent](./ask-your-sales-data-agent/)** | n8n, DeepSeek Chat + `gpt-4o-mini` Fallback, Supabase, Slack, WhatsApp, Web Chat, SQL/PII Guardrails | **Working Demo** |
| 5 | **[InvoiceGuard: Invoice vs PO Checker](./invoiceguard-invoice-po-checker/)** | n8n, OpenAI PDF/Vision AI, Google Drive, Airtable, Telegram HITL Approval & Audit Log | **Working Demo** |
| 6 | **[Speed-to-Lead Agent](./speed-to-lead-agent/)** | n8n, DeepSeek Chat, Notion CRM, Gmail HTML, Telegram Alerts | **Working Demo** |
| 7 | **[AI Invoice Scanner & Sheets Logger](./ai-invoice-scanner-sheets-logger/)** | n8n, Claude Sonnet 4.6 (PDF & Vision), Google Sheets, Slack Alerts, Form & Webhook | **Working Demo** |

---

## Reliability & Engineering Standards
- **Structured JSON Enforcement:** Strict schema parsing and taxonomy normalization.
- **Pre-Flight & Idempotency Gates:** MIME/size validation, duplicate checks, and SKU deduplication before incurring LLM costs.
- **Automatic Fallback Routing:** Primary model failures route seamlessly to secondary vision/LLM providers across multi-LLM pipelines.
- **Human-in-the-Loop (HITL):** Low-confidence items, transfers, and PO mismatches pause for 1-tap Telegram approval before catalog/PO updates.
- **Error Monitoring & Audit Trails:** Dedicated `errorTrigger` safety nets and structured Airtable/Supabase/Sheets audit logging.
