-- SCRIPT DDL - Sistema SAID

CREATE DATABASE said_db;

\c said_db;

-- DOMÍNIOS
CREATE DOMAIN d_cpf AS VARCHAR(11)
CHECK (VALUE ~ '^[0-9]{11}$');

CREATE DOMAIN d_email AS VARCHAR(100)
CHECK (VALUE ~ '^[a-zA-Z0-9.!#$%&''*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$');

CREATE DOMAIN d_cep AS VARCHAR(9)
CHECK (VALUE ~ '^[0-9]{5}-[0-9]{3}$');

CREATE DOMAIN d_celular AS VARCHAR(18)
CHECK (VALUE ~ '^\([0-9]{2}\) 9? ?[0-9]{4}-[0-9]{4}$');

CREATE DOMAIN d_telefone_fixo AS VARCHAR(14)
CHECK (VALUE ~ '^\([0-9]{2}\) ?[0-9]{4}-[0-9]{4}$');

CREATE DOMAIN d_cnpj AS VARCHAR(14)
CHECK (VALUE ~'^[0-9]{14}$');


-- ENUMS
CREATE TYPE status_ativo AS ENUM ('ATIVO','INATIVO');

-- CREATE TYPE funcao_sistema AS ENUM ('VENDEDOR','CONTADOR','ADMIN','OPERADOR CAIXA'); --xx

CREATE TYPE status_venda AS ENUM ('FECHADA','CANCELADA','EM ABERTO');

CREATE TYPE tipo_pessoa_fiscal AS ENUM ('PF','PJ');

CREATE TYPE status_sessao AS ENUM ('ABERTO','FECHADO');

CREATE TYPE tipo_conta AS ENUM ('CAIXA','CAIXA GERAL', 'BANCO', 'SUBCAIXA', 'COFRE');

CREATE TYPE tipo_pagamento AS ENUM 
('DINHEIRO','CHEQUE','DEPÓSITO',
'CARTÃO DE CRÉDITO','CARTÃO DE DÉBITO',
'BOLETO BANCÁRIO','VALE REFEIÇÃO',
'VALE COMBUSTÍVEL','VALE PRESENTE',
'OUTROS','CRÉDITO LOJA'
);

CREATE TYPE atalhos_teclado AS ENUM ('A','B','C','D','E','F','G','H','I','J','X','W');

-- TABELAS SEM FOREIGN KEY
CREATE TABLE contas(
    cod_conta SERIAL PRIMARY KEY,
    descricao VARCHAR(40) NOT NULL,
    tipo tipo_conta NOT NULL,
    status status_ativo DEFAULT 'ATIVO'
);

CREATE TABLE recibos(
    cod_recibo SERIAL PRIMARY KEY,
    valor_extenso VARCHAR(50),
    valor_numerico DECIMAL(10,2),
    data_emissao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    recebido_de VARCHAR(150),
    assunto_referente VARCHAR(150)
);

CREATE TABLE funcionarios(
    id_funcionario SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    email d_email NOT NULL,
    celular d_celular NOT NULL,
    cpf d_cpf,
    cargo VARCHAR(15) NOT NULL,
    status status_ativo NOT NULL,
    endereco VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2)
);

create table vendedores(
    id_vendedor SERIAL PRIMARY KEY,
    nome_vendedor VARCHAR(50),
    comissao_a_vista INTEGER
);

CREATE TABLE clientes (
    id_cliente SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    email d_email NOT NULL,
    celular d_celular NOT NULL,
    cpf d_cpf,
    cnpj d_cnpj,
    pessoa_fiscal tipo_pessoa_fiscal NOT NULL,
    endereco VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2)
);

CREATE TABLE fornecedores (
    id_fornecedor SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    email d_email NOT NULL,
    celular d_celular NOT NULL,
    cpf d_cpf,
    cnpj d_cnpj,
    pessoa_fiscal tipo_pessoa_fiscal NOT NULL,
    endereco VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2)
);

