#!/usr/bin/env node
// Rewarden MCP-сервер: предоставляет ИИ-агенту инструменты CRUD от имени
// юзера-владельца ключа. Ноль зависимостей — чистый Node 18+.
//
// Конфиг (env):
//   REWARDEN_URL        — URL проекта Supabase
//   REWARDEN_AGENT_KEY  — персональный ключ rwagd_... (Настройки → ИИ-агент)
//
// Транспорт: MCP stdio (newline-delimited JSON-RPC 2.0).

import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const URL_BASE = (process.env.REWARDEN_URL ?? '').replace(/\/$/, '');
const ANON_KEY =
  process.env.REWARDEN_PUBLISHABLE_KEY ?? 'sb_publishable_WodKs_5_2sxMfKHhA303Kg_RQ4OOjVI';
const AGENT_KEY = process.env.REWARDEN_AGENT_KEY ?? '';
// JWT-заголовок для вызова Edge Functions: шлюз verify_jwt принимает
// любой валидный JWT проекта, включая legacy anon-ключ.
const PROJECT_JWT =
  process.env.REWARDEN_PROJECT_JWT ??
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im16amhhYW56c2lqb3dzZWlsb29jIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTczNTk5MjYsImV4cCI6MjExMjkzNTkyNn0.el1lhFhUdLvEScSLwTOD_RcMDw4Yq2lfNGM3iNJSrdQ';

if (!URL_BASE || !AGENT_KEY) {
  console.error(
    'Rewarden MCP: set REWARDEN_URL and REWARDEN_AGENT_KEY env vars',
  );
  process.exit(1);
}

// ---------------------------------------------------------------------------
// HTTP-хелперы и сессия
// ---------------------------------------------------------------------------

let session = null; // { access_token, expires_at, refresh_token }
const CACHE_FILE = join(
  homedir(),
  '.rewarden-mcp-session-' +
    (process.env.REWARDEN_AGENT_KEY ?? '').slice(-8) +
    '.json',
);

async function api(path, { method = 'GET', body = null, token = null, prefer = null } = {}) {
  const headers = { 'Content-Type': 'application/json', apikey: ANON_KEY };
  if (token) headers.Authorization = `Bearer ${token}`;
  if (prefer) headers.Prefer = prefer;
  const response = await fetch(URL_BASE + path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await response.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = { raw: text };
  }
  if (!response.ok) {
    const message =
      json?.error?.message ?? json?.message ?? json?.error ?? text.slice(0, 300);
    throw new Error(`HTTP ${response.status}: ${message}`);
  }
  return json;
}

function cacheValid(session) {
  return (
    session &&
    session.access_token &&
    typeof session.expires_at === 'number' &&
    session.expires_at - 60 > Math.floor(Date.now() / 1000)
  );
}

async function getSession() {
  if (cacheValid(session)) {
    return session.access_token;
  }
  if (existsSync(CACHE_FILE)) {
    try {
      session = JSON.parse(readFileSync(CACHE_FILE, 'utf-8'));
    } catch {
      session = null;
    }
  }
  if (!cacheValid(session)) {
    // Обмен ключа агента на email+password через agent-auth
    const exchange = await fetch(URL_BASE + '/functions/v1/agent-auth', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ agent_key: AGENT_KEY }),
    });
    const credentials = await exchange.json();
    if (!exchange.ok) {
      throw new Error(
        credentials?.error ??
          'agent-auth failed — проверь ключ агента в настройках Rewarden',
      );
    }

    // Стандартный password grant — та же сессия, что у приложения
    const grant = await fetch(URL_BASE + '/auth/v1/token?grant_type=password', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', apikey: ANON_KEY },
      body: JSON.stringify({
        email: credentials.email,
        password: credentials.password,
      }),
    });
    const grantData = await grant.json();
    if (!grant.ok || !grantData.access_token) {
      throw new Error(
        grantData?.error_description ?? grantData?.msg ?? 'password grant failed',
      );
    }
    session = {
      access_token: grantData.access_token,
      refresh_token: grantData.refresh_token,
      expires_at: Math.floor(Date.now() / 1000) + (grantData.expires_in ?? 3600),
    };
    writeFileSync(CACHE_FILE, JSON.stringify(session));
  }
  return session.access_token;
}

async function authed(path, options = {}) {
  const token = await getSession();
  return api(path, { ...options, token });
}

const isoDate = (d) => d.toISOString().slice(0, 10);

// ---------------------------------------------------------------------------
// Инструменты
// ---------------------------------------------------------------------------

async function toolTodayTasks() {
  const today = new Date();
  const tasks = await authed('/rest/v1/tasks?select=*&is_active=eq.true');
  const completions = await authed(
    `/rest/v1/task_completions?select=task_id&occurrence_date=eq.${isoDate(today)}`,
  );
  const done = new Set(completions.map((c) => c.task_id));
  const sameDay = (d) =>
    d.year === today.getFullYear() && d.month === today.getMonth() + 1 && d.day === today.getDate();
  return tasks
    .filter((t) => {
      if (new Date(t.start_date) > today) return false;
      if (t.recurrence_end_date && new Date(t.recurrence_end_date) < today) return false;
      switch (t.recurrence_type) {
        case 'none':
          return sameDay(new Date(t.start_date));
        case 'daily':
          return true;
        case 'weekly':
          return (t.recurrence_days ?? []).includes(
            today.getDay() === 0 ? 7 : today.getDay(),
          );
        case 'monthly':
          return new Date(t.start_date).getDate() === today.getDate();
        default:
          return false;
      }
    })
    .map((t) => ({
      id: t.id,
      title: t.title,
      category: t.category,
      reward_coins: t.reward_coins,
      is_done: done.has(t.id),
    }));
}

const TOOLS = [
  {
    name: 'today_tasks',
    description:
      'Список задач юзера на сегодня с признаком выполнения (развёрнутое расписание повторов).',
    inputSchema: { type: 'object', properties: {} },
    run: toolTodayTasks,
  },
  {
    name: 'create_task',
    description:
      'Создать задачу. Обязательны title и reward_coins (>= 1); category: study|work|sport|other; date: YYYY-MM-DD; recurrence: none|daily|weekly|monthly (weekly требует weekdays: массив ISO 1..7).',
    inputSchema: {
      type: 'object',
      required: ['title', 'reward_coins'],
      properties: {
        title: { type: 'string' },
        description: { type: 'string' },
        category: { type: 'string', enum: ['study', 'work', 'sport', 'other'] },
        reward_coins: { type: 'integer', minimum: 1 },
        date: { type: 'string', description: 'YYYY-MM-DD, по умолчанию сегодня' },
        recurrence: { type: 'string', enum: ['none', 'daily', 'weekly', 'monthly'] },
        weekdays: { type: 'array', items: { type: 'integer' } },
        recurrence_end_date: { type: 'string' },
      },
    },
    async run(args) {
      const today = new Date();
      const date = args.date ? new Date(args.date + 'T12:00:00') : today;
      const row = {
        user_id: (await api('/auth/v1/user', { token: await getSession() })).id,
        title: args.title,
        category: args.category ?? 'other',
        reward_coins: args.reward_coins,
        start_date: isoDate(date),
        recurrence_type: args.recurrence ?? 'none',
        recurrence_days: args.recurrence === 'weekly' ? (args.weekdays ?? []) : [],
        recurrence_end_date: args.recurrence_end_date ?? null,
      };
      if (args.description) row.description = args.description;
      const created = await authed('/rest/v1/tasks', {
        method: 'POST',
        body: row,
        prefer: 'return=representation',
      });
      return created;
    },
  },
  {
    name: 'delete_task',
    description:
      'Удалить задачу (архивирование, история выполнений сохраняется). Укажи id из today_tasks или search по названию через аргумент title.',
    inputSchema: {
      type: 'object',
      properties: { id: { type: 'string' }, title: { type: 'string' } },
    },
    async run(args) {
      let id = args.id;
      if (!id && args.title) {
        const rows = await authed(
          `/rest/v1/tasks?select=id,title&is_active=eq.true&title=ilike.*${encodeURIComponent(args.title)}*`,
        );
        if (rows.length !== 1) {
          return { error: `Найдено ${rows.length} задач — уточни или передай id` };
        }
        id = rows[0].id;
      }
      if (!id) throw new Error('Нужен id или title');
      await authed(`/rest/v1/tasks?id=eq.${id}`, {
        method: 'PATCH',
        body: { is_active: false },
      });
      return { deleted: id };
    },
  },
  {
    name: 'complete_task',
    description:
      'Выполнить задачу за сегодня — начислит монеты через серверный RPC (идемпотентно). Вернёт новый баланс.',
    inputSchema: {
      type: 'object',
      required: ['id'],
      properties: { id: { type: 'string' } },
    },
    async run({ id }) {
      const result = await authed('/rest/v1/rpc/complete_task', {
        method: 'POST',
        body: {
          p_task_id: id,
          p_occurrence_date: isoDate(new Date()),
          p_idempotency_key: crypto.randomUUID(),
        },
      });
      return result;
    },
  },
  {
    name: 'undo_task',
    description:
      'Отменить выполнение задачи за сегодня — вернёт монеты через серверный RPC.',
    inputSchema: {
      type: 'object',
      required: ['id'],
      properties: { id: { type: 'string' } },
    },
    async run({ id }) {
      const result = await authed('/rest/v1/rpc/undo_task_completion', {
        method: 'POST',
        body: {
          p_task_id: id,
          p_occurrence_date: isoDate(new Date()),
          p_idempotency_key: crypto.randomUUID(),
        },
      });
      return result;
    },
  },
  {
    name: 'list_rewards',
    description: 'Список активных наград юзера в магазине.',
    inputSchema: { type: 'object', properties: {} },
    async run() {
      const rows = await authed(
        '/rest/v1/rewards?select=id,title,category,price_coins,generation_status&is_archived=eq.false',
      );
      return rows;
    },
  },
  {
    name: 'create_reward',
    description:
      'Создать награду в магазине. required: title, price_coins. category: drinks|entertainment|shopping|other.',
    inputSchema: {
      type: 'object',
      required: ['title', 'price_coins'],
      properties: {
        title: { type: 'string' },
        description: { type: 'string' },
        category: {
          type: 'string',
          enum: ['drinks', 'entertainment', 'shopping', 'other'],
        },
        price_coins: { type: 'integer', minimum: 1 },
      },
    },
    async run(args) {
      const token = await getSession();
      const me = await api('/auth/v1/user', { token });
      const created = await authed('/rest/v1/rewards', {
        method: 'POST',
        body: {
          user_id: me.id,
          title: args.title,
          description: args.description ?? null,
          category: args.category ?? 'other',
          price_coins: args.price_coins,
        },
        prefer: 'return=representation',
      });
      return created;
    },
  },
  {
    name: 'delete_reward',
    description:
      'Удалить награду (архивирование + очистка картинки). История покупок сохраняется.',
    inputSchema: {
      type: 'object',
      properties: { id: { type: 'string' }, title: { type: 'string' } },
    },
    async run(args) {
      let id = args.id;
      if (!id && args.title) {
        const rows = await authed(
          `/rest/v1/rewards?select=id,title&is_archived=eq.false&title=ilike.*${encodeURIComponent(args.title)}*`,
        );
        if (rows.length !== 1) {
          return { error: `Найдено ${rows.length} наград — уточни или передай id` };
        }
        id = rows[0].id;
      }
      if (!id) throw new Error('Нужен id или title');
      await authed(`/rest/v1/rewards?id=eq.${id}`, {
        method: 'PATCH',
        body: { is_archived: true },
      });
      return { deleted: id };
    },
  },
  {
    name: 'generate_reward_image',
    description:
      'Запустить AI-генерацию картинки награды (тот же пайплайн, что и в приложении). Возвращает путь картинки; занимает до минуты.',
    inputSchema: {
      type: 'object',
      required: ['id'],
      properties: { id: { type: 'string' } },
    },
    async run({ id }) {
      const token = await getSession();
      const response = await fetch(URL_BASE + '/functions/v1/generate-reward-image', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ reward_id: id }),
      });
      const payload = await response.json();
      if (!response.ok) throw new Error(payload?.error ?? `HTTP ${response.status}`);
      return payload;
    },
  },
  {
    name: 'get_wallet',
    description:
      'Кошелёк юзера: баланс монет, денежный баланс, суммарно конвертировано и потрачено.',
    inputSchema: { type: 'object', properties: {} },
    async run() {
      const rows = await authed('/rest/v1/wallets?select=*');
      return rows[0];
    },
  },
  {
    name: 'get_operations',
    description: 'Последние операции (задачи, покупки, конвертации, расходы).',
    inputSchema: {
      type: 'object',
      properties: { limit: { type: 'integer', default: 20 } },
    },
    async run({ limit = 20 } = {}) {
      return authed(
        `/rest/v1/transactions?select=type,currency,amount,description,created_at&order=created_at.desc&limit=${Math.min(limit, 100)}`,
      );
    },
  },
  {
    name: 'convert_coins',
    description: 'Обменять монеты на рублевый бюджет по серверному курсу через RPC.',
    inputSchema: {
      type: 'object',
      required: ['coins'],
      properties: { coins: { type: 'integer', minimum: 1 } },
    },
    async run({ coins }) {
      return authed('/rest/v1/rpc/convert_coins', {
        method: 'POST',
        body: { p_coins_amount: coins, p_idempotency_key: crypto.randomUUID() },
      });
    },
  },
  {
    name: 'add_expense',
    description: 'Записать расход в рублях (допускает уход баланса в минус).',
    inputSchema: {
      type: 'object',
      required: ['title', 'amount'],
      properties: {
        title: { type: 'string' },
        amount: { type: 'number' },
      },
    },
    async run({ title, amount }) {
      return authed('/rest/v1/rpc/add_expense', {
        method: 'POST',
        body: {
          p_title: title,
          p_amount: amount,
          p_idempotency_key: crypto.randomUUID(),
        },
      });
    },
  },
  {
    name: 'get_streak',
    description: 'Серия активных дней и рекорд.',
    inputSchema: { type: 'object', properties: {} },
    async run() {
      return authed('/rest/v1/rpc/get_user_streak', { method: 'POST', body: {} });
    },
  },
  {
    name: 'get_stats',
    description:
      'Статистика за период: выполнено, заработано/потрачено монет, график по дням, категории. days: 7 или 30.',
    inputSchema: {
      type: 'object',
      properties: { days: { type: 'integer', enum: [7, 30] } },
    },
    async run({ days = 7 } = {}) {
      const completions = await authed(
        `/rest/v1/task_completions?select=occurrence_date,tasks(category)&occurrence_date=gte.${isoDate(new Date(Date.now() - (days - 1) * 864e5))}`,
      );
      const transactions = await authed('/rest/v1/transactions?select=type,currency,amount');
      let earned = 0;
      let spent = 0;
      for (const t of transactions) {
        if (t.currency !== 'coins') continue;
        if (t.type === 'task_reward' || t.type === 'task_reward_reversal') earned += t.amount;
        else if (t.type === 'reward_purchase' || t.type === 'conversion') spent -= t.amount;
      }
      const perDay = {};
      const byCategory = {};
      for (const c of completions) {
        perDay[c.occurrence_date] = (perDay[c.occurrence_date] ?? 0) + 1;
        const cat = c.tasks?.category ?? 'other';
        byCategory[cat] = (byCategory[cat] ?? 0) + 1;
      }
      return {
        days,
        total_completed_in_period: completions.length,
        earned_coins: earned,
        spent_coins: spent,
        per_day: perDay,
        by_category: byCategory,
      };
    },
  },
];

