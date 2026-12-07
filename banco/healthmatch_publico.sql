--
-- PostgreSQL database dump
--

\restrict EkbMzAVaiNlDP6OHcKSQQL4pWignvyBajNA45P4toXhvlnl4SXGXphEct6SAKB4

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

-- Started on 2026-12-07 14:54:17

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
-- TOC entry 6 (class 2615 OID 16436)
-- Name: marcelo; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA marcelo;


ALTER SCHEMA marcelo OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 221 (class 1259 OID 32827)
-- Name: planos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.planos (
    id_plano integer NOT NULL,
    nome_plano character varying(150) NOT NULL,
    operadora character varying(100) NOT NULL,
    coberturas text,
    local character varying(150),
    telefone character varying(60),
    link text,
    fonte text,
    observacao text
);


ALTER TABLE public.planos OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 32826)
-- Name: planos_id_plano_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.planos_id_plano_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.planos_id_plano_seq OWNER TO postgres;

--
-- TOC entry 4943 (class 0 OID 0)
-- Dependencies: 220
-- Name: planos_id_plano_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.planos_id_plano_seq OWNED BY public.planos.id_plano;


--
-- TOC entry 223 (class 1259 OID 32838)
-- Name: precos_plano; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.precos_plano (
    id_preco integer NOT NULL,
    id_plano integer NOT NULL,
    faixa_etaria smallint NOT NULL,
    preco_min numeric(10,2) NOT NULL,
    preco_max numeric(10,2) NOT NULL,
    CONSTRAINT precos_plano_check CHECK ((preco_max >= preco_min)),
    CONSTRAINT precos_plano_faixa_etaria_check CHECK (((faixa_etaria >= 1) AND (faixa_etaria <= 10)))
);


ALTER TABLE public.precos_plano OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 32837)
-- Name: precos_plano_id_preco_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.precos_plano_id_preco_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.precos_plano_id_preco_seq OWNER TO postgres;

--
-- TOC entry 4944 (class 0 OID 0)
-- Dependencies: 222
-- Name: precos_plano_id_preco_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.precos_plano_id_preco_seq OWNED BY public.precos_plano.id_preco;


--
-- TOC entry 225 (class 1259 OID 32855)
-- Name: redefinicao_senha; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.redefinicao_senha (
    id integer NOT NULL,
    id_usuario integer NOT NULL,
    token_hash text NOT NULL,
    expira_em timestamp with time zone NOT NULL,
    usado boolean DEFAULT false NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.redefinicao_senha OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 32854)
-- Name: redefinicao_senha_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.redefinicao_senha_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.redefinicao_senha_id_seq OWNER TO postgres;

--
-- TOC entry 4945 (class 0 OID 0)
-- Dependencies: 224
-- Name: redefinicao_senha_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.redefinicao_senha_id_seq OWNED BY public.redefinicao_senha.id;


--
-- TOC entry 219 (class 1259 OID 32816)
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id_usuario integer NOT NULL,
    nome character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    senha_hash character varying(100) NOT NULL,
    aceite_lgpd boolean DEFAULT false NOT NULL,
    criado_em timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 32815)
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuarios_id_usuario_seq OWNER TO postgres;

--
-- TOC entry 4946 (class 0 OID 0)
-- Dependencies: 218
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_usuario_seq OWNED BY public.usuarios.id_usuario;


--
-- TOC entry 4761 (class 2604 OID 32830)
-- Name: planos id_plano; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.planos ALTER COLUMN id_plano SET DEFAULT nextval('public.planos_id_plano_seq'::regclass);


--
-- TOC entry 4762 (class 2604 OID 32841)
-- Name: precos_plano id_preco; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.precos_plano ALTER COLUMN id_preco SET DEFAULT nextval('public.precos_plano_id_preco_seq'::regclass);


--
-- TOC entry 4763 (class 2604 OID 32858)
-- Name: redefinicao_senha id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.redefinicao_senha ALTER COLUMN id SET DEFAULT nextval('public.redefinicao_senha_id_seq'::regclass);


--
-- TOC entry 4758 (class 2604 OID 32819)
-- Name: usuarios id_usuario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuarios_id_usuario_seq'::regclass);