CREATE TABLE marcas (
    cod_marca SERIAL PRIMARY KEY,
    nome VARCHAR(25) NOT NULL
);

CREATE TABLE unidades (
    cod_unidade SERIAL PRIMARY KEY,
    nome VARCHAR(5) NOT NULL
);

CREATE TABLE grupos (
    cod_grupo SERIAL PRIMARY KEY,
    nome VARCHAR(20) NOT NULL
);

-- TABELAS COM FOREIGN KEY
CREATE TABLE operadores (
    id_operador SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    comissao INTEGER NOT NULL,
    status status_ativo NOT NULL,
    id_funcionario INTEGER NOT NULL REFERENCES funcionarios(id_funcionario)
); -- quando excluir um vendedor, ele não pode sumir da tabela de VENDAS e nem quando excluir uma venda, o vendedor não pode sumir
-- deixei o status_ativo em vendedor porque caso ele entre de férias, é bom que ele saia da lista de opções no PDV. 
-- ou então se ele for afastado, etc.

CREATE TABLE formas_pagamento (
    cod_pagamento SERIAL PRIMARY KEY,
    descricao VARCHAR(15) NOT NULL,
    tipo tipo_pagamento NOT NULL,
    status status_ativo DEFAULT 'ATIVO',
    taxa_cartao DECIMAL(4,2),
    maximo_parcelas INTEGER,
    intervalo_parcelas INTEGER,
    prazo_cartao INTEGER,
    atalho atalhos_teclado,
    cod_conta INTEGER NOT NULL REFERENCES contas(cod_conta)
);

CREATE TABLE planos_contas(
    cod_plano_conta SERIAL PRIMARY KEY,
    descricao VARCHAR(40) NOT NULL,
    conta_completa VARCHAR(20),
    status_ativo status_ativo DEFAULT 'ATIVO',
    cod_conta INTEGER NOT NULL REFERENCES contas(cod_conta)
);

CREATE TABLE produtos (
    cod_produto SERIAL PRIMARY KEY,
    descricao VARCHAR(150) NOT NULL,
    cod_barras_caixa VARCHAR(20),
    cod_barras VARCHAR(20) UNIQUE,
    referencia VARCHAR(6),
    preco_compra DECIMAL(10,2) NOT NULL,
    custo DECIMAL(10,2),
    preco_custo DECIMAL(10,2),
    lucro DECIMAL(5,2),
    preco_venda DECIMAL(10,2),
    qtd_atacado INTEGER,
    preco_atacado DECIMAL(10,2),
    desconto DECIMAL(5,2),
    localizacao VARCHAR(50),
    estoque_minimo INTEGER DEFAULT 1,
    estoque_inicial INTEGER NOT NULL,
    estoque_atual INTEGER,
    peso_kg DECIMAL(5,2),
    descricao_unidade VARCHAR(5) NOT NULL,
    descricao_marca VARCHAR(25) NOT NULL,
    descricao_grupo VARCHAR(25) NOT NULL,
    status status_ativo DEFAULT 'ATIVO',
    cod_unidade INTEGER REFERENCES unidades(cod_unidade) ON DELETE SET NULL,
    cod_marca INTEGER REFERENCES marcas(cod_marca) ON DELETE SET NULL,
    cod_grupo INTEGER REFERENCES grupos(cod_grupo) ON DELETE SET NULL
);

CREATE TABLE orcamentos(
    cod_orcamento SERIAL PRIMARY KEY,
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cpf_cliente d_cpf,
    cnpj_cliente d_cnpj,
    endereco VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2),
    celular d_celular NOT NULL,
    telefone_fixo d_telefone_fixo,
    valor_total DECIMAL(10,2),
    forma_paga INTEGER REFERENCES formas_pagamento(cod_pagamento) ON DELETE SET NULL,
    id_operador INTEGER NOT NULL REFERENCES operadores(id_operador)
);

