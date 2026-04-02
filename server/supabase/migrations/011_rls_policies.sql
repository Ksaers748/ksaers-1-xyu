-- =====================================================
-- 011_rls_policies.sql - Дополнительные RLS политики
-- =====================================================

-- Общие политики для всех таблиц

-- Разрешить authenticated пользователям читать свои данные
CREATE POLICY "Аутентифицированные пользователи могут читать users"
    ON users FOR SELECT
    TO authenticated
    USING (true);

-- Профиль: пользователь может обновлять только свой
CREATE POLICY "Пользователь обновляет свой профиль"
    ON users FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Создание профиля при регистрации
CREATE POLICY "Пользователь может создать свой профиль"
    ON users FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = id);

-- Триггер для автоматического создания профиля при регистрации
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, email, nickname, created_at)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'nickname', SPLIT_PART(NEW.email, '@', 1)),
        NOW()
    );
    
    -- Создаём настройки по умолчанию
    INSERT INTO public.user_settings (user_id)
    VALUES (NEW.id);
    
    -- Создаём избранное
    INSERT INTO public.favorites (user_id)
    VALUES (NEW.id);
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Триггер на auth.users
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- Online status: пользователь может обновлять свой статус
CREATE POLICY "Пользователь обновляет свой online статус"
    ON users FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);
