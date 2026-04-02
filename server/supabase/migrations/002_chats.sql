-- =====================================================
-- 002_chats.sql - Чаты и участники
-- =====================================================

-- Таблица чатов
CREATE TABLE IF NOT EXISTS chats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type TEXT NOT NULL CHECK (type IN ('personal', 'group', 'channel')),
    name TEXT, -- Для групп и каналов
    description TEXT, -- Для групп и каналов
    avatar_url TEXT, -- Для групп и каналов
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_chats_type ON chats(type);
CREATE INDEX IF NOT EXISTS idx_chats_created_by ON chats(created_by);

-- Участники чата
CREATE TABLE IF NOT EXISTS chat_participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role TEXT DEFAULT 'member' CHECK (role IN ('owner', 'admin', 'member', 'subscriber')),
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(chat_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_chat_participants_chat_id ON chat_participants(chat_id);
CREATE INDEX IF NOT EXISTS idx_chat_participants_user_id ON chat_participants(user_id);

-- Настройки чата (персонализация)
CREATE TABLE IF NOT EXISTS chat_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    background_url TEXT, -- Фон чата
    outgoing_bubble_color TEXT, -- Цвет исходящих пузырей
    incoming_bubble_color TEXT, -- Цвет входящих пузырей
    text_color TEXT, -- Цвет текста
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(chat_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_chat_settings_chat_id ON chat_settings(chat_id);
CREATE INDEX IF NOT EXISTS idx_chat_settings_user_id ON chat_settings(user_id);

-- RLS Policies
ALTER TABLE chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_settings ENABLE ROW LEVEL SECURITY;

-- Chats: видят только участники
CREATE POLICY "Участники видят чат"
    ON chats FOR SELECT
    USING (
        id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

-- Chat participants: видят только свои участия
CREATE POLICY "Пользователь видит свои участия в чатах"
    ON chat_participants FOR SELECT
    USING (user_id = auth.uid());

CREATE POLICY "Добавление участников"
    ON chat_participants FOR INSERT
    WITH CHECK (true);

CREATE POLICY "Удаление участников"
    ON chat_participants FOR DELETE
    USING (user_id = auth.uid());

-- Chat settings: пользователь видит свои настройки
CREATE POLICY "Пользователь видит свои настройки чата"
    ON chat_settings FOR SELECT
    USING (user_id = auth.uid());

CREATE POLICY "Пользователь может создавать свои настройки"
    ON chat_settings FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Пользователь может обновлять свои настройки"
    ON chat_settings FOR UPDATE
    USING (user_id = auth.uid());

CREATE POLICY "Пользователь может удалять свои настройки"
    ON chat_settings FOR DELETE
    USING (user_id = auth.uid());
