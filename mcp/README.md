# rewarden-mcp

MCP-сервер для ИИ-ассистентов (Claude Desktop, ZCode, Cursor): даёт агенту
инструменты управления аккаунтом Rewarden — задачи, награды, кошелёк,
статистика, AI-генерация картинок наград. Агент действует **от твоего имени**:
та же экономика, тот же пайплайн, RLS изолирует данные.

Запускается ассистентом как дочерний процесс на твоей машине. Ноль зависимостей
(чистый Node 18+).

## Получение ключа

В приложении Rewarden: **Настройки → ИИ-агент → Создать ключ агента**.
Ключ вида `rwagd_...` показывается один раз, там же — готовый конфиг.

## Подключение

### Вариант 1: через npm (после публикации пакета)

```json
{
  "mcpServers": {
    "rewarden": {
      "command": "npx",
      "args": ["-y", "rewarden-mcp@latest"],
      "env": {
        "REWARDEN_URL": "https://mzjhaanzsijowseilooc.supabase.co",
        "REWARDEN_AGENT_KEY": "rwagd_твой_ключ"
      }
    }
  }
}
```

### Вариант 2: через GitHub (пока пакет не опубликован в npm)

```json
{
  "mcpServers": {
    "rewarden": {
      "command": "npx",
      "args": ["-y", "github:F0rgenet/rewarden-mcp"],
      "env": {
        "REWARDEN_URL": "https://mzjhaanzsijowseilooc.supabase.co",
        "REWARDEN_AGENT_KEY": "rwagd_твой_ключ"
      }
    }
  }
}
```

## Инструменты

| Инструмент | Что делает |
|---|---|
| `today_tasks` | Задачи на сегодня с признаком выполнения |
| `create_task` | Создать задачу (название, награда, категория, дата, повтор) |
| `delete_task` | Удалить задачу (по id или точному названию) |
| `complete_task` / `undo_task` | Выполнить / отменить за сегодня (RPC, идемпотентно) |
| `list_rewards` / `create_reward` / `delete_reward` | Награды магазина |
| `generate_reward_image` | AI-генерация картинки награды (тот же пайплайн) |
| `get_wallet` / `convert_coins` / `add_expense` | Кошелёк и операции |
| `get_operations` | История операций |
| `get_streak` / `get_stats` | Серия дней и статистика за 7/30 дней |

## Переменные окружения

- `REWARDEN_URL` — URL проекта Supabase
- `REWARDEN_AGENT_KEY` — персональный ключ `rwagd_...`
- `REWARDEN_PUBLISHABLE_KEY` — опционально, публикуемый ключ проекта
