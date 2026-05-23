--
-- PostgreSQL database dump
--


-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-05-20 15:01:34

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 17181)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 5187 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- TOC entry 3 (class 3079 OID 17219)
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- TOC entry 5188 (class 0 OID 0)
-- Dependencies: 3
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- TOC entry 909 (class 1247 OID 17231)
-- Name: alert_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.alert_type AS ENUM (
    'critical',
    'warning',
    'info'
);


ALTER TYPE public.alert_type OWNER TO postgres;

--
-- TOC entry 912 (class 1247 OID 17238)
-- Name: analysis_result; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.analysis_result AS ENUM (
    'Alerta',
    'Saludable',
    'Estrés'
);


ALTER TYPE public.analysis_result OWNER TO postgres;

--
-- TOC entry 915 (class 1247 OID 17246)
-- Name: analysis_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.analysis_type AS ENUM (
    'Multiespectral',
    'RGB Alta Res',
    'Térmico IR',
    'NDVI'
);


ALTER TYPE public.analysis_type OWNER TO postgres;

--
-- TOC entry 918 (class 1247 OID 17256)
-- Name: field_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.field_status AS ENUM (
    'Saludable',
    'Atención',
    'Crítico'
);


ALTER TYPE public.field_status OWNER TO postgres;

--
-- TOC entry 921 (class 1247 OID 17264)
-- Name: metric_trend; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.metric_trend AS ENUM (
    'up',
    'down',
    'neutral'
);


ALTER TYPE public.metric_trend OWNER TO postgres;

--
-- TOC entry 924 (class 1247 OID 17272)
-- Name: user_role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_role AS ENUM (
    'admin',
    'client'
);


ALTER TYPE public.user_role OWNER TO postgres;

--
-- TOC entry 276 (class 1255 OID 17277)
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_updated_at() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 221 (class 1259 OID 17278)
-- Name: alerts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alerts (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    field_id uuid,
    alert_type character varying(20) DEFAULT 'info'::public.alert_type NOT NULL,
    title character varying(200) NOT NULL,
    description text,
    is_dismissed boolean DEFAULT false NOT NULL,
    dismissed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    field_name character varying(200),
    is_read boolean DEFAULT false
);


ALTER TABLE public.alerts OWNER TO postgres;

--
-- TOC entry 5189 (class 0 OID 0)
-- Dependencies: 221
-- Name: TABLE alerts; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.alerts IS 'Alertas críticas y preventivas detectadas por la IA para cada campo.';


--
-- TOC entry 5190 (class 0 OID 0)
-- Dependencies: 221
-- Name: COLUMN alerts.is_dismissed; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.alerts.is_dismissed IS 'TRUE si el usuario ya descartó la alerta.';


--
-- TOC entry 222 (class 1259 OID 17293)
-- Name: analysis_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.analysis_records (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    field_id uuid,
    crop character varying(100),
    resolution character varying(20),
    analysis_type character varying(100) DEFAULT 'Multiespectral'::public.analysis_type NOT NULL,
    result character varying(100) NOT NULL,
    image_url text,
    diseases_count smallint DEFAULT 0,
    water_stress_pct numeric(5,2),
    ai_insight text,
    analyzed_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    field_name character varying(200),
    ndvi numeric(4,2),
    estres_hidrico integer,
    nivel_estres character varying(50),
    plagas_count integer DEFAULT 0,
    plagas_detalle text,
    enf_detalle text,
    cobertura integer,
    confianza numeric(3,2),
    user_id character varying(36),
    CONSTRAINT analysis_records_diseases_count_check CHECK ((diseases_count >= 0))
);


ALTER TABLE public.analysis_records OWNER TO postgres;

--
-- TOC entry 5191 (class 0 OID 0)
-- Dependencies: 222
-- Name: TABLE analysis_records; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.analysis_records IS 'Registros de análisis multiespectral de imágenes de dron por campo.';


--
-- TOC entry 5192 (class 0 OID 0)
-- Dependencies: 222
-- Name: COLUMN analysis_records.resolution; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.analysis_records.resolution IS 'Resolución de la imagen capturada, ej. "2.4 cm/px".';


