-- =====================================================
-- 005_channels.sql - Каналы (broadcast)
-- =====================================================

-- Расширение для channels (используем chats с type='channel')
CREATE TABLE IF NOT EXISTS channels (
    id UUID PRIMARY KEY REFERENCES chats(id) ON DELETE CASCADE,
    subscriber_limit INTEGER DEFAULT 1000,
    is_public BOOLEAN DEFAULT FALSE,
    invite_link TEXT UNIQUE,
    show_author BOOLEAN DEFAULT TRUE, -- Показывать автора публикации
    comments_enabled BOOLEAN DEFAULT TRUE, -- Комментарии включены
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Подписчики канала
CREATE TABLE IF NOT EXISTS channel_subscribers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    channel_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    subscribed_at TIMESTAMPTZ DEFAULT NOW(),
    can_post BOOLEAN DEFAULT FALSE, -- Может публиковать
    UNIQUE(channel_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_channel_subscribers_channel_id ON channel_subscribers(channel_id);
CREATE INDEX IF NOT EXISTS idx_channel_subscribers_user_id ON channel_subscribers(user_id);

-- Публикации в канале (расширение messages)
CREATE TABLE IF NOT EXISTS channel_posts (
    id UUID PRIMARY KEY REFERENCES messages(id) ON DELETE CASCADE,
    channel_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    views_count INTEGER DEFAULT 0,
    forwards_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_channel_posts_channel_id ON channel_posts(channel_id);

-- Роли в канале
CREATE TABLE IF NOT EXISTS channel_roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    channel_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    color TEXT,
    permissions JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(channel_id, name)
);

CREATE INDEX IF NOT EXISTS idx_channel_roles_channel_id ON channel_roles(channel_id);

-- RLS Policies
ALTER TABLE channels ENABLE ROW LEVEL SECURITY;
ALTER TABLE channel_subscribers ENABLE ROW LEVEL SECURITY;
ALTER TABLE channel_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE channel_roles ENABLE ROW LEVEL SECURITY;

-- Channels: публичные видят все, приватные только подписчики
CREATE POLICY "Публичные каналы видны всем"
    ON channels FOR SELECT
    USING (is_public = true);

CREATE POLICY "Подписчики видят приватные каналы"
    ON channels FOR SELECT
    USING (
        id IN (
            SELECT channel_id FROM channel_subscribers 
            WHERE user_id = auth.uid()
        )
    );

-- Channel subscribers
CREATE POLICY "Подписчики видят список подписчиков"
    ON channel_subscribers FOR SELECT
    USING (
        channel_id IN (
            SELECT channel_id FROM channel_subscribers 
            WHERE user_id = auth.uid()
        )
        OR
        channel_id IN (
            SELECT id FROM channels WHERE is_public = true
        )
    );

CREATE POLICY "Пользователь может подписаться"
    ON channel_subscribers FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Пользователь может отписаться"
    ON channel_subscribers FOR DELETE
    USING (user_id = auth.uid());

-- Channel posts
CREATE POLICY "Все видят публикации"
    ON channel_posts FOR SELECT
    USING (true);

-- Channel roles
CREATE POLICY "Подписчики видят роли"
    ON channel_roles FOR SELECT
    USING (
        channel_id IN (
            SELECT channel_id FROM channel_subscribers 
            WHERE user_id = auth.uid()
        )
        OR
        channel_id IN (
            SELECT id FROM channels WHERE is_public = true
        )
    );
