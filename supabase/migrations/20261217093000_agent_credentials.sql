-- Агентские креды для password grant: случайный пароль, установленный
-- агенту через админ-API при создании ключа. Хранится рядом с ключом —
-- агентский пароль даёт тот же доступ, что и сам ключ.

ALTER TABLE public.agent_tokens
    ADD COLUMN IF NOT EXISTS agent_email TEXT NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS agent_password TEXT NOT NULL DEFAULT '';
