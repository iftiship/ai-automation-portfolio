-- CarePoint Healthcare Support RAG — Supabase Setup
-- Run in the Supabase SQL Editor before importing workflow.json.

-- 1. Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. Vector store table for clinic knowledge-base chunks
CREATE TABLE IF NOT EXISTS public.medical_test (
  id bigserial PRIMARY KEY,
  content text,
  metadata jsonb,
  embedding vector(1536)
);

-- Fast cosine similarity search + fast per-file re-sync deletion
CREATE INDEX IF NOT EXISTS medical_test_embedding_idx
  ON public.medical_test
  USING hnsw (embedding vector_cosine_ops);

CREATE INDEX IF NOT EXISTS medical_test_file_id_idx
  ON public.medical_test
  USING btree ((metadata ->> 'file_id'));

-- Lock down from public anon/authenticated API access
-- (n8n uses your Supabase secret/service role or Postgres owner connection)
ALTER TABLE public.medical_test ENABLE ROW LEVEL SECURITY;

-- 3. Similarity search RPC used by n8n Supabase Vector Store
CREATE OR REPLACE FUNCTION public.match_medical_test(
  query_embedding vector,
  match_count integer DEFAULT 5,
  filter jsonb DEFAULT '{}'::jsonb
)
RETURNS TABLE (
  id bigint,
  content text,
  metadata jsonb,
  similarity double precision
)
LANGUAGE plpgsql
SET search_path = public, extensions
AS $$
BEGIN
  RETURN QUERY
  SELECT
    medical_test.id,
    medical_test.content,
    medical_test.metadata,
    1 - (medical_test.embedding <=> query_embedding) AS similarity
  FROM public.medical_test
  WHERE medical_test.metadata @> filter
  ORDER BY medical_test.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;

-- 4. Private chat history table used by n8n Postgres Chat Memory
CREATE TABLE IF NOT EXISTS public.n8n_chat_histories (
  id serial PRIMARY KEY,
  session_id varchar NOT NULL,
  message jsonb NOT NULL
);

CREATE INDEX IF NOT EXISTS n8n_chat_histories_session_id_idx
  ON public.n8n_chat_histories (session_id);

-- Lock down patient chat logs from public client access
ALTER TABLE public.n8n_chat_histories ENABLE ROW LEVEL SECURITY;
