# AI Automation Portfolio

Built by **Iftikar Rahman** · [LinkedIn](https://linkedin.com/in/ifti-ahmed-ai)

Real-world AI automations that cut manual ops, catch costly mistakes, and respond to leads and customers in seconds. Built with n8n, code-checked math, human approvals, and instant error alerts.

## Flagship Automations

| # | Project | Stack | Status |
|---|---|---|---|
| 1 | **[Product Attribute Tagger](./product-attribute-tagger/)** | n8n, Gemini 3 Flash Vision, OpenAI `gpt-4o-mini` Fallback, Google Drive, Google Sheets, Telegram HITL | **Working Demo** |
| 2 | **[Retail Support RAG Agent](./retail-support-rag-agent/)** | n8n, Supabase `pgvector`, OpenAI `text-embedding-3-small`, Gemini 2.5 Flash + `gpt-4o-mini` Fallback, Telegram Escalation | **Working Demo** |
| 3 | **[Store Inventory & Coaching Agent](./store-inventory-coaching-agent/)** | n8n, Supabase, Gemini 2.5 Flash + `gpt-4o-mini` Fallback, Telegram HITL Transfer Approvals | **Working Demo** |
| 4 | **[Ask-Your-Sales-Data Agent](./ask-your-sales-data-agent/)** | n8n, DeepSeek Chat + `gpt-4o-mini` Fallback, Supabase, Slack, WhatsApp, Web Chat, SQL/PII Guardrails | **Working Demo** |
| 5 | **[InvoiceGuard: Invoice vs PO Checker](./invoiceguard-invoice-po-checker/)** | n8n, OpenAI PDF/Vision AI, Google Drive, Airtable, Telegram HITL Approval & Audit Log | **Working Demo** |
| 6 | **[Speed-to-Lead Agent](./speed-to-lead-agent/)** | n8n, DeepSeek Chat, Notion CRM, Gmail HTML, Telegram Alerts | **Working Demo** |
| 7 | **[AI Invoice Scanner Agent](./ai-invoice-scanner-sheets-logger/)** | n8n, Claude Sonnet 4.6 (PDF & Vision), Google Sheets, Slack Alerts, Form & Webhook | **Working Demo** |
| 8 | **[Healthcare Support RAG Agent](./healthcare-support-rag-agent/)** | n8n, Supabase `pgvector` + RLS, OpenAI Embeddings (`1536`), `gpt-4o-mini` + DeepSeek Fallback, Google Drive Auto-Sync, Telegram Alerts | **Working Demo** |

---

## Reliability & Engineering Standards
- **Structured, Checked Outputs:** Clean JSON schemas plus code checks for GST, math, and catalog formatting.
- **No Wasted AI Costs:** File-type, size, and duplicate checks run before calling any AI model.
- **Backup AI & Retries:** Multi-model fallbacks across 5 workflows, plus automatic retries on the rest.
- **Human Approval:** Low-confidence items, transfers, and PO mismatches pause for 1-tap Telegram approval before updating live data.
- **Error Alerts & Audit Logs:** Instant `errorTrigger` alerts (7/8 built in; configurable on the batch invoice scanner) and Airtable, Supabase, or Sheets logs.
