-- =====================================================
-- 003_messages.sql - Сообщения и реакции
-- =====================================================

-- Таблица сообщений
CREATE TABLE IF NOT EXISTS messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES users(id),
    content TEXT NOT NULL,
    type TEXT DEFAULT 'text' CHECK (type IN ('text', 'voice', 'video_note', 'file', 'image', 'video')),
    file_url TEXT, -- URL файла в Storage
    file_size BIGINT, -- Размер файла в байтах
    file_name TEXT, -- Имя файла
    duration INTEGER, -- Длительность для voice/video в секундах
    reply_to UUID REFERENCES messages(id),
    formatted_content JSONB, -- Форматирование (JSON)
    created_at TIMESTAMPTZ DEFAULT NOW(),
    edited_at TIMESTAMPTZ,
    deleted BOOLEAN DEFAULT FALSE
);

CREATE INDEX IF NOT EXISTS idx_messages_chat_id ON messages(chat_id);
CREATE INDEX IF NOT EXISTS idx_messages_sender_id ON messages(sender_id);
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON messages(created_at);
CREATE INDEX IF NOT EXISTS idx_messages_chat_created ON messages(chat_id, created_at DESC);

-- Реакции на сообщения
CREATE TABLE IF NOT EXISTS message_reactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    message_id UUID REFERENCES messages(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    emoji TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(message_id, user_id, emoji)
);

CREATE INDEX IF NOT EXISTS idx_message_reactions_message_id ON message_reactions(message_id);
CREATE INDEX IF NOT EXISTS idx_message_reactions_user_id ON message_reactions(user_id);

-- Индикаторы набора текста
CREATE TABLE IF NOT EXISTS typing_indicators (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    is_typing BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(chat_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_typing_indicators_chat_id ON typing_indicators(chat_id);

-- RLS Policies
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE typing_indicators ENABLE ROW LEVEL SECURITY;

-- Messages: видят только участники чата
CREATE POLICY "Участники чата видят сообщения"
    ON messages FOR SELECT
    USING (
        chat_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Участники чата могут отправлять сообщения"
    ON messages FOR INSERT
    WITH CHECK (
        sender_id = auth.uid() AND
        chat_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Пользователь может редактировать свои сообщения"
    ON messages FOR UPDATE
    USING (sender_id = auth.uid());

CREATE POLICY "Пользователь может удалять свои сообщения"
    ON messages FOR UPDATE
    USING (sender_id = auth.uid());

-- Message reactions
CREATE POLICY "Все видят реакции"
    ON message_reactions FOR SELECT
    USING (true);

CREATE POLICY "Пользователь может добавлять реакции"
    ON message_reactions FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Пользователь может удалять свои реакции"
    ON message_reactions FOR DELETE
    USING (user_id = auth.uid());

-- Typing indicators
CREATE POLICY "Участники видят индикаторы набора"
    ON typing_indicators FOR SELECT
    USING (
        chat_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Участники могут обновлять индикаторы"
    ON typing_indicators FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Участники могут обновлять свои индикаторы"
    ON typing_indicators FOR UPDATE
    USING (user_id = auth.uid());

CREATE POLICY "Удаление индикатора"
    ON typing_indicators FOR DELETE
    USING (user_id = auth.uid());
