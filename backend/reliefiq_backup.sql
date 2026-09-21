--
-- PostgreSQL database dump
--

\restrict LIqdho1kpFc7vAeEuOhEq27p9aaGAKmvhM16wSULDChbclYJRqAUiLnPMpUvkYy

-- Dumped from database version 18.4 (Debian 18.4-1.pgdg12+1)
-- Dumped by pg_dump version 18.4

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
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id uuid NOT NULL,
    user_id uuid,
    organisation character varying(255),
    action character varying(100) NOT NULL,
    resource_type character varying(50),
    resource_id uuid,
    detail text,
    ip_address character varying(45),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    title character varying(80) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: document_chunks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.document_chunks (
    id uuid NOT NULL,
    document_id uuid NOT NULL,
    content text NOT NULL,
    page_number integer,
    section_heading character varying(255),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    chunk_index integer NOT NULL,
    embedding public.vector(384)
);


--
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id uuid NOT NULL,
    title character varying(255) NOT NULL,
    file_path character varying(1024) NOT NULL,
    doc_type character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    status character varying(50) DEFAULT 'processing'::character varying NOT NULL,
    extracted_pages jsonb,
    access_level character varying(20) DEFAULT 'standard'::character varying NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    supersedes_id uuid,
    is_superseded boolean DEFAULT false NOT NULL
);


--
-- Name: query_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.query_history (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    question text NOT NULL,
    answer text NOT NULL,
    confidence character varying(20) NOT NULL,
    provider_used character varying(50),
    citations jsonb,
    needs_escalation boolean NOT NULL,
    escalation_reason text,
    escalation_contacts jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    conversation_id uuid
);


--
-- Name: spreadsheet_tables; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.spreadsheet_tables (
    id uuid NOT NULL,
    document_id uuid NOT NULL,
    sheet_name character varying(255) NOT NULL,
    headers jsonb NOT NULL,
    rows jsonb NOT NULL,
    row_count integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    full_name character varying(255) NOT NULL,
    organisation character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    hashed_password character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    role character varying(20) DEFAULT 'field_staff'::character varying NOT NULL
);


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alembic_version (version_num) FROM stdin;
94b1ec4e5104
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_logs (id, user_id, organisation, action, resource_type, resource_id, detail, ip_address, created_at) FROM stdin;
ec6570d4-26af-47ae-b3d3-fe228158c69d	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	Astryx Dynamics	user.signup	user	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	\N	129.222.187.112	2026-08-08 20:44:31.159452+00
478e25a6-ead3-41a9-b9bf-b0d52b1ce181	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	Astryx Dynamics	user.signin_success	user	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	\N	129.222.187.112	2026-08-08 20:44:43.597749+00
450106a8-4eb3-40ea-8487-cb3164d95c69	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	Astryx Dynamics	user.signin_success	user	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	\N	129.222.187.150	2026-08-08 20:48:33.45488+00
933b5d76-3a93-4d1d-aab9-fff0f433bfa6	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	Astryx Dynamics	query.executed	\N	\N	question: What are the measures to repay flood victims? | provider: None | confidence: low | needs_escalation: True	129.222.187.150	2026-08-08 20:49:03.398048+00
fb77365f-91df-4150-a536-f29e083b1278	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	Astryx Dynamics	user.signin_success	user	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	\N	146.70.246.118	2026-08-21 10:02:11.531858+00
07c8a3fe-6c66-4956-bd78-d753442b0298	\N	\N	user.signin_failed	\N	\N	attempted email: vinnwambui2@gmail.com	146.70.246.118	2026-08-21 10:52:05.101005+00
\.


--
-- Data for Name: conversations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conversations (id, user_id, title, created_at, updated_at) FROM stdin;
5ee1b844-69f7-4d9e-b8fe-dc56cb429d04	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	What are the measures to repay flood victims?	2026-08-08 20:49:03.398048+00	2026-08-08 20:49:17.590171+00
\.


--
-- Data for Name: document_chunks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.document_chunks (id, document_id, content, page_number, section_heading, created_at, chunk_index, embedding) FROM stdin;
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.documents (id, title, file_path, doc_type, created_at, status, extracted_pages, access_level, version, supersedes_id, is_superseded) FROM stdin;
\.


--
-- Data for Name: query_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.query_history (id, user_id, question, answer, confidence, provider_used, citations, needs_escalation, escalation_reason, escalation_contacts, created_at, conversation_id) FROM stdin;
2ab6c99e-48d1-433f-98ae-f26b6514dc54	cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	What are the measures to repay flood victims?	I couldn't find any relevant information in the available documents to answer this question.	low	\N	[]	t	The available documents only weakly match this question — verify before acting.	["Program Manager"]	2026-08-08 20:49:17.58278+00	5ee1b844-69f7-4d9e-b8fe-dc56cb429d04
\.


--
-- Data for Name: spreadsheet_tables; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.spreadsheet_tables (id, document_id, sheet_name, headers, rows, row_count, created_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, full_name, organisation, email, hashed_password, is_active, created_at, role) FROM stdin;
cbc3a3f4-b954-4a63-9a1e-637d509b2f9e	Vincent	Astryx Dynamics	vincentwambui050@gmail.com	$2b$12$m3/IcPI.Qhs6XxjHHg38De9zbVviywStQy98K9BX4UjxncIXwryDi	t	2026-08-08 20:44:29.388214+00	field_staff
\.


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: document_chunks document_chunks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_chunks
    ADD CONSTRAINT document_chunks_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: query_history query_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.query_history
    ADD CONSTRAINT query_history_pkey PRIMARY KEY (id);


--
-- Name: spreadsheet_tables spreadsheet_tables_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spreadsheet_tables
    ADD CONSTRAINT spreadsheet_tables_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: ix_audit_logs_action; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_logs_action ON public.audit_logs USING btree (action);


--
-- Name: ix_audit_logs_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_logs_created_at ON public.audit_logs USING btree (created_at);


--
-- Name: ix_audit_logs_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_audit_logs_user_id ON public.audit_logs USING btree (user_id);


--
-- Name: ix_conversations_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_conversations_created_at ON public.conversations USING btree (created_at);


--
-- Name: ix_conversations_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_conversations_user_id ON public.conversations USING btree (user_id);


--
-- Name: ix_query_history_conversation_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_query_history_conversation_id ON public.query_history USING btree (conversation_id);


--
-- Name: ix_query_history_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_query_history_created_at ON public.query_history USING btree (created_at);


--
-- Name: ix_query_history_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_query_history_user_id ON public.query_history USING btree (user_id);


--
-- Name: ix_spreadsheet_tables_document_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_spreadsheet_tables_document_id ON public.spreadsheet_tables USING btree (document_id);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: audit_logs audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: conversations conversations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: document_chunks document_chunks_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_chunks
    ADD CONSTRAINT document_chunks_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(id);


--
-- Name: documents documents_supersedes_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_supersedes_id_fkey FOREIGN KEY (supersedes_id) REFERENCES public.documents(id) ON DELETE SET NULL;


--
-- Name: query_history query_history_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.query_history
    ADD CONSTRAINT query_history_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;


--
-- Name: query_history query_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.query_history
    ADD CONSTRAINT query_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: spreadsheet_tables spreadsheet_tables_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.spreadsheet_tables
    ADD CONSTRAINT spreadsheet_tables_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict LIqdho1kpFc7vAeEuOhEq27p9aaGAKmvhM16wSULDChbclYJRqAUiLnPMpUvkYy

