-- =====================================================
-- 007_favorites.sql - Избранное и ветки
-- =====================================================

-- Избранное (сообщения самому себе)
CREATE TABLE IF NOT EXISTS favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Ветки в избранном (неограниченная вложенность)
CREATE TABLE IF NOT EXISTS favorite_threads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parent_thread_id UUID REFERENCES favorite_threads(id) ON DELETE CASCADE, -- Для вложенности
    favorite_id UUID REFERENCES favorites(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    content TEXT,
    position INTEGER DEFAULT 0, -- Порядок сортировки
    is_expanded BOOLEAN DEFAULT TRUE, -- Развёрнута ли ветка
    created_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_favorite_threads_parent ON favorite_threads(parent_thread_id);
CREATE INDEX IF NOT EXISTS idx_favorite_threads_favorite_id ON favorite_threads(favorite_id);
CREATE INDEX IF NOT EXISTS idx_favorite_threads_position ON favorite_threads(position);

-- RLS Policies
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorite_threads ENABLE ROW LEVEL SECURITY;

-- Favorites: только владелец
CREATE POLICY "Пользователь видит своё избранное"
    ON favorites FOR SELECT
    USING (user_id = auth.uid());

CREATE POLICY "Создание избранного"
    ON favorites FOR INSERT
    WITH CHECK (user_id = auth.uid());

-- Favorite threads
CREATE POLICY "Пользователь видит свои ветки"
    ON favorite_threads FOR SELECT
    USING (
        favorite_id IN (
            SELECT id FROM favorites WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Пользователь может создавать ветки"
    ON favorite_threads FOR INSERT
    WITH CHECK (
        favorite_id IN (
            SELECT id FROM favorites WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "Пользователь может обновлять свои ветки"
    ON favorite_threads FOR UPDATE
    USING (created_by = auth.uid());

CREATE POLICY "Пользователь может удалять свои ветки"
    ON favorite_threads FOR DELETE
    USING (created_by = auth.uid());

-- Триггер для updated_at
CREATE TRIGGER update_favorite_threads_updated_at
    BEFORE UPDATE ON favorite_threads
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
