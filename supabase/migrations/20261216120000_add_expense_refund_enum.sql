-- Новая метка типа транзакции для отмены расхода.
-- Отдельная миграция: ALTER TYPE ... ADD VALUE нельзя использовать в той же
-- транзакции, где создаются зависимые от неё функции.

ALTER TYPE transaction_type ADD VALUE IF NOT EXISTS 'expense_refund';
