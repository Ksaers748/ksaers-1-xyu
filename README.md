# Чат Сфера — Мессенджер нового поколения

Современный мессенджер с плавными анимациями, звонками WebRTC, группами и каналами.

## 📱 Архитектура проекта

```
chat-sphere/
├── mobile/          ← Flutter-приложение (Android)
└── server/          ← Vercel serverless API + Supabase
```

## 🚀 Быстрый старт

### Шаг 1: Создайте проект на Supabase

1. Перейдите на [supabase.com](https://supabase.com)
2. Создайте новый проект
3. Получите credentials:
   - **Project URL**: `https://xxx.supabase.co`
   - **Anon Key**: `eyJ...`
   - **Service Role Key**: `eyJ...`

### Шаг 2: Настройте сервер (Vercel)

```bash
cd server

# Установите зависимости
npm install

# Скопируйте .env.example в .env.local
cp .env.example .env.local

# Отредактируйте .env.local, вставьте ваши Supabase credentials
```

### Шаг 3: Задеплойте на Vercel

```bash
# Установите Vercel CLI
npm i -g vercel

# Задеплойте
vercel --prod
```

Получите URL вашего деплоя (например: `https://chat-sphere.vercel.app`)

### Шаг 4: Инициализируйте базу данных

Вызовите endpoint для автоматического создания всех таблиц:

```bash
curl -X POST https://YOUR-VERCEL-URL.vercel.app/api/setup
```

Это создаст:
- Все таблицы БД
- RLS-политики безопасности
- Триггеры и функции
- Индексы для оптимизации

### Шаг 5: Настройте мобильное приложение

```bash
cd ../mobile

# Откройте lib/core/constants/api_constants.dart
# Вставьте ваш Vercel URL и Supabase credentials

# Установите зависимости
flutter pub get

# Соберите APK
flutter build apk --release
```

## 📁 Структура сервера

```
server/
├── api/                    # Serverless функции
│   ├── setup.ts           # Автонастройка БД
│   ├── auth/              # Регистрация, вход, выход
│   ├── chats/             # Чаты и сообщения
│   ├── calls/             # Звонки и WebRTC
│   └── ...
├── supabase/migrations/   # SQL миграции
│   ├── 001_users.sql
│   ├── 002_chats.sql
│   ├── 003_messages.sql
│   └── ...
└── lib/                   # Общие утилиты
```

## 🔑 Основные возможности

- ✨ **Плавные анимации** — всё анимировано (150–400 мс)
- 💬 **Личные чаты** — текст, медиа, реакции, форматирование
- 👥 **Группы** — роли, голосовые каналы (как Discord)
- 📢 **Каналы** — broadcast с подписчиками
- 📞 **Звонки WebRTC** — аудио/видео напрямую между устройствами
- 🌙 **Тёмная тема** — минимализм с белым свечением
- 🎨 **Персонализация** — настройка цветов, фонов, пузырей

## 🛠 Технологический стек

### Mobile (Flutter)
- Riverpod — state management
- GoRouter — навигация
- flutter_webrtc — звонки
- Supabase Realtime — мгновенные сообщения

### Server (Vercel)
- TypeScript + Node.js
- Supabase SDK
- Zod — валидация

### Infrastructure
- **Supabase** — PostgreSQL, Auth, Realtime, Storage
- **Vercel** — serverless API
- **Metered.ca** — TURN-сервер для звонков
- **Firebase** — push-уведомления

## 🔐 Безопасность

- RLS (Row Level Security) на всех таблицах
- JWT аутентификация через Supabase Auth
- WebRTC P2P шифрование для звонков
- Secure storage для токенов

## 📄 Лицензия

MIT

---

**Чат Сфера** — мессенджер, где каждая деталь имеет значение.
