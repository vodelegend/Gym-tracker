-- =====================================================================
-- GYM TRACKER - Esquema de base de datos para Supabase
-- =====================================================================
-- INSTRUCCIONES:
--   1. Abre tu proyecto en Supabase y entra en "SQL Editor".
--   2. Pega TODO este archivo en el editor.
--   3. Pulsa "Run".
--   Es seguro volver a ejecutarlo: usa IF NOT EXISTS, DROP POLICY IF EXISTS,
--   CREATE OR REPLACE y DROP TRIGGER IF EXISTS, así que no duplica nada
--   ni borra tus datos.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. TABLAS
-- ---------------------------------------------------------------------

-- Perfil del usuario (datos corporales y objetivo).
CREATE TABLE IF NOT EXISTS public.profiles (
  user_id     uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  weight_kg   numeric(5,2) NOT NULL DEFAULT 68,
  height_cm   numeric(5,1) NOT NULL DEFAULT 168,
  age         int          NOT NULL DEFAULT 19,
  goal        text         NOT NULL DEFAULT 'deficit',
  updated_at  timestamptz  NOT NULL DEFAULT now()
);

-- Series registradas en los entrenamientos.
-- side: B = bilateral, L = izquierdo, R = derecho.
CREATE TABLE IF NOT EXISTS public.workout_sets (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE DEFAULT auth.uid(),
  session_date  date NOT NULL,
  day_code      text NOT NULL CHECK (day_code IN ('TA','PA','TB','PB')),
  exercise_id   text NOT NULL,
  set_index     int  NOT NULL CHECK (set_index >= 1),
  side          text NOT NULL DEFAULT 'B' CHECK (side IN ('B','L','R')),
  weight_kg     numeric(6,2) NOT NULL CHECK (weight_kg >= 0),
  reps          int  NOT NULL CHECK (reps >= 0),
  rir           numeric(3,1) CHECK (rir >= 0 AND rir <= 10),
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  -- Clave natural usada por el upsert (onConflict) de la app.
  CONSTRAINT workout_sets_natural_key
    UNIQUE (user_id, session_date, day_code, exercise_id, set_index, side)
);

-- Índice para consultar las series de un día concreto de un usuario.
CREATE INDEX IF NOT EXISTS workout_sets_user_date_idx
  ON public.workout_sets (user_id, session_date);

-- Peso corporal diario.
CREATE TABLE IF NOT EXISTS public.body_weights (
  user_id     uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE DEFAULT auth.uid(),
  date        date NOT NULL,
  weight_kg   numeric(5,2) NOT NULL CHECK (weight_kg > 0),
  updated_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, date)
);

-- Actividad diaria: caminata, minutos de entrenamiento y kcal.
CREATE TABLE IF NOT EXISTS public.activity_logs (
  user_id          uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE DEFAULT auth.uid(),
  date             date NOT NULL,
  walk_done        boolean NOT NULL DEFAULT false,
  workout_minutes  int NOT NULL DEFAULT 0 CHECK (workout_minutes >= 0),
  intensity        text NOT NULL DEFAULT 'moderado'
                   CHECK (intensity IN ('ligero','moderado','intenso')),
  kcal             numeric(7,1) NOT NULL DEFAULT 0,
  updated_at       timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, date)
);


-- ---------------------------------------------------------------------
-- 2. ROW LEVEL SECURITY (cada usuario solo ve y modifica sus datos)
-- ---------------------------------------------------------------------

ALTER TABLE public.profiles      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workout_sets  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.body_weights  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

