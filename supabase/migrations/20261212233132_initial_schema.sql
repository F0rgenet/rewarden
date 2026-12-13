-- ============================================================================
-- REWARDEN MVP — COMPLETE DATABASE SCHEMA, RLS, STORAGE & ATOMIC RPCs
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. ENUMS
DO $$ BEGIN
    CREATE TYPE task_category AS ENUM ('study', 'work', 'sport', 'other');
    CREATE TYPE recurrence_type AS ENUM ('none', 'daily', 'weekly', 'monthly');
    CREATE TYPE reward_category AS ENUM ('drinks', 'entertainment', 'shopping', 'other');
    CREATE TYPE generation_status AS ENUM ('pending', 'generating_prompt', 'generating_image', 'completed', 'failed');
    CREATE TYPE transaction_type AS ENUM ('task_reward', 'task_reward_reversal', 'reward_purchase', 'conversion', 'expense');
    CREATE TYPE currency_type AS ENUM ('coins', 'rub');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- ============================================================================
-- 2. TABLES
-- ============================================================================

-- Серверная конфигурация экономики (курс конвертации задаётся только на бэкенде)
CREATE TABLE public.app_config (
    key TEXT PRIMARY KEY,
    value JSONB NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.app_config (key, value)
VALUES ('coins_per_ruble', '10'::jsonb)
ON CONFLICT (key) DO NOTHING;

-- Профили и настройки пользователя
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name TEXT NOT NULL DEFAULT 'Пользователь',
    timezone TEXT NOT NULL DEFAULT 'Europe/Moscow',
    notifications_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Кошелёк пользователя (изменяется ТОЛЬКО через SECURITY DEFINER RPC)
CREATE TABLE public.wallets (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    coins_balance INTEGER NOT NULL DEFAULT 0 CHECK (coins_balance >= 0),
    money_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00, -- может быть < 0 согласно п. 7.3 PRD
    total_converted NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (total_converted >= 0),
    total_expenses NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (total_expenses >= 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Задачи (шаблоны для повторяющихся и разовых задач)
CREATE TABLE public.tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL CHECK (char_length(trim(title)) > 0),
    description TEXT,
    category task_category NOT NULL DEFAULT 'other',
    reward_coins INTEGER NOT NULL CHECK (reward_coins > 0),
    start_date DATE NOT NULL,
    recurrence_type recurrence_type NOT NULL DEFAULT 'none',
    recurrence_days SMALLINT[], -- массив дней недели 1..7 (ISO: 1=Пн, 7=Вс) для weekly
    recurrence_end_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT valid_recurrence_dates CHECK (recurrence_end_date IS NULL OR recurrence_end_date >= start_date)
);

-- Выполнения задач (одна запись на конкретную дату экземпляра)
CREATE TABLE public.task_completions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_id UUID NOT NULL REFERENCES public.tasks(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    occurrence_date DATE NOT NULL,
    reward_coins INTEGER NOT NULL CHECK (reward_coins > 0),
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (task_id, occurrence_date)
);

-- Награды в магазине
CREATE TABLE public.rewards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL CHECK (char_length(trim(title)) > 0),
    description TEXT,
    category reward_category NOT NULL DEFAULT 'other',
    price_coins INTEGER NOT NULL CHECK (price_coins > 0),
    image_path TEXT,
    image_prompt TEXT,
    generation_status generation_status NOT NULL DEFAULT 'pending',
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Лог AI-генераций изображений наград
CREATE TABLE public.reward_generations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reward_id UUID NOT NULL REFERENCES public.rewards(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    status generation_status NOT NULL DEFAULT 'pending',
    generated_prompt TEXT,
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- Единый журнал транзакций
CREATE TABLE public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    type transaction_type NOT NULL,
    currency currency_type NOT NULL,
    amount NUMERIC(12, 2) NOT NULL, -- > 0 начисление, < 0 списание
    description TEXT NOT NULL,
    reference_id UUID,
    idempotency_key TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, idempotency_key)
);

-- ============================================================================
-- 3. INDEXES
-- ============================================================================

CREATE INDEX idx_tasks_user_active ON public.tasks(user_id, is_active, start_date);
CREATE INDEX idx_task_completions_user_date ON public.task_completions(user_id, occurrence_date);
CREATE INDEX idx_rewards_user_category ON public.rewards(user_id, is_archived, category);
CREATE INDEX idx_reward_generations_reward ON public.reward_generations(reward_id, created_at DESC);
CREATE INDEX idx_transactions_user_created ON public.transactions(user_id, created_at DESC);

-- ============================================================================
-- 4. TRIGGERS (updated_at & Auto-Onboarding)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER set_updated_at_profiles
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_wallets
    BEFORE UPDATE ON public.wallets
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_tasks
    BEFORE UPDATE ON public.tasks
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_rewards
    BEFORE UPDATE ON public.rewards
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- Автосоздание профиля и кошелька при регистрации через Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, display_name)
    VALUES (
        NEW.id,
        COALESCE(NULLIF(trim(NEW.raw_user_meta_data->>'display_name'), ''), 'Пользователь')
    );

    INSERT INTO public.wallets (user_id)
    VALUES (NEW.id);

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================================
-- 5. ROW LEVEL SECURITY (RLS)
-- ============================================================================

