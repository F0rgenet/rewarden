-- ============================================================================
-- 1. ОТМЕНА РАСХОДА: возврат суммы в денежный баланс (только для расходов)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.cancel_expense(
    p_transaction_id UUID,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_original public.transactions;
    v_new_money_balance NUMERIC(12, 2);
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT money_balance INTO v_new_money_balance
        FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object('status', 'already_processed', 'money_balance', v_new_money_balance);
    END IF;

    SELECT * INTO v_original
    FROM public.transactions
    WHERE id = p_transaction_id AND user_id = v_user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Transaction not found';
    END IF;

    -- Отменять можно только расход; остальные операции неизменяемы
    IF v_original.type <> 'expense' OR v_original.amount >= 0 THEN
        RAISE EXCEPTION 'Only expenses can be cancelled';
    END IF;

    PERFORM 1 FROM public.wallets WHERE user_id = v_user_id FOR UPDATE;

    UPDATE public.wallets
    SET
        money_balance = money_balance - v_original.amount, -- amount < 0, значит прибавляем
        total_expenses = GREATEST(total_expenses + v_original.amount, 0)
    WHERE user_id = v_user_id
    RETURNING money_balance INTO v_new_money_balance;

    INSERT INTO public.transactions (
        user_id, type, currency, amount, description, reference_id, idempotency_key
    )
    VALUES (
        v_user_id,
        'expense_refund',
        'rub',
        -v_original.amount,
        'Отмена: ' || v_original.description,
        v_original.id,
        p_idempotency_key
    );

    RETURN jsonb_build_object(
        'status', 'cancelled',
        'refunded_rub', -v_original.amount,
        'money_balance', v_new_money_balance
    );
END;
$$;

-- ============================================================================
-- 2. ОБРАТНАЯ КОНВЕРТАЦИЯ: рубли -> монеты по серверному курсу.
--    Конвертировать можно только положительный денежный баланс:
--    отрицательный баланс (п. 7.3 PRD) обмену не подлежит.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.convert_rubles(
    p_rub_amount NUMERIC(12, 2),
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
    v_coins_amount INTEGER;
    v_wallet RECORD;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    IF p_rub_amount IS NULL OR p_rub_amount <= 0 THEN
        RAISE EXCEPTION 'Rub amount must be greater than zero';
    END IF;

    IF p_idempotency_key IS NOT NULL AND EXISTS (
        SELECT 1 FROM public.transactions
        WHERE user_id = v_user_id AND idempotency_key = p_idempotency_key
    ) THEN
        SELECT coins_balance, money_balance INTO v_wallet
        FROM public.wallets WHERE user_id = v_user_id;
        RETURN jsonb_build_object(
            'status', 'already_processed',
            'coins_balance', v_wallet.coins_balance,
            'money_balance', v_wallet.money_balance
        );
    END IF;

    SELECT (value)::INTEGER INTO v_rate
    FROM public.app_config
    WHERE key = 'coins_per_ruble';

    IF v_rate IS NULL OR v_rate <= 0 THEN
        RAISE EXCEPTION 'Server exchange rate is not configured';
    END IF;

    v_coins_amount := FLOOR(p_rub_amount * v_rate)::INTEGER;
    IF v_coins_amount < 1 THEN
        RAISE EXCEPTION 'Rub amount is too small to convert';
    END IF;

    PERFORM 1 FROM public.wallets WHERE user_id = v_user_id FOR UPDATE;

    SELECT coins_balance, money_balance INTO v_wallet
    FROM public.wallets
    WHERE user_id = v_user_id;

    -- Отрицательный (и нулевой) денежный баланс конвертации не подлежит
    IF v_wallet.money_balance < p_rub_amount THEN
        RAISE EXCEPTION 'Insufficient money balance';
    END IF;

    UPDATE public.wallets
    SET
        money_balance = money_balance - p_rub_amount,
        coins_balance = coins_balance + v_coins_amount,
        total_converted = GREATEST(total_converted - p_rub_amount, 0)
    WHERE user_id = v_user_id
    RETURNING coins_balance, money_balance INTO v_wallet;

    INSERT INTO public.transactions (user_id, type, currency, amount, description, idempotency_key)
    VALUES
        (v_user_id, 'conversion', 'rub', -p_rub_amount, format('Обратная конвертация (%s монет)', v_coins_amount), NULL),
        (v_user_id, 'conversion', 'coins', v_coins_amount, format('Возврат в монеты (-%s ₽)', p_rub_amount), NULL);

    RETURN jsonb_build_object(
        'status', 'converted',
        'rate', v_rate,
        'spent_rub', p_rub_amount,
        'credited_coins', v_coins_amount,
        'coins_balance', v_wallet.coins_balance,
        'money_balance', v_wallet.money_balance
    );
END;
$$;

GRANT EXECUTE ON FUNCTION public.cancel_expense(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.convert_rubles(NUMERIC(12, 2), TEXT) TO authenticated;