-- profiles
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own" ON public.profiles
  FOR SELECT TO authenticated
  USING (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own" ON public.profiles
  FOR INSERT TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own" ON public.profiles
  FOR UPDATE TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "profiles_delete_own" ON public.profiles;
CREATE POLICY "profiles_delete_own" ON public.profiles
  FOR DELETE TO authenticated
  USING (user_id = (select auth.uid()));

-- workout_sets
DROP POLICY IF EXISTS "workout_sets_select_own" ON public.workout_sets;
CREATE POLICY "workout_sets_select_own" ON public.workout_sets
  FOR SELECT TO authenticated
  USING (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "workout_sets_insert_own" ON public.workout_sets;
CREATE POLICY "workout_sets_insert_own" ON public.workout_sets
  FOR INSERT TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "workout_sets_update_own" ON public.workout_sets;
CREATE POLICY "workout_sets_update_own" ON public.workout_sets
  FOR UPDATE TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "workout_sets_delete_own" ON public.workout_sets;
CREATE POLICY "workout_sets_delete_own" ON public.workout_sets
  FOR DELETE TO authenticated
  USING (user_id = (select auth.uid()));

-- body_weights
DROP POLICY IF EXISTS "body_weights_select_own" ON public.body_weights;
CREATE POLICY "body_weights_select_own" ON public.body_weights
  FOR SELECT TO authenticated
  USING (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "body_weights_insert_own" ON public.body_weights;
CREATE POLICY "body_weights_insert_own" ON public.body_weights
  FOR INSERT TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "body_weights_update_own" ON public.body_weights;
CREATE POLICY "body_weights_update_own" ON public.body_weights
  FOR UPDATE TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "body_weights_delete_own" ON public.body_weights;
CREATE POLICY "body_weights_delete_own" ON public.body_weights
  FOR DELETE TO authenticated
  USING (user_id = (select auth.uid()));

-- activity_logs
DROP POLICY IF EXISTS "activity_logs_select_own" ON public.activity_logs;
CREATE POLICY "activity_logs_select_own" ON public.activity_logs
  FOR SELECT TO authenticated
  USING (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "activity_logs_insert_own" ON public.activity_logs;
CREATE POLICY "activity_logs_insert_own" ON public.activity_logs
  FOR INSERT TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "activity_logs_update_own" ON public.activity_logs;
CREATE POLICY "activity_logs_update_own" ON public.activity_logs
  FOR UPDATE TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "activity_logs_delete_own" ON public.activity_logs;
CREATE POLICY "activity_logs_delete_own" ON public.activity_logs
  FOR DELETE TO authenticated
  USING (user_id = (select auth.uid()));


-- ---------------------------------------------------------------------
-- 3. TRIGGER GENÉRICO: actualiza updated_at en cada UPDATE
-- ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS profiles_set_updated_at ON public.profiles;
CREATE TRIGGER profiles_set_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS workout_sets_set_updated_at ON public.workout_sets;
CREATE TRIGGER workout_sets_set_updated_at
  BEFORE UPDATE ON public.workout_sets
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS body_weights_set_updated_at ON public.body_weights;
CREATE TRIGGER body_weights_set_updated_at
  BEFORE UPDATE ON public.body_weights
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS activity_logs_set_updated_at ON public.activity_logs;
CREATE TRIGGER activity_logs_set_updated_at
  BEFORE UPDATE ON public.activity_logs
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


-- ---------------------------------------------------------------------
-- 4. ALTA AUTOMÁTICA DE PERFIL AL REGISTRARSE
-- ---------------------------------------------------------------------
-- Cuando se crea un usuario en auth.users, se crea su fila en profiles
-- con los valores por defecto (68 kg, 168 cm, 19 años, déficit).
-- SECURITY DEFINER permite insertar aunque RLS esté activo.

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (user_id)
  VALUES (NEW.id)
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Crea el perfil para usuarios que ya existían antes de ejecutar este script.
INSERT INTO public.profiles (user_id)
SELECT id FROM auth.users
ON CONFLICT (user_id) DO NOTHING;


-- ---------------------------------------------------------------------
-- 5. PERMISOS PARA EL ROL "authenticated"
-- ---------------------------------------------------------------------
-- Las políticas RLS de arriba limitan las filas; estos GRANT dan acceso
-- a las tablas. El rol "anon" no recibe permisos.

GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles      TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.workout_sets  TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.body_weights  TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.activity_logs TO authenticated;
