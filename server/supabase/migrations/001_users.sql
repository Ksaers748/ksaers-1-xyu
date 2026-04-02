-- =====================================================
-- 001_users.sql - Пользователи и контакты
-- =====================================================

-- Таблица профилей пользователей
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT auth.uid(),
    nickname TEXT NOT NULL,
    username TEXT UNIQUE, -- @username
    email TEXT UNIQUE NOT NULL,
    avatar_url TEXT,
    bio TEXT,
    phone TEXT,
    online_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Индексы для быстрого поиска
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_nickname ON users(nickname);
CREATE INDEX IF NOT EXISTS idx_users_online_at ON users(online_at);

-- Таблица контактов
CREATE TABLE IF NOT EXISTS contacts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    contact_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, contact_user_id)
);

CREATE INDEX IF NOT EXISTS idx_contacts_user_id ON contacts(user_id);
CREATE INDEX IF NOT EXISTS idx_contacts_contact_user_id ON contacts(contact_user_id);

-- Триггер для обновления updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- RLS Policies для users
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Публичные профили видны всем"
    ON users FOR SELECT
    USING (true);

CREATE POLICY "Пользователь может обновлять свой профиль"
    ON users FOR UPDATE
    USING (auth.uid() = id);

-- RLS Policies для contacts
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Пользователь видит свои контакты"
    ON contacts FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Пользователь может добавлять контакты"
    ON contacts FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Пользователь может удалять контакты"
    ON contacts FOR DELETE
    USING (auth.uid() = user_id);