CREATE TABLE itens_orcamento(
    cod_item INTEGER PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    quantidade INTEGER NOT NULL,
    desconto_item DECIMAL(10,2) NOT NULL, 
    subtotal DECIMAL(10,2) NOT NULL,
    cod_produto INTEGER REFERENCES PRODUTOS (cod_produto) ON DELETE SET NULL,
    cod_orcamento INTEGER NOT NULL REFERENCES ORCAMENTOS (cod_orcamento) ON DELETE CASCADE,
    CONSTRAINT c_produto_orcamento UNIQUE (cod_produto, cod_orcamento)    
);

-- CAIXA: Movimentações em caixa

CREATE TABLE caixa_geral(
    cod_caixa SERIAL PRIMARY KEY,
    descricao VARCHAR(40) NOT NULL,
    cod_conta INTEGER NOT NULL REFERENCES contas(cod_conta)
);

CREATE TABLE sessoes_caixa(
    cod_sessao SERIAL PRIMARY KEY,
    data_abertura TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_fechamento TIMESTAMP,
    valor_abertura DECIMAL(10,2),
    valor_fechamento_declarado DECIMAL(10,2),
    valor_fechamento_calculado DECIMAL(10,2),
    diferenca DECIMAL(10,2),
    status_sessao status_sessao DEFAULT 'ABERTO',
    id_operador INTEGER NOT NULL REFERENCES operadores(id_operador),
    cod_caixa INTEGER NOT NULL REFERENCES caixa_geral(cod_caixa)    
);
-- uma nova seção só pode ser iniciada, se não houver uma venda em aberto atrelada a sessão atual

CREATE TABLE vendas (
    cod_venda SERIAL PRIMARY KEY,
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status_venda status_venda NOT NULL,
    nome_cliente VARCHAR(40) NOT NULL,
    nome_vendedor VARCHAR(40) NOT NULL,
    descricao_pagamento VARCHAR(15) NOT NULL,
    desconto_geral DECIMAL (10,2),
    valor_total DECIMAL (10,2),
    forma_paga INTEGER REFERENCES formas_pagamento(cod_pagamento) ON DELETE SET NULL,
    cod_sessao INTEGER NOT NULL REFERENCES sessoes_caixa(cod_sessao),
    id_cliente INTEGER REFERENCES clientes(id_cliente) ON DELETE SET NULL,
    id_vendedor INTEGER REFERENCES vendedores(id_vendedor) ON DELETE SET NULL
);    

CREATE TABLE itens_venda (
    cod_item SERIAL PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    quantidade INTEGER NOT NULL,
    desconto_item DECIMAL(10,2) NOT NULL, 
    subtotal DECIMAL(10,2) NOT NULL,
    cod_produto INTEGER REFERENCES produtos(cod_produto) ON DELETE SET NULL,
    cod_venda INTEGER NOT NULL REFERENCES vendas(cod_venda) ON DELETE CASCADE,
    CONSTRAINT c_produto_venda UNIQUE (cod_produto, cod_venda)
);
-- É PRECISO GERAR UMA CHAVE ÚNICA ENTRE PRODUTO E CÓDIGO DA VENDA PARA NÃO HAVER DUPLICAÇÃO DO ITEM DA VENDA
-- Ás vezes quando fazemos uma compra, a nota de conferência/fiscal vem com itens duplicados. Então para evitar isso
-- é preciso garantir que o par id_produto e cod_venda sejam únicos na tabela ITENS_VENDAS

-- VIEWS

-- 1-
CREATE VIEW funcionarios_ativos AS
SELECT id_funcionario, cargo
FROM funcionarios
WHERE status = 'ATIVO';

SELECT * FROM funcionarios_ativos WHERE cargo = 'VENDEDOR';

create view v_produtos AS 
select cod_produto, descricao, cod_barras_caixa,
       cod_barras, referencia, preco_compra,
       custo, preco_custo, lucro, preco_venda,
       qtd_atacado, preco_atacado, desconto, localizacao,
       estoque_minimo, estoque_inicial, estoque_atual,
       peso_kg, descricao_unidade, descricao_marca,
       descricao_grupo, cod_unidade, cod_marca, 
       cod_grupo, status 
