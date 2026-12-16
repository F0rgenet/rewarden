-- Персональные ключи ИИ-агентов. Ключ даёт агенту права самого юзера:
-- агент ходит теми же RPC/REST с JWT этого юзера (RLS изолирует данные).
-- Хранится только SHA-256 хеш ключа; сырой ключ показывается один раз.

CREATE TABLE public.agent_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL DEFAULT 'Агент',
    key_hash TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_used_at TIMESTAMPTZ,
    revoked BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX idx_agent_tokens_user ON public.agent_tokens(user_id);
CREATE INDEX idx_agent_tokens_hash ON public.agent_tokens(key_hash);

ALTER TABLE public.agent_tokens ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own agent tokens"
    ON public.agent_tokens FOR ALL
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);