--
-- TOC entry 4933 (class 0 OID 32827)
-- Dependencies: 221
-- Data for Name: planos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.planos (id_plano, nome_plano, operadora, coberturas, local, telefone, link, fonte, observacao) FROM stdin;
1	Unimed Goiânia - Aurum Prime	Unimed Goiânia	Cobertura ambulatorial e hospitalar com obstetrícia, atendimento nacional, consultas, exames, internações, urgência e emergência. Acomodação em apartamento, sem coparticipação, sem franquia, check-up anual, concierge, reembolso e cirurgia robótica, conforme contrato.	Goiânia - GO	(62) 3216-8700	https://www.unimedgoiania.coop.br/wps/portal/internet/produtos/Planos-Aurum-Premium	https://www.hospitais.com/plano/unimed-goiania/goias/goiania/aurum-prime/	Referência do Aurum Prime coletivo por adesão; não confirma preço individual ou familiar. Valores publicados até junho de 2026.
2	Hapvida - Nosso Plano	Hapvida	Consultas médicas, exames, internações, cirurgias, urgência, emergência e acesso à rede credenciada, conforme modalidade contratada.	Abrangência conforme o produto contratado	4002-3633	https://www2.hapvida.com.br/planos-de-saude-individuais	https://www.hospitais.com/plano/hapvida/goias/goiania/nosso-plano/	Intervalo de preços de produtos diferentes da linha Nosso Plano. Não é uma cotação exata de um único plano individual ou familiar.
3	Bradesco Saúde Premium	Bradesco Saúde	Consultas, exames, terapias, tratamentos ambulatoriais, internações, cirurgias, obstetrícia e outros benefícios, conforme contrato e cobertura contratada.	Atendimento em âmbito nacional	4004 2700	https://www.bradescoseguros.com.br/clientes/produtos/plano-saude/portfolios-de-planos	https://www.hospitais.com/plano/bradesco-saude/goias/goiania/bradesco-saude-premium/	Intervalo de produtos Premium com contratação empresarial ou por adesão. Não confirma preço individual ou familiar.
4	Amil - Linha Selecionada (S380 a S750)	Amil	Cobertura ambulatorial e hospitalar conforme o Rol da ANS: consultas, exames, internações, cirurgias, urgência e emergência, com acomodação em enfermaria ou apartamento conforme o produto (S380, S450 ou S750). Benefícios como telemedicina e desconto em farmácias, conforme contrato.	Goiânia - GO (rede selecionada, conforme o produto)	3003-9282 (capitais) ou 0800 722 9282	https://www.amil.com.br	https://amilsaudebr.com.br/tabela-de-precos-amil-saude-2026/goias.html	Valores simulativos (mínimo = S380 enfermaria; máximo = S750 R1 apartamento) de tabela de corretora para contratação empresarial/PME em Goiás. Não confirmam preço individual ou familiar. Consulte a operadora.
5	SulAmérica Saúde - Exato, Clássico e Especial	SulAmérica	Cobertura ambulatorial e hospitalar conforme o Rol da ANS, com consultas, exames, terapias, internações, cirurgias, urgência e emergência. Atendimento nacional, telemedicina (Saúde na Tela) e descontos em farmácias (SulAmais), conforme contrato.	Goiânia - GO (cobertura nacional)	0800 970 0500	https://www.sulamerica.com.br	https://saudesulamericasa.com.br/tabela-de-precos-sulamerica-saude-2026/goias.html	Valores de referência (mínimo = Exato enfermaria; máximo = Especial 100 R1 apartamento), PME de 3 a 4 vidas com coparticipação de 30%, conforme tabela de corretora vigente em novembro de 2026. Não confirmam preço individual ou familiar.
6	Amil - Linha Clássica (Bronze, Prata e Ouro)	Amil	Cobertura ambulatorial e hospitalar conforme o Rol da ANS: consultas, exames, internações, cirurgias, obstetrícia, urgência e emergência, em enfermaria ou apartamento conforme a categoria (Bronze GO, Prata ou Ouro). Rede credenciada ampla em Goiânia, com hospitais como Amparo, Santa Helena e Anis Rassi.	Goiânia - GO (conforme a categoria contratada)	3003-9282 (capitais) ou 0800 722 9282	https://www.amil.com.br	https://amilsaudebr.com.br/tabela-de-precos-amil-saude-2026/goias.html	Valores simulativos (mínimo = Bronze GO enfermaria; máximo = Ouro apartamento) de tabela de corretora para contratação empresarial/PME em Goiás. Não confirmam preço individual ou familiar. Consulte a operadora.
\.


