--
-- PostgreSQL database dump
--

\restrict MrD3gjbVF5IJpzca7aeXbHLqQgP8hkFwFkBdDfCRn41JEkovzj1Nta7NkUjMCY1

-- Dumped from database version 16.15
-- Dumped by pg_dump version 16.15

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: bookings; Type: TABLE; Schema: public; Owner: bookings
--

CREATE TABLE public.bookings (
    id integer NOT NULL,
    guest_name text NOT NULL,
    room text NOT NULL,
    nights integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.bookings OWNER TO bookings;

--
-- Name: bookings_id_seq; Type: SEQUENCE; Schema: public; Owner: bookings
--

CREATE SEQUENCE public.bookings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.bookings_id_seq OWNER TO bookings;

--
-- Name: bookings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: bookings
--

ALTER SEQUENCE public.bookings_id_seq OWNED BY public.bookings.id;


--
-- Name: bookings id; Type: DEFAULT; Schema: public; Owner: bookings
--

ALTER TABLE ONLY public.bookings ALTER COLUMN id SET DEFAULT nextval('public.bookings_id_seq'::regclass);


--
-- Data for Name: bookings; Type: TABLE DATA; Schema: public; Owner: bookings
--

COPY public.bookings (id, guest_name, room, nights, created_at) FROM stdin;
1	Lab Three Guest	110	2	2026-10-12 02:52:37.539021+00
2	Volume Tester	120	1	2026-10-12 02:52:37.539021+00
34	Ada Lovelace	101	2	2026-10-12 02:59:07.521011+00
35	Grace Hopper	204	3	2026-10-12 02:59:07.523375+00
36	Alan Turing	305	1	2026-10-12 02:59:07.523821+00
\.


--
-- Name: bookings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: bookings
--

SELECT pg_catalog.setval('public.bookings_id_seq', 36, true);


--
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: bookings
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (id);


--
-- PostgreSQL database dump complete
--

\unrestrict MrD3gjbVF5IJpzca7aeXbHLqQgP8hkFwFkBdDfCRn41JEkovzj1Nta7NkUjMCY1