ALTER TABLE public.app_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.task_completions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reward_generations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;

-- app_config: только чтение для авторизованных (изменение только через service_role)
CREATE POLICY "Authenticated users can read app_config"
    ON public.app_config FOR SELECT
    TO authenticated
    USING (true);

-- profiles: пользователь читает и обновляет только свой профиль
CREATE POLICY "Users can view own profile"
    ON public.profiles FOR SELECT
    TO authenticated
    USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- wallets: ТОЛЬКО чтение. Любые изменения баланса — строго через RPC
CREATE POLICY "Users can view own wallet"
    ON public.wallets FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

-- tasks: полный CRUD только для своих задач
CREATE POLICY "Users can manage own tasks"
    ON public.tasks FOR ALL
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- task_completions: только чтение с клиента (создание/удаление через RPC)
CREATE POLICY "Users can view own task completions"
    ON public.task_completions FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

-- rewards: полный CRUD только для своих наград
CREATE POLICY "Users can manage own rewards"
    ON public.rewards FOR ALL
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- reward_generations: чтение и создание запросов на генерацию (обновление статуса делает Edge Function)
CREATE POLICY "Users can view own reward generations"
    ON public.reward_generations FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY "Users can create own reward generations"
    ON public.reward_generations FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- transactions: ТОЛЬКО чтение. Запись — строго через RPC
CREATE POLICY "Users can view own transactions"
    ON public.transactions FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

-- ============================================================================
-- 6. STORAGE BUCKET & POLICIES (users/{user_id}/rewards/{reward_id}.webp)
-- ============================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'reward-images',
    'reward-images',
    false,
    5242880, -- 5 MB
    ARRAY['image/webp', 'image/png', 'image/jpeg']
)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Users can read own reward images"
    ON storage.objects FOR SELECT
    TO authenticated
    USING (
        bucket_id = 'reward-images'
        AND (storage.foldername(name))[1] = 'users'
        AND (storage.foldername(name))[2] = auth.uid()::text
    );

-- Загрузку/перезапись файлов выполняет Edge Function через service_role,
-- но при удалении награды пользователь может удалить свой файл:
CREATE POLICY "Users can delete own reward images"
    ON storage.objects FOR DELETE
    TO authenticated
    USING (
        bucket_id = 'reward-images'
        AND (storage.foldername(name))[1] = 'users'
        AND (storage.foldername(name))[2] = auth.uid()::text
    );

-- ============================================================================
-- 7. ATOMIC SERVER-SIDE RPC FUNCTIONS
-- ============================================================================

