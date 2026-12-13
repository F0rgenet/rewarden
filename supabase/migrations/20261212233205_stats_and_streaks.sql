-- ============================================================================
-- 1. РАСЧЁТ ТЕКУЩЕЙ СЕРИИ И РЕКОРДА ДНЕЙ (раздел 8 PRD)
-- ============================================================================
CREATE OR REPLACE FUNCTION public.get_user_streak()
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_tz TEXT;
    v_today DATE;
    v_current_streak INTEGER := 0;
    v_longest_streak INTEGER := 0;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    SELECT timezone INTO v_tz FROM public.profiles WHERE id = v_user_id;
    v_today := (NOW() AT TIME ZONE COALESCE(v_tz, 'Europe/Moscow'))::DATE;

    WITH active_days AS (
        -- Уникальные даты, когда выполнена хотя бы одна задача
        SELECT DISTINCT occurrence_date AS day
        FROM public.task_completions
        WHERE user_id = v_user_id
          AND occurrence_date <= v_today
    ),
    islands AS (
        -- Метод Gaps & Islands: разница между датой и порядковым номером даёт константу для непрерывной серии
        SELECT
            day,
            day - (ROW_NUMBER() OVER (ORDER BY day))::INTEGER AS grp
        FROM active_days
    ),
    streaks AS (
        SELECT
            COUNT(*)::INTEGER AS streak_len,
            MAX(day) AS last_day
        FROM islands
        GROUP BY grp
    )
    SELECT
        COALESCE(MAX(streak_len), 0),
        -- Текущая серия активна, если последняя задача выполнена сегодня или вчера
        COALESCE(MAX(streak_len) FILTER (WHERE last_day >= v_today - 1), 0)
    INTO v_longest_streak, v_current_streak
    FROM streaks;

    RETURN jsonb_build_object(
        'current_streak', v_current_streak,
        'longest_streak', v_longest_streak,
        'today', v_today
    );
END;
$$;

-- ============================================================================
-- 2. СТАТИСТИКА ЗА ПЕРИОД (раздел 9 PRD: 7 или 30 дней + общие показатели)
-- ============================================================================
CREATE OR REPLACE FUNCTION public.get_user_statistics(
    p_days INTEGER DEFAULT 7
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_tz TEXT;
    v_today DATE;
    v_start_date DATE;
    v_total_completed INTEGER;
    v_earned_coins INTEGER;
    v_spent_coins INTEGER;
    v_daily_chart JSONB;
    v_by_category JSONB;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Not authenticated';
    END IF;

    SELECT timezone INTO v_tz FROM public.profiles WHERE id = v_user_id;
    v_today := (NOW() AT TIME ZONE COALESCE(v_tz, 'Europe/Moscow'))::DATE;
    v_start_date := v_today - (GREATEST(p_days, 1) - 1);

    -- Всего выполнено задач за всё время
    SELECT COUNT(*)::INTEGER INTO v_total_completed
    FROM public.task_completions
    WHERE user_id = v_user_id;

    -- Заработано и потрачено монет за всё время (с учётом отмен задач)
    SELECT
        COALESCE(SUM(amount) FILTER (WHERE currency = 'coins' AND type IN ('task_reward', 'task_reward_reversal')), 0)::INTEGER,
        COALESCE(ABS(SUM(amount) FILTER (WHERE currency = 'coins' AND type IN ('reward_purchase', 'conversion'))), 0)::INTEGER
    INTO v_earned_coins, v_spent_coins
    FROM public.transactions
    WHERE user_id = v_user_id;

    -- График по дням (заполняет нулями дни без выполнений)
    SELECT jsonb_agg(
        jsonb_build_object(
            'date', d.day,
            'count', COALESCE(c.cnt, 0)
        ) ORDER BY d.day
    )
    INTO v_daily_chart
    FROM generate_series(v_start_date, v_today, '1 day'::INTERVAL) AS d(day)
    LEFT JOIN (
        SELECT occurrence_date, COUNT(*)::INTEGER AS cnt
        FROM public.task_completions
        WHERE user_id = v_user_id
          AND occurrence_date BETWEEN v_start_date AND v_today
        GROUP BY occurrence_date
    ) c ON c.occurrence_date = d.day::DATE;

    -- Распределение выполненных задач по категориям
    SELECT COALESCE(jsonb_agg(
        jsonb_build_object(
            'category', t.category,
            'count', COUNT(tc.id)::INTEGER
        )
    ), '[]'::jsonb)
    INTO v_by_category
    FROM public.task_completions tc
    JOIN public.tasks t ON t.id = tc.task_id
    WHERE tc.user_id = v_user_id
    GROUP BY t.category;

    RETURN jsonb_build_object(
        'total_completed', v_total_completed,
        'earned_coins', v_earned_coins,
        'spent_coins', v_spent_coins,
        'daily_chart', COALESCE(v_daily_chart, '[]'::jsonb),
        'by_category', v_by_category
    );
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_user_streak() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_user_statistics(INTEGER) TO authenticated;