--
-- TOC entry 5193 (class 0 OID 0)
-- Dependencies: 222
-- Name: COLUMN analysis_records.ai_insight; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.analysis_records.ai_insight IS 'Texto de recomendación generado por el modelo de IA.';


--
-- TOC entry 223 (class 1259 OID 17310)
-- Name: dashboard_metrics; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dashboard_metrics (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    user_id uuid NOT NULL,
    label character varying(100) NOT NULL,
    value character varying(50) NOT NULL,
    change_val character varying(50),
    trend public.metric_trend DEFAULT 'neutral'::public.metric_trend NOT NULL,
    icon character varying(50),
    color character varying(50),
    recorded_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.dashboard_metrics OWNER TO postgres;

--
-- TOC entry 5194 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE dashboard_metrics; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.dashboard_metrics IS 'Snapshot de métricas del dashboard para cada usuario.';


--
-- TOC entry 224 (class 1259 OID 17322)
-- Name: fields; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fields (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    owner_id uuid NOT NULL,
    name character varying(100) NOT NULL,
    crop character varying(100) NOT NULL,
    status public.field_status DEFAULT 'Saludable'::public.field_status NOT NULL,
    health smallint,
    area_ha numeric(10,2),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT fields_health_check CHECK (((health >= 0) AND (health <= 100))),
    CONSTRAINT fields_name_check CHECK ((char_length((name)::text) > 0))
);


ALTER TABLE public.fields OWNER TO postgres;

--
-- TOC entry 5195 (class 0 OID 0)
-- Dependencies: 224
-- Name: TABLE fields; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.fields IS 'Sectores o campos agrícolas registrados por cada usuario.';


--
-- TOC entry 5196 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN fields.health; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.fields.health IS 'Índice de salud del campo de 0 a 100 (porcentaje).';


--
-- TOC entry 5197 (class 0 OID 0)
-- Dependencies: 224
-- Name: COLUMN fields.area_ha; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.fields.area_ha IS 'Área del campo en hectáreas.';


--
-- TOC entry 225 (class 1259 OID 17338)
-- Name: pending_users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pending_users (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    display_name character varying(100) NOT NULL,
    hashed_password text NOT NULL,
    otp_code character varying(6) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.pending_users OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 17350)
-- Name: pending_users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pending_users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pending_users_id_seq OWNER TO postgres;

--
-- TOC entry 5198 (class 0 OID 0)
-- Dependencies: 226
-- Name: pending_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pending_users_id_seq OWNED BY public.pending_users.id;


--
-- TOC entry 227 (class 1259 OID 17351)
-- Name: user_preferences; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_preferences (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    user_id uuid NOT NULL,
    auto_analysis boolean DEFAULT true NOT NULL,
    whatsapp_alerts boolean DEFAULT false NOT NULL,
    ai_precision_level numeric(5,2) DEFAULT 85.00,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.user_preferences OWNER TO postgres;

--
-- TOC entry 5199 (class 0 OID 0)
-- Dependencies: 227
-- Name: TABLE user_preferences; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.user_preferences IS 'Preferencias de configuración y notificaciones de cada usuario.';


--
-- TOC entry 228 (class 1259 OID 17364)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    uid character varying(128),
    display_name character varying(150),
    email character varying(254) NOT NULL,
    photo_url text,
    role public.user_role DEFAULT 'client'::public.user_role NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    password_hash character varying(255),
    is_verified boolean DEFAULT false
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 5200 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE users; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.users IS 'Perfiles de usuario de la plataforma TerraLogic.';


--
-- TOC entry 5201 (class 0 OID 0)
-- Dependencies: 228
-- Name: COLUMN users.uid; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.users.uid IS 'UID de Firebase Auth para compatibilidad con el sistema de autenticación existente.';


--
-- TOC entry 5202 (class 0 OID 0)
-- Dependencies: 228
-- Name: COLUMN users.role; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.users.role IS 'Rol: admin tiene acceso total; client solo ve sus propios recursos.';


--
-- TOC entry 4966 (class 2604 OID 17379)
-- Name: pending_users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pending_users ALTER COLUMN id SET DEFAULT nextval('public.pending_users_id_seq'::regclass);


--
-- TOC entry 4982 (class 2606 OID 17381)
-- Name: alerts alerts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_pkey PRIMARY KEY (id);


--
-- TOC entry 4988 (class 2606 OID 17383)
-- Name: analysis_records analysis_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analysis_records
    ADD CONSTRAINT analysis_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4993 (class 2606 OID 17385)
-- Name: dashboard_metrics dashboard_metrics_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dashboard_metrics
    ADD CONSTRAINT dashboard_metrics_pkey PRIMARY KEY (id);


--
-- TOC entry 4997 (class 2606 OID 17387)
-- Name: fields fields_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fields
    ADD CONSTRAINT fields_pkey PRIMARY KEY (id);


--
-- TOC entry 5002 (class 2606 OID 17389)
-- Name: pending_users pending_users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pending_users
    ADD CONSTRAINT pending_users_email_key UNIQUE (email);


--
-- TOC entry 5004 (class 2606 OID 17391)
-- Name: pending_users pending_users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pending_users
    ADD CONSTRAINT pending_users_pkey PRIMARY KEY (id);


--
-- TOC entry 5006 (class 2606 OID 17393)
-- Name: user_preferences user_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT user_preferences_pkey PRIMARY KEY (id);


--
-- TOC entry 5008 (class 2606 OID 17395)
-- Name: user_preferences user_preferences_user_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT user_preferences_user_id_key UNIQUE (user_id);


--
-- TOC entry 5012 (class 2606 OID 17397)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 5014 (class 2606 OID 17399)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 5016 (class 2606 OID 17401)
-- Name: users users_uid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_uid_key UNIQUE (uid);


--
-- TOC entry 4983 (class 1259 OID 17402)
-- Name: idx_alerts_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_alerts_created_at ON public.alerts USING btree (created_at DESC);


--
-- TOC entry 4984 (class 1259 OID 17403)
-- Name: idx_alerts_dismissed; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_alerts_dismissed ON public.alerts USING btree (is_dismissed);


--
-- TOC entry 4985 (class 1259 OID 17404)
-- Name: idx_alerts_field_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_alerts_field_id ON public.alerts USING btree (field_id);


--
-- TOC entry 4986 (class 1259 OID 17405)
-- Name: idx_alerts_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_alerts_type ON public.alerts USING btree (alert_type);


--
-- TOC entry 4989 (class 1259 OID 17406)
-- Name: idx_analysis_analyzed_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_analysis_analyzed_at ON public.analysis_records USING btree (analyzed_at DESC);


--
-- TOC entry 4990 (class 1259 OID 17407)
-- Name: idx_analysis_field_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_analysis_field_id ON public.analysis_records USING btree (field_id);


--
-- TOC entry 4991 (class 1259 OID 17408)
-- Name: idx_analysis_result; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_analysis_result ON public.analysis_records USING btree (result);


--
-- TOC entry 4998 (class 1259 OID 17409)
-- Name: idx_fields_owner_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_fields_owner_id ON public.fields USING btree (owner_id);


--
-- TOC entry 4999 (class 1259 OID 17410)
-- Name: idx_fields_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_fields_status ON public.fields USING btree (status);


--
-- TOC entry 4994 (class 1259 OID 17411)
-- Name: idx_metrics_recorded_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_metrics_recorded_at ON public.dashboard_metrics USING btree (recorded_at DESC);


--
-- TOC entry 4995 (class 1259 OID 17412)
-- Name: idx_metrics_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_metrics_user_id ON public.dashboard_metrics USING btree (user_id);


--
-- TOC entry 5000 (class 1259 OID 17413)
-- Name: idx_pending_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_pending_email ON public.pending_users USING btree (email);


--
-- TOC entry 5009 (class 1259 OID 17414)
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- TOC entry 5010 (class 1259 OID 17415)
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- TOC entry 5022 (class 2620 OID 17416)
-- Name: fields trg_fields_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_fields_updated_at BEFORE UPDATE ON public.fields FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 5023 (class 2620 OID 17417)
-- Name: user_preferences trg_user_preferences_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_user_preferences_updated_at BEFORE UPDATE ON public.user_preferences FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 5024 (class 2620 OID 17418)
-- Name: users trg_users_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- TOC entry 5017 (class 2606 OID 17419)
-- Name: alerts alerts_field_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alerts
    ADD CONSTRAINT alerts_field_id_fkey FOREIGN KEY (field_id) REFERENCES public.fields(id) ON DELETE SET NULL;


--
-- TOC entry 5018 (class 2606 OID 17424)
-- Name: analysis_records analysis_records_field_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analysis_records
    ADD CONSTRAINT analysis_records_field_id_fkey FOREIGN KEY (field_id) REFERENCES public.fields(id) ON DELETE CASCADE;


--
-- TOC entry 5019 (class 2606 OID 17429)
-- Name: dashboard_metrics dashboard_metrics_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dashboard_metrics
    ADD CONSTRAINT dashboard_metrics_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5020 (class 2606 OID 17434)
-- Name: fields fields_owner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fields
    ADD CONSTRAINT fields_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5021 (class 2606 OID 17439)
-- Name: user_preferences user_preferences_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT user_preferences_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5172 (class 0 OID 17278)
-- Dependencies: 221
-- Name: alerts; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.alerts ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 5173 (class 0 OID 17293)
-- Dependencies: 222
-- Name: analysis_records; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.analysis_records ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 5174 (class 0 OID 17322)
-- Dependencies: 224
-- Name: fields; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.fields ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 5177 (class 3256 OID 17444)
-- Name: alerts policy_alerts_select; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY policy_alerts_select ON public.alerts FOR SELECT USING (((field_id IN ( SELECT f.id
   FROM (public.fields f
     JOIN public.users u ON ((u.id = f.owner_id)))
  WHERE ((u.uid)::text = current_setting('app.current_user_uid'::text, true)))) OR (current_setting('app.current_user_role'::text, true) = 'admin'::text)));


--
-- TOC entry 5178 (class 3256 OID 17446)
-- Name: analysis_records policy_analysis_select; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY policy_analysis_select ON public.analysis_records FOR SELECT USING (((field_id IN ( SELECT f.id
   FROM (public.fields f
     JOIN public.users u ON ((u.id = f.owner_id)))
  WHERE ((u.uid)::text = current_setting('app.current_user_uid'::text, true)))) OR (current_setting('app.current_user_role'::text, true) = 'admin'::text)));


--
-- TOC entry 5179 (class 3256 OID 17448)
-- Name: fields policy_fields_select; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY policy_fields_select ON public.fields FOR SELECT USING (((owner_id IN ( SELECT users.id
   FROM public.users
  WHERE ((users.uid)::text = current_setting('app.current_user_uid'::text, true)))) OR (current_setting('app.current_user_role'::text, true) = 'admin'::text)));


--
-- TOC entry 5180 (class 3256 OID 17449)
-- Name: user_preferences policy_preferences_select; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY policy_preferences_select ON public.user_preferences FOR SELECT USING ((user_id IN ( SELECT users.id
   FROM public.users
  WHERE ((users.uid)::text = current_setting('app.current_user_uid'::text, true)))));


--
-- TOC entry 5181 (class 3256 OID 17450)
-- Name: users policy_users_select; Type: POLICY; Schema: public; Owner: postgres
--

CREATE POLICY policy_users_select ON public.users FOR SELECT USING ((((uid)::text = current_setting('app.current_user_uid'::text, true)) OR (current_setting('app.current_user_role'::text, true) = 'admin'::text)));


--
-- TOC entry 5175 (class 0 OID 17351)
-- Dependencies: 227
-- Name: user_preferences; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.user_preferences ENABLE ROW LEVEL SECURITY;

--
-- TOC entry 5176 (class 0 OID 17364)
-- Dependencies: 228
-- Name: users; Type: ROW SECURITY; Schema: public; Owner: postgres
--

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Completed on 2026-05-20 15:01:34

--
-- PostgreSQL database dump complete
--