-- 7.1. Выполнение задачи и начисление монет
CREATE OR REPLACE FUNCTION public.complete_task(
    p_task_id UUID,
    p_occurrence_date DATE,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_task RECORD;
    v_completion_id UUID;
    v_new_balance INTEGER;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    -- Проверка идемпотентности
    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT coins_balance INTO v_new_balance FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object('status', 'already_processed', 'coins_balance', v_new_balance);
    END IF;

    -- Проверяем задачу
    SELECT id, title, reward_coins, is_active, start_date, recurrence_end_date
    INTO v_task
    FROM public.tasks
    WHERE id = p_task_id AND user_id = v_user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Task not found';
    END IF;

    IF p_occurrence_date < v_task.start_date OR (v_task.recurrence_end_date IS NOT NULL AND p_occurrence_date > v_task.recurrence_end_date) THEN
        RAISE EXCEPTION 'Occurrence date is out of task range';
    END IF;

    -- Блокируем кошелёк
    PERFORM 1 FROM public.wallets WHERE user_id = v_user_id FOR UPDATE;

    -- Создаём запись выполнения (уникальный индекс защитит от дубля за ту же дату)
    INSERT INTO public.task_completions (task_id, user_id, occurrence_date, reward_coins)
    VALUES (p_task_id, v_user_id, p_occurrence_date, v_task.reward_coins)
    RETURNING id INTO v_completion_id;

    -- Начисляем монеты
    UPDATE public.wallets
    SET coins_balance = coins_balance + v_task.reward_coins
    WHERE user_id = v_user_id
    RETURNING coins_balance INTO v_new_balance;

    -- Пишем транзакцию
    INSERT INTO public.transactions (user_id, type, currency, amount, description, reference_id, idempotency_key)
    VALUES (v_user_id, 'task_reward', 'coins', v_task.reward_coins, v_task.title, v_completion_id, p_idempotency_key);

    RETURN jsonb_build_object(
        'status', 'completed',
        'completion_id', v_completion_id,
        'reward_coins', v_task.reward_coins,
        'coins_balance', v_new_balance
    );
END;
$$;

-- 7.2. Отмена выполнения задачи с компенсацией монет
CREATE OR REPLACE FUNCTION public.undo_task_completion(
    p_task_id UUID,
    p_occurrence_date DATE,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_completion RECORD;
    v_task_title TEXT;
    v_new_balance INTEGER;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT coins_balance INTO v_new_balance FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object('status', 'already_processed', 'coins_balance', v_new_balance);
    END IF;

    -- Блокируем кошелёк
    SELECT coins_balance INTO v_new_balance
    FROM public.wallets
    WHERE user_id = v_user_id
    FOR UPDATE;

    -- Находим и удаляем выполнение
    DELETE FROM public.task_completions
    WHERE task_id = p_task_id AND user_id = v_user_id AND occurrence_date = p_occurrence_date
    RETURNING id, reward_coins INTO v_completion;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Task completion not found';
    END IF;

    IF v_new_balance < v_completion.reward_coins THEN
        RAISE EXCEPTION 'Insufficient coins to undo task completion';
    END IF;

    SELECT title INTO v_task_title FROM public.tasks WHERE id = p_task_id;

    -- Списываем ранее начисленные монеты
    UPDATE public.wallets
    SET coins_balance = coins_balance - v_completion.reward_coins
    WHERE user_id = v_user_id
    RETURNING coins_balance INTO v_new_balance;

    -- Пишем обратную транзакцию
    INSERT INTO public.transactions (user_id, type, currency, amount, description, reference_id, idempotency_key)
    VALUES (
        v_user_id,
        'task_reward_reversal',
        'coins',
        -v_completion.reward_coins,
        COALESCE(v_task_title, 'Отмена задачи'),
        p_task_id,
        p_idempotency_key
    );

    RETURN jsonb_build_object(
        'status', 'undone',
        'reverted_coins', v_completion.reward_coins,
        'coins_balance', v_new_balance
    );
END;
$$;

-- 7.3. Покупка награды в магазине
CREATE OR REPLACE FUNCTION public.purchase_reward(
    p_reward_id UUID,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_reward RECORD;
    v_new_balance INTEGER;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT coins_balance INTO v_new_balance FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object('status', 'already_processed', 'coins_balance', v_new_balance);
    END IF;

    SELECT id, title, price_coins, is_archived
    INTO v_reward
    FROM public.rewards
    WHERE id = p_reward_id AND user_id = v_user_id;

    IF NOT FOUND OR v_reward.is_archived THEN
        RAISE EXCEPTION 'Reward not available';
    END IF;

    -- Блокируем кошелёк и проверяем баланс
    SELECT coins_balance INTO v_new_balance
    FROM public.wallets
    WHERE user_id = v_user_id
    FOR UPDATE;

    IF v_new_balance < v_reward.price_coins THEN
        RAISE EXCEPTION 'Insufficient coins balance';
    END IF;

    UPDATE public.wallets
    SET coins_balance = coins_balance - v_reward.price_coins
    WHERE user_id = v_user_id
    RETURNING coins_balance INTO v_new_balance;

    INSERT INTO public.transactions (user_id, type, currency, amount, description, reference_id, idempotency_key)
    VALUES (v_user_id, 'reward_purchase', 'coins', -v_reward.price_coins, v_reward.title, v_reward.id, p_idempotency_key);

    RETURN jsonb_build_object(
        'status', 'purchased',
        'spent_coins', v_reward.price_coins,
        'coins_balance', v_new_balance
    );
END;
$$;

-- 7.4. Конвертация монет в условные рубли по серверному курсу
CREATE OR REPLACE FUNCTION public.convert_coins(
    p_coins_amount INTEGER,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_rate INTEGER;
    v_rub_amount NUMERIC(12, 2);
    v_wallet RECORD;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_coins_amount IS NULL OR p_coins_amount <= 0 THEN
        RAISE EXCEPTION 'Coins amount must be greater than zero';
    END IF;

    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT coins_balance, money_balance INTO v_wallet FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object(
            'status', 'already_processed',
            'coins_balance', v_wallet.coins_balance,
            'money_balance', v_wallet.money_balance
        );
    END IF;

    -- Читаем курс строго с сервера
    SELECT (value)::INTEGER INTO v_rate
    FROM public.app_config
    WHERE key = 'coins_per_ruble';

    IF v_rate IS NULL OR v_rate <= 0 THEN
        RAISE EXCEPTION 'Server exchange rate is not configured';
    END IF;

    v_rub_amount := ROUND((p_coins_amount::NUMERIC / v_rate::NUMERIC), 2);
    IF v_rub_amount <= 0 THEN
        RAISE EXCEPTION 'Converted ruble amount is too small';
    END IF;

    -- Блокируем кошелёк
    SELECT coins_balance INTO v_wallet
    FROM public.wallets
    WHERE user_id = v_user_id
    FOR UPDATE;

    IF v_wallet.coins_balance < p_coins_amount THEN
        RAISE EXCEPTION 'Insufficient coins balance';
    END IF;

    UPDATE public.wallets
    SET
        coins_balance = coins_balance - p_coins_amount,
        money_balance = money_balance + v_rub_amount,
        total_converted = total_converted + v_rub_amount
    WHERE user_id = v_user_id
    RETURNING coins_balance, money_balance INTO v_wallet;

    -- Записываем обе стороны конвертации в историю операций
    INSERT INTO public.transactions (user_id, type, currency, amount, description, idempotency_key)
    VALUES
        (v_user_id, 'conversion', 'coins', -p_coins_amount, format('Конвертация в бюджет (%s ₽)', v_rub_amount), p_idempotency_key),
        (v_user_id, 'conversion', 'rub', v_rub_amount, format('Пополнение из монет (-%s монет)', p_coins_amount), NULL);

    RETURN jsonb_build_object(
        'status', 'converted',
        'rate', v_rate,
        'spent_coins', p_coins_amount,
        'credited_rub', v_rub_amount,
        'coins_balance', v_wallet.coins_balance,
        'money_balance', v_wallet.money_balance
    );
END;
$$;

-- 7.5. Добавление расхода (допускает отрицательный денежный баланс по п. 7.3 PRD)
CREATE OR REPLACE FUNCTION public.add_expense(
    p_title TEXT,
    p_amount NUMERIC(12, 2),
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_clean_title TEXT := trim(p_title);
    v_new_money_balance NUMERIC(12, 2);
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF v_clean_title IS NULL OR char_length(v_clean_title) = 0 THEN
        RAISE EXCEPTION 'Expense title is required';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Expense amount must be greater than zero';
    END IF;

    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT money_balance INTO v_new_money_balance FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object('status', 'already_processed', 'money_balance', v_new_money_balance);
    END IF;

    PERFORM 1 FROM public.wallets WHERE user_id = v_user_id FOR UPDATE;

    UPDATE public.wallets
    SET
        money_balance = money_balance - p_amount,
        total_expenses = total_expenses + p_amount
    WHERE user_id = v_user_id
    RETURNING money_balance INTO v_new_money_balance;

    INSERT INTO public.transactions (user_id, type, currency, amount, description, idempotency_key)
    VALUES (v_user_id, 'expense', 'rub', -p_amount, v_clean_title, p_idempotency_key);

    RETURN jsonb_build_object(
        'status', 'recorded',
        'spent_rub', p_amount,
        'money_balance', v_new_money_balance
    );
END;
$$;

-- Выдача прав на вызов RPC авторизованным пользователям
GRANT EXECUTE ON FUNCTION public.complete_task(UUID, DATE, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.undo_task_completion(UUID, DATE, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.purchase_reward(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.convert_coins(INTEGER, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.add_expense(TEXT, NUMERIC, TEXT) TO authenticated;