from produtos;

-- 2
CREATE VIEW comissoes_vendedores AS 
SELECT vend.id_vendedor, vend.nome_vendedor, v.cod_venda, SUM(v.valor_total) AS montante_vendas, 
vend.comissao_a_vista, '%' AS operador_comissao, SUM(v.valor_total) * (vend.comissao_a_vista/100.0) as comissao_total
FROM vendedores vend 
INNER JOIN vendas v
ON vend.id_vendedor = v.id_vendedor 
GROUP BY vend.id_vendedor, vend.nome_vendedor, v.cod_venda, vend.comissao_a_vista, operador_comissao
ORDER BY montante_vendas DESC;

SELECT * from comissoes_vendedores ORDER BY nome_vendedor DESC;

-- 3 -
CREATE VIEW sessoes_operadores AS
SELECT s.cod_caixa, s.cod_sessao, s.id_operador, o.nome, 
s.valor_fechamento_declarado, s.valor_fechamento_calculado, s.diferenca, s.data_abertura,
s.data_fechamento
FROM sessoes_caixa s
JOIN caixa_geral c
ON s.cod_caixa = c.cod_caixa
JOIN operadores o
ON o.id_operador = s.id_operador;

SELECT * FROM sessoes_operadores WHERE data_abertura < '2026-12-01' AND s.status_sessao = 'FECHADO';

-- 4 
CREATE VIEW vendas_e_itens AS
SELECT v.cod_venda, iv.cod_item, iv.nome_produto, iv.preco_unitario, iv.quantidade, 
iv.quantidade * iv.preco_unitario AS subtotal
FROM vendas v
INNER JOIN itens_venda iv
ON v.cod_venda = iv.cod_venda;

SELECT * FROM vendas_e_itens;


-- stored procedures

CREATE PROCEDURE cadastrar_contas(
    p_descricao VARCHAR(40)
    p_tipo tipo_conta,
    p_status status_ativo
)
LANGUAGE plpgsql
AS $$
BEGIN 
    INSERT INTO (p_descricao,p_tipo,p_status)
    VALUES  (descricao,tipo,status);
END;
$$;

CREATE PROCEDURE cadastrar_recibos(
    p_valor_extenso VARCHAR(50),
    p_valor_numerico DECIMAL(10,2),
    p_data_emissao TIMESTAMP,
    p_recebido_de VARCHAR(150),
    p_assunto_referente VARCHAR(150)
)
LANGUAGE plpgsql
AS $$
BEGIN   

    INSERT INTO recibos(
        valor_extenso,
        valor_numerico,
        data_emissao,
        recebido_de,
        assunto_referente
    )
    VALUES (
        p_valor_extenso,
        p_valor_numerico, 
        p_data_emissao,
        p_recebido_de,
        p_assunto_referente
    );
END;
$$;   

CALL cadastrar_recibos(
    'DOZE',
    12,
    '2026-11-19 01:15:00',
    'ANALICIA SAMPAIO',
    'BLUSA DE ALGODÃO'
);

