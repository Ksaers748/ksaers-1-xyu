-- =====================================================
-- 006_calls.sql - Звонки и WebRTC сигналинг
-- =====================================================

-- История звонков
CREATE TABLE IF NOT EXISTS calls (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    initiator_id UUID REFERENCES users(id),
    type TEXT NOT NULL CHECK (type IN ('audio', 'video', 'group')),
    status TEXT DEFAULT 'initiated' CHECK (status IN ('initiated', 'ringing', 'connected', 'ended', 'missed', 'declined')),
    started_at TIMESTAMPTZ,
    ended_at TIMESTAMPTZ,
    duration INTEGER, -- Длительность в секундах
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_calls_chat_id ON calls(chat_id);
CREATE INDEX IF NOT EXISTS idx_calls_initiator_id ON calls(initiator_id);
CREATE INDEX IF NOT EXISTS idx_calls_status ON calls(status);

-- Участники звонка
CREATE TABLE IF NOT EXISTS call_participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    call_id UUID REFERENCES calls(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    status TEXT DEFAULT 'invited' CHECK (status IN ('invited', 'joined', 'left', 'declined')),
    is_muted BOOLEAN DEFAULT FALSE,
    is_deafened BOOLEAN DEFAULT FALSE,
    is_speaking BOOLEAN DEFAULT FALSE,
    joined_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ,
    UNIQUE(call_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_call_participants_call_id ON call_participants(call_id);
CREATE INDEX IF NOT EXISTS idx_call_participants_user_id ON call_participants(user_id);

-- WebRTC Signaling (для обмена offer/answer/ICE через Realtime)
CREATE TABLE IF NOT EXISTS call_signaling (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    call_id UUID REFERENCES calls(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES users(id),
    event_type TEXT NOT NULL CHECK (event_type IN ('offer', 'answer', 'ice-candidate', 'call-ended')),
    payload JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_call_signaling_call_id ON call_signaling(call_id);
CREATE INDEX IF NOT EXISTS idx_call_signaling_created_at ON call_signaling(created_at);

-- RLS Policies
ALTER TABLE calls ENABLE ROW LEVEL SECURITY;
ALTER TABLE call_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE call_signaling ENABLE ROW LEVEL SECURITY;

-- Calls: видят только участники чата
CREATE POLICY "Участники чата видят звонки"
    ON calls FOR SELECT
    USING (
        chat_id IN (
            SELECT chat_id FROM chat_participants 
            WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Пользователь может создавать звонки"
    ON calls FOR INSERT
    WITH CHECK (initiator_id = auth.uid());

CREATE POLICY "Обновление статуса звонка"
    ON calls FOR UPDATE
    USING (true);

-- Call participants
CREATE POLICY "Участники видят участников звонка"
    ON call_participants FOR SELECT
    USING (true);

CREATE POLICY "Пользователь может присоединиться к звонку"
    ON call_participants FOR INSERT
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Обновление статуса участника"
    ON call_participants FOR UPDATE
    USING (user_id = auth.uid());

-- Call signaling
CREATE POLICY "Участники звонка видят сигналы"
    ON call_signaling FOR SELECT
    USING (true);

CREATE POLICY "Пользователь может отправлять сигналы"
    ON call_signaling FOR INSERT
    WITH CHECK (sender_id = auth.uid());

-- Автоочистка старых сигналов (опционально)
-- CREATE EVENT TRIGGER или cron job для очистки signaling старше 1 часа