--
-- TOC entry 4935 (class 0 OID 32838)
-- Dependencies: 223
-- Data for Name: precos_plano; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.precos_plano (id_preco, id_plano, faixa_etaria, preco_min, preco_max) FROM stdin;
1	1	1	1251.01	1251.01
2	1	2	1476.19	1476.19
3	1	3	1786.18	1786.18
4	1	4	2143.43	2143.43
5	1	5	2443.52	2443.52
6	1	6	2516.82	2516.82
7	1	7	3064.47	3064.47
8	1	8	3604.42	3604.42
9	1	9	4289.26	4289.26
10	1	10	7505.77	7505.77
11	2	1	154.74	540.01
12	2	2	204.26	712.79
13	2	3	234.90	819.73
14	2	4	263.10	918.08
15	2	5	276.24	963.97
16	2	6	312.15	1089.29
17	2	7	380.82	1332.51
18	2	8	525.53	1833.93
19	2	9	709.46	2831.57
20	2	10	922.29	3218.53
21	3	1	1176.61	1810.07
22	3	2	1388.40	2135.89
23	3	3	1679.95	2584.39
24	3	4	2015.96	3101.30
25	3	5	2298.17	3535.45
26	3	6	2367.12	3641.49
27	3	7	2882.12	4433.75
28	3	8	3389.94	5214.95
29	3	9	4034.03	6205.80
30	3	10	7059.16	10859.53
31	4	1	289.33	380.31
32	4	2	338.52	444.96
33	4	3	412.99	542.85
34	4	4	495.59	651.42
35	4	5	520.37	683.99
36	4	6	572.41	752.39
37	4	7	715.51	940.49
38	4	8	787.06	1034.54
39	4	9	983.83	1293.18
40	4	10	1721.70	2263.07
41	5	1	302.40	391.08
42	5	2	377.99	488.84
43	5	3	468.72	606.17
44	5	4	520.29	672.85
45	5	5	556.70	719.95
46	5	6	645.77	835.14
47	5	7	771.96	998.32
48	5	8	904.74	1170.02
49	5	9	1077.11	1392.91
50	5	10	1814.39	2346.36
51	6	1	188.70	313.36
52	6	2	256.25	366.63
53	6	3	300.81	447.29
54	6	4	300.81	536.75
55	6	5	300.81	563.59
56	6	6	336.00	619.95
57	6	7	464.02	774.94
58	6	8	554.04	852.43
59	6	9	796.71	1065.54
60	6	10	1129.73	1864.70
\.


--
-- TOC entry 4937 (class 0 OID 32855)
-- Dependencies: 225
-- Data for Name: redefinicao_senha; Type: TABLE DATA; Schema: public; Owner: postgres
--

-- Dados pessoais e tokens de redefinicao omitidos da versao publica.


--
-- TOC entry 4931 (class 0 OID 32816)
-- Dependencies: 219
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

-- Dados pessoais e tokens de redefinicao omitidos da versao publica.


--
-- TOC entry 4947 (class 0 OID 0)
-- Dependencies: 220
-- Name: planos_id_plano_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.planos_id_plano_seq', 6, true);


--
-- TOC entry 4948 (class 0 OID 0)
-- Dependencies: 222
-- Name: precos_plano_id_preco_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.precos_plano_id_preco_seq', 60, true);


--
-- TOC entry 4949 (class 0 OID 0)
-- Dependencies: 224
-- Name: redefinicao_senha_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.redefinicao_senha_id_seq', 25, true);


--
-- TOC entry 4950 (class 0 OID 0)
-- Dependencies: 218
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_usuario_seq', 2, true);


--
-- TOC entry 4773 (class 2606 OID 32836)
-- Name: planos planos_nome_plano_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.planos
    ADD CONSTRAINT planos_nome_plano_key UNIQUE (nome_plano);


--
-- TOC entry 4775 (class 2606 OID 32834)
-- Name: planos planos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.planos
    ADD CONSTRAINT planos_pkey PRIMARY KEY (id_plano);


--
-- TOC entry 4778 (class 2606 OID 32847)
-- Name: precos_plano precos_plano_id_plano_faixa_etaria_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.precos_plano
    ADD CONSTRAINT precos_plano_id_plano_faixa_etaria_key UNIQUE (id_plano, faixa_etaria);


--
-- TOC entry 4780 (class 2606 OID 32845)
-- Name: precos_plano precos_plano_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.precos_plano
    ADD CONSTRAINT precos_plano_pkey PRIMARY KEY (id_preco);


--
-- TOC entry 4783 (class 2606 OID 32864)
-- Name: redefinicao_senha redefinicao_senha_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.redefinicao_senha
    ADD CONSTRAINT redefinicao_senha_pkey PRIMARY KEY (id);


--
-- TOC entry 4769 (class 2606 OID 32825)
-- Name: usuarios usuarios_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_key UNIQUE (email);


--
-- TOC entry 4771 (class 2606 OID 32823)
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4776 (class 1259 OID 32853)
-- Name: idx_precos_faixa; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_precos_faixa ON public.precos_plano USING btree (faixa_etaria);


--
-- TOC entry 4781 (class 1259 OID 32865)
-- Name: idx_redefinicao_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_redefinicao_token ON public.redefinicao_senha USING btree (token_hash);


--
-- TOC entry 4784 (class 2606 OID 32848)
-- Name: precos_plano precos_plano_id_plano_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.precos_plano
    ADD CONSTRAINT precos_plano_id_plano_fkey FOREIGN KEY (id_plano) REFERENCES public.planos(id_plano) ON DELETE CASCADE;


-- Completed on 2026-12-07 14:54:18

--
-- PostgreSQL database dump complete
--

\unrestrict EkbMzAVaiNlDP6OHcKSQQL4pWignvyBajNA45P4toXhvlnl4SXGXphEct6SAKB4