CREATE PROCEDURE cadastrar_funcionarios(
    IN p_nome VARCHAR(40),
    IN p_email d_email,
    IN p_celular d_celular,
    IN p_cpf d_cpf,
    IN p_cargo VARCHAR(15),
    IN p_status status_ativo,
    IN p_endereco VARCHAR(100),
    IN p_bairro VARCHAR (25),
    IN p_numero INTEGER,
    IN p_complemento VARCHAR(40),
    IN p_cidade VARCHAR(40),
    IN p_estado CHAR(2),
    OUT p_id_funcionario INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN

    INSERT INTO funcionarios(
        nome,
        email,
        celular,
        cpf,
        cargo,
        status,
        endereco,
        bairro,
        numero,
        complemento,
        cidade,
        estado
    )
    VALUES (
        p_nome,
        p_email,
        p_celular,
        p_cpf,
        p_cargo,
        p_status,
        p_endereco,
        p_bairro,
        p_numero,
        p_complemento,
        p_cidade,
        p_estado
    )
    RETURNING id_funcionario INTO p_id_funcionario;
END;
$$;

CALL cadastrar_funcionarios('Elenice Medeiros Barbosa','elenicemede45@gmail.com',
'(84) 98569-8895','75395123655','Gerente','ATIVO','Rua Monsenhor Jonas Abib','Abade',36,
'Apartamento','Itajaí','SC');

CREATE PROCEDURE cadastrar_vendedores(
    IN p_nome_vendedor VARCHAR(50),
    IN p_comissao_a_vista INTEGER,
    OUT p_id_vendedor INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
   
    INSERT INTO vendedores(nome_vendedor, comissao_a_vista)
    VALUES (p_nome_vendedor, p_comissao_a_vista)
    RETURNING id_vendedor INTO p_id_vendedor;
END;
$$;    

CALL cadastrar_vendedores('Miguel',6,NULL);

CREATE PROCEDURE cadastrar_cliente(
    p_nome VARCHAR(40),
    p_email d_email,
    p_celular d_celular,
    p_cpf d_cpf,
    p_cnpj d_cnpj,
    p_pessoa_fiscal tipo_pessoa_fiscal,
    p_endereco VARCHAR(100),
    p_bairro VARCHAR (25),
    p_numero INTEGER,
    p_complemento VARCHAR(40),
    p_cidade VARCHAR(40),
    p_estado CHAR(2)
)
LANGUAGE plpgsql
AS $$
BEGIN

    INSERT INTO clientes (
        nome,
        email,
        celular,
        cpf,
        cnpj,
        pessoa_fiscal,
        endereco,
        bairro,
        numero,
        complemento,
        cidade,
        estado
    )
    VALUES (
        p_nome,
        p_email,
        p_celular,
        p_cpf,
        p_cnpj,
        p_pessoa_fiscal,
        p_endereco,
        p_bairro,
        p_numero,
        p_complemento,
        p_cidade,
        p_estado
    );
END; 
$$;

CALL cadastrar_cliente(
    'Melinda Alves Peruzza',
    'melindalundgren789@gmail.com',
    '(47) 99865-9933',
    '43265489699',
    '12456987000170',
    'PF',
    'Avenida Monsenhor Lupskin',
    'Barra Funda',
    450,
    'Casa',
    'Camboriú',
);

CREATE PROCEDURE cadastrar_fornecedores(
    p_nome VARCHAR(40),
    p_email d_email,
    p_celular d_celular,
    p_cpf d_cpf,
    p_cnpj d_cnpj,
    p_pessoa_fiscal tipo_pessoa_fiscal,
    p_endereco VARCHAR(100),
    p_bairro VARCHAR (25),
    p_numero INTEGER,
    p_complemento VARCHAR(40),
    p_cidade VARCHAR(40),
    p_estado CHAR(2)
)

CALL cadastrar_fornecedores(
    'Milão',
    'milao@comercial.com',
    '(47) 98856-0208',
    '12654789599',
    '58654852000178',
    'PF',
    'rua montebelo ourives',
    'Barra Funda',
    44,
    'casa',
    'itajaí',
    'SC'
);

CREATE PROCEDURE cadastrar_marcas(
    nome VARCHAR(25)
)

CREATE PROCEDURE cadastrar_unidades(,
    nome VARCHAR(5)
)

CREATE PROCEDURE cadastrar_grupos(
    p_nome VARCHAR(20)
)
LANGUAGE plpgsql
AS $$
BEGIN 
    INSERT INTO grupos(nome)
    VALUES (p_nome);

END;
$$;

CREATE PROCEDURE cadastrar_operadores(

)

CREATE PROCEDURE cadastrar_planos_contas(

)

CREATE PROCEDURE cadastrar_formas_pagamento(

)

CREATE PROCEDURE cadastrar_planos_contas(

)

CREATE PROCEDURE cadastrar_produtos(
    p_descricao VARCHAR(150),
    p_cod_barras_caixa VARCHAR(20),
    p_cod_barras VARCHAR(20),
    p_referencia VARCHAR(6),
    p_preco_compra DECIMAL(10,2),
    p_custo DECIMAL(10,2),
    p_preco_custo DECIMAL(10,2),
    p_lucro DECIMAL(5,2),
    p_preco_venda DECIMAL(10,2),
    p_qtd_atacado INTEGER,
    p_preco_atacado DECIMAL(10,2),
    p_desconto DECIMAL(5,2),
    p_localizacao VARCHAR(50),
    p_estoque_minimo INTEGER,
    p_estoque_inicial INTEGER,
    p_estoque_atual INTEGER,
    p_peso_kg DECIMAL(5,2),
    p_descricao_unidade VARCHAR(5),
    p_descricao_marca VARCHAR(25),
    p_descricao_grupo VARCHAR(25),
    p_status status_ativo,
    p_cod_unidade INTEGER,
    p_cod_marca INTEGER, 
    p_cod_grupo INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_descricao_unidade VARCHAR(5);
    v_descricao_marca VARCHAR(25);
    v_descricao_grupo VARCHAR(25);
    v_preco_custo DECIMAL(10,2);
    v_preco_venda DECIMAL(10,2);
BEGIN
    SELECT nome INTO v_descricao_unidade FROM unidades WHERE cod_unidade = p_cod_unidade;
    SELECT nome INTO v_descricao_grupo FROM grupos WHERE cod_grupo = p_cod_grupo;
    SELECT nome INTO v_descricao_marca FROM marcas WHERE cod_marca = p_cod_marca;

    v_preco_custo := p_custo / 100;
    v_preco_custo := (p_preco_compra * v_preco_custo) + p_preco_compra;

    v_preco_venda := p_lucro / 100;
    v_preco_venda := (v_preco_custo * v_preco_venda) + v_preco_custo;

    INSERT INTO produtos(
        descricao,
        cod_barras_caixa,
        cod_barras,
        referencia,
        preco_compra,
        custo,
        preco_custo,
        lucro,
        preco_venda,
        qtd_atacado,
        preco_atacado,
        desconto,
        localizacao,
        estoque_minimo,
        estoque_inicial,
        estoque_atual,
        peso_kg,
        descricao_unidade,
        descricao_marca,
        descricao_grupo,
        status,
        cod_unidade,
        cod_marca, 
        cod_grupo
    )
    VALUES (
        p_descricao,
        p_cod_barras_caixa,
        p_cod_barras,
        p_referencia,
        p_preco_compra,
        p_custo,
        v_preco_custo,
        p_lucro,
        v_preco_venda,
        p_qtd_atacado,
        p_preco_atacado,
        p_desconto,
        p_localizacao,
        p_estoque_minimo,
        p_estoque_inicial,
        p_estoque_atual,
        p_peso_kg,
        v_descricao_unidade,
        v_descricao_marca,
        v_descricao_grupo,
        p_status,
        p_cod_unidade,
        p_cod_marca, 
        p_cod_grupo
    );
END;
$$;

CALL cadastrar_produtos(
    'Mangueira Teste testando',
    '223445443455',
    '223445443455',
    '103AAB',
    12.99,
    17,
    NULL,
    100,
    NULL,
    3,
    29.0,
    5,
    NULL,
    1,
    10,
    10,
    0.2,
    NULL,
    NULL,
    NULL,
    'ATIVO',
    1,
    4, 
    9
);

CREATE PROCEDURE cadastrar_orcamentos(

)

CREATE PROCEDURE cadastrar_caixa_geral(

)

CREATE PROCEDURE cadastrar_sessoes_caixa(

)

CREATE PROCEDURE cadastrar_vendas(

)