// ---------------------------------------------------------------------------
// MCP stdio-протокол (JSON-RPC 2.0, newline-delimited)
// ---------------------------------------------------------------------------

const SERVER_INFO = { name: 'rewarden', version: '1.0.0' };

function respond(id, result) {
  process.stdout.write(JSON.stringify({ jsonrpc: '2.0', id, result }) + '\n');
}

function respondError(id, code, message) {
  process.stdout.write(
    JSON.stringify({ jsonrpc: '2.0', id, error: { code, message } }) + '\n',
  );
}

let buffer = '';
process.stdin.setEncoding('utf-8');
process.stdin.on('data', (chunk) => {
  buffer += chunk;
  let index;
  while ((index = buffer.indexOf('\n')) >= 0) {
    const line = buffer.slice(0, index).trim();
    buffer = buffer.slice(index + 1);
    if (!line) continue;
    handleMessage(line).catch((error) =>
      console.error('handle error:', error?.message ?? error),
    );
  }
});
process.stdin.on('end', () => process.exit(0));

async function handleMessage(line) {
  let message;
  try {
    message = JSON.parse(line);
  } catch {
    return;
  }
  const { id, method, params } = message;

  try {
    switch (method) {
      case 'initialize':
        respond(id, {
          protocolVersion: params?.protocolVersion ?? '2024-11-05',
          capabilities: { tools: {} },
          serverInfo: SERVER_INFO,
        });
        break;
      case 'notifications/initialized':
        break;
      case 'ping':
        respond(id, {});
        break;
      case 'tools/list':
        respond(id, {
          tools: TOOLS.map(({ name, description, inputSchema }) => ({
            name,
            description,
            inputSchema,
          })),
        });
        break;
      case 'tools/call': {
        const tool = TOOLS.find((t) => t.name === params?.name);
        if (!tool) {
          respondError(id, -32602, `Unknown tool: ${params?.name}`);
          break;
        }
        try {
          const result = await tool.run(params?.arguments ?? {});
          respond(id, {
            content: [
              { type: 'text', text: JSON.stringify(result, null, 2) },
            ],
          });
        } catch (error) {
          respond(id, {
            content: [
              {
                type: 'text',
                text: `Ошибка: ${error?.message ?? String(error)}`,
              },
            ],
            isError: true,
          });
        }
        break;
      }
      default:
        if (id !== undefined) {
          respondError(id, -32601, `Method not found: ${method}`);
        }
    }
  } catch (error) {
    if (id !== undefined) {
      respondError(id, -32603, error?.message ?? String(error));
    }
  }
}
