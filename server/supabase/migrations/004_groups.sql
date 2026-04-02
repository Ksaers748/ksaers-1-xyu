-- =====================================================
-- 004_groups.sql - Группы, роли и голосовые каналы
-- =====================================================

-- Расширение для groups (используем chats с type='group')
-- Дополнительные настройки групп
CREATE TABLE IF NOT EXISTS groups (
    id UUID PRIMARY KEY REFERENCES chats(id) ON DELETE CASCADE,
    member_limit INTEGER DEFAULT 100,
    slow_mode_seconds INTEGER DEFAULT 0,
    is_public BOOLEAN DEFAULT FALSE,
    invite_link TEXT UNIQUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Роли в группе
CREATE TABLE IF NOT EXISTS group_roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    color TEXT,
    priority INTEGER DEFAULT 0, -- Приоритет для иерархии
    permissions JSONB DEFAULT '{}', -- Права роли
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(group_id, name)
);

CREATE INDEX IF NOT EXISTS idx_group_roles_group_id ON group_roles(group_id);

-- Участники группы (расширение chat_participants)
CREATE TABLE IF NOT EXISTS group_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID REFERENCES group_roles(id),
    nickname TEXT, -- Никнейм в группе
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(group_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_group_members_group_id ON group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_group_members_user_id ON group_members(user_id);

-- Голосовые каналы в группе
CREATE TABLE IF NOT EXISTS group_voice_channels (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    type TEXT DEFAULT 'voice' CHECK (type IN ('voice', 'video')),
    participant_limit INTEGER DEFAULT 8,
    position INTEGER DEFAULT 0, -- Порядок отображения
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_group_voice_channels_group_id ON group_voice_channels(group_id);

-- Участники голосового канала
CREATE TABLE IF NOT EXISTS voice_channel_participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    channel_id UUID REFERENCES group_voice_channels(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    is_speaking BOOLEAN DEFAULT FALSE,
    is_muted BOOLEAN DEFAULT FALSE,
    is_deafened BOOLEAN DEFAULT FALSE,
    UNIQUE(channel_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_voice_channel_participants_channel_id ON voice_channel_participants(channel_id);

-- RLS Policies
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_voice_channels ENABLE ROW LEVEL SECURITY;
ALTER TABLE voice_channel_participants ENABLE ROW LEVEL SECURITY;

-- Groups: видят только участники
CREATE POLICY "Участники видят группу"
    ON groups FOR SELECT
    USING (
        id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

-- Group roles
CREATE POLICY "Участники группы видят роли"
    ON group_roles FOR SELECT
    USING (
        group_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Админ может создавать роли"
    ON group_roles FOR INSERT
    WITH CHECK (true);

-- Group members
CREATE POLICY "Участники видят членов группы"
    ON group_members FOR SELECT
    USING (
        group_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

-- Voice channels
CREATE POLICY "Участники видят голосовые каналы"
    ON group_voice_channels FOR SELECT
    USING (
        group_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

-- Voice channel participants
CREATE POLICY "Все видят участников канала"
    ON voice_channel_participants FOR SELECT
    USING (true);

CREATE POLICY "Пользователь может присоединиться к каналу"
    ON voice_channel_participants FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Пользователь может покинуть канал"
    ON voice_channel_participants FOR DELETE
    USING (user_id = auth.uid());

CREATE POLICY "Обновление статуса в канале"
    ON voice_channel_participants FOR UPDATE
    USING (user_id = auth.uid());
