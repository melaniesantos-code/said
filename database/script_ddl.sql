CREATE DATABASE said_db;

\c said_db;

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

CREATE TYPE status_ativo AS ENUM ('ATIVO','INATIVO');

CREATE TYPE status_venda AS ENUM ('FECHADA','CANCELADA','EM ABERTO');

CREATE TYPE tipo_pessoa_fiscal AS ENUM ('PF','PJ');

CREATE TYPE status_sessao AS ENUM ('ABERTO','FECHADO');

CREATE TYPE tipo_conta AS ENUM ('CAIXA','CAIXA GERAL', 'BANCO', 'SUBCAIXA', 'COFRE');

CREATE TYPE tipo_pagamento AS ENUM
('DINHEIRO','CHEQUE','DEPÓSITO',
'CARTÃO DE CRÉDITO','CARTÃO DE DÉBITO',
'BOLETO BANCÁRIO','VALE REFEIÇÃO',
'VALE COMBUSTÍVEL','VALE PRESENTE',
'OUTROS','CRÉDITO LOJA');

CREATE TYPE atalhos_teclado AS ENUM ('A','B','C','D','E','F','G','H','I','J','X','W');

-- Tabelas sem foreign key

CREATE TABLE contas(
    cod_conta SERIAL PRIMARY KEY,
    descricao VARCHAR(40) NOT NULL,
    tipo tipo_conta NOT NULL,
    status status_ativo DEFAULT 'ATIVO'
);

CREATE TABLE formas_pagamento (
    cod_pagamento SERIAL PRIMARY KEY,
    descricao VARCHAR(15) NOT NULL,
    tipo tipo_pagamento NOT NULL UNIQUE,
    status status_ativo DEFAULT 'ATIVO',
    taxa_cartao DECIMAL(4,2),
    maximo_parcelas INTEGER,
    intervalo_parcelas INTEGER,
    prazo_cartao INTEGER,
    atalho atalhos_teclado
);

CREATE TABLE funcionarios(
    id_funcionario SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    email d_email NOT NULL,
    celular d_celular NOT NULL,
    cpf d_cpf NOT NULL,
    cargo VARCHAR(15) NOT NULL,
    status status_ativo NOT NULL,
    logradouro VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2)
);

CREATE TABLE vendedores(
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
    logradouro VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2),
    CONSTRAINT c_identificacao_cliente
    CHECK (
        (pessoa_fiscal = 'PF' AND cpf IS NOT NULL AND cnpj IS NULL)
        OR
        (pessoa_fiscal = 'PJ' AND cnpj IS NOT NULL AND cpf IS NULL)
    )
);

CREATE TABLE fornecedores (
    id_fornecedor SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    email d_email NOT NULL,
    celular d_celular NOT NULL,
    cpf d_cpf,
    cnpj d_cnpj,
    pessoa_fiscal tipo_pessoa_fiscal NOT NULL,
    logradouro VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2),
    CONSTRAINT c_identificacao_fornecedor
    CHECK (
        (pessoa_fiscal = 'PF' AND cpf IS NOT NULL AND cnpj IS NULL)
        OR
        (pessoa_fiscal = 'PJ' AND cnpj IS NOT NULL AND cpf IS NULL)
    )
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

-- Tabelas com foreign key

CREATE TABLE operadores (
    id_operador SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    comissao INTEGER NOT NULL,
    status status_ativo NOT NULL,
    id_funcionario INTEGER NOT NULL REFERENCES funcionarios(id_funcionario)
);

CREATE TABLE recibos(
    cod_recibo SERIAL PRIMARY KEY,
    valor_extenso VARCHAR(50),
    valor_numerico DECIMAL(10,2),
    data_emissao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    recebido_de VARCHAR(150),
    assunto_referente VARCHAR(150),
    id_operador INTEGER NOT NULL REFERENCES operadores(id_operador)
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
    nome_fornecedor VARCHAR(40) NOT NULL,
    status status_ativo DEFAULT 'ATIVO',
    cod_unidade INTEGER REFERENCES unidades(cod_unidade) ON DELETE SET NULL,
    cod_marca INTEGER REFERENCES marcas(cod_marca) ON DELETE SET NULL,
    cod_grupo INTEGER REFERENCES grupos(cod_grupo) ON DELETE SET NULL,
    id_fornecedor INTEGER REFERENCES fornecedores(id_fornecedor) ON DELETE SET NULL
);

CREATE TABLE orcamentos(
    cod_orcamento SERIAL PRIMARY KEY,
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cpf_cliente d_cpf,
    cnpj_cliente d_cnpj,
    logradouro VARCHAR(100) NOT NULL,
    bairro VARCHAR (25) NOT NULL,
    numero INTEGER NOT NULL,
    complemento VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2),
    celular d_celular NOT NULL,
    telefone_fixo d_telefone_fixo,
    valor_total DECIMAL(10,2),
    forma_paga INTEGER REFERENCES formas_pagamento(cod_pagamento),
    id_vendedor INTEGER NOT NULL REFERENCES vendedores(id_vendedor)
);

CREATE TABLE itens_orcamento(
    cod_item SERIAL PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    quantidade INTEGER NOT NULL,
    desconto_item DECIMAL(5,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    cod_produto INTEGER REFERENCES PRODUTOS (cod_produto) ON DELETE SET NULL,
    cod_orcamento INTEGER NOT NULL REFERENCES ORCAMENTOS (cod_orcamento) ON DELETE CASCADE,
    CONSTRAINT c_produto_orcamento UNIQUE (cod_produto, cod_orcamento)
);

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
    valor_atual DECIMAL(10,2),
    valor_fechamento_declarado DECIMAL(10,2),
    valor_fechamento_calculado DECIMAL(10,2),
    diferenca DECIMAL(10,2),
    status_sessao status_sessao DEFAULT 'ABERTO',
    id_operador INTEGER NOT NULL REFERENCES operadores(id_operador),
    cod_caixa INTEGER NOT NULL REFERENCES caixa_geral(cod_caixa)
);

CREATE TABLE movimentacoes_caixa(
    cod_movimentacao SERIAL PRIMARY KEY,
    descricao VARCHAR(30),
    valor DECIMAL(10,2),
    cod_plano_conta INTEGER NOT NULL REFERENCES planos_contas(cod_plano_conta),
    cod_sessao_caixa INTEGER NOT NULL REFERENCES sessoes_caixa(cod_sessao)
);

CREATE TABLE vendas (
    cod_venda SERIAL PRIMARY KEY,
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status_venda status_venda NOT NULL,
    nome_cliente VARCHAR(40) NOT NULL,
    nome_vendedor VARCHAR(40) NOT NULL,
    desconto_geral DECIMAL (5,2),
    valor_total DECIMAL(10,2),
    forma_paga INTEGER REFERENCES formas_pagamento(cod_pagamento),
    cod_sessao INTEGER NOT NULL REFERENCES sessoes_caixa(cod_sessao),
    id_cliente INTEGER REFERENCES clientes(id_cliente) ON DELETE SET NULL,
    id_vendedor INTEGER REFERENCES vendedores(id_vendedor) ON DELETE SET NULL
);

CREATE TABLE itens_venda (
    cod_item SERIAL PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    quantidade INTEGER NOT NULL,
    desconto_item DECIMAL(5,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    cod_produto INTEGER REFERENCES produtos(cod_produto) ON DELETE SET NULL,
    cod_venda INTEGER NOT NULL REFERENCES vendas(cod_venda) ON DELETE CASCADE,
    CONSTRAINT c_produto_venda UNIQUE (cod_produto, cod_venda)
);

CREATE TABLE pagamentos_venda(
    cod_pagamento SERIAL PRIMARY KEY,
    valor_pago DECIMAL(10,2),
    cod_venda INTEGER NOT NULL REFERENCES vendas(cod_venda) ON DELETE CASCADE,
    forma_paga INTEGER NOT NULL REFERENCES formas_pagamento(cod_pagamento),
    CONSTRAINT c_venda_pagamento UNIQUE (forma_paga,cod_venda)
);

-- Consultas

SELECT v.id_cliente, c.nome, v.data_hora
FROM clientes c
JOIN vendas v
 ON c.id_cliente = v.id_cliente
WHERE v.status_venda = 'FECHADA'
AND c.nome = 'Claúdio Gusmão Filho'
AND v.data_hora BETWEEN '2025-01-02' AND '2026-01-02';

SELECT v.id_cliente, c.nome, SUM(iv.subtotal) AS valor_total
FROM clientes c
JOIN vendas v
    ON c.id_cliente = v.id_cliente
JOIN itens_venda iv
    ON v.cod_venda = iv.cod_venda
WHERE v.status_venda = 'FECHADA'
AND v.data_hora BETWEEN '2025-01-01' AND '2026-12-30'
GROUP BY c.nome, v.id_cliente
ORDER BY valor_total DESC;

SELECT op.id_operador, op.nome, COUNT(v.cod_venda) AS quantidade_vendas
FROM operadores op
JOIN sessoes_caixa sc
    ON op.id_operador = sc.id_operador
JOIN vendas v
    ON sc.cod_sessao = v.cod_sessao
GROUP BY op.id_operador, op.nome;

SELECT iv.cod_venda, p.cod_produto, p.descricao, f.nome
FROM itens_venda iv
JOIN produtos p
    ON iv.cod_produto = p.cod_produto
JOIN fornecedores f
    ON p.id_fornecedor = f.id_fornecedor;

SELECT p.cod_produto, p.descricao, SUM(iv.quantidade) AS quantidade_total
FROM produtos p
JOIN itens_venda iv
    ON p.cod_produto = iv.cod_produto
JOIN vendas v
    ON iv.cod_venda = v.cod_venda
WHERE v.status_venda = 'FECHADA'
GROUP BY p.cod_produto, p.descricao
ORDER BY quantidade_total DESC;

-- Views

CREATE VIEW comissoes_vendedores AS
SELECT vend.id_vendedor, vend.nome_vendedor, v.cod_venda, v.valor_total AS montante_vendas,
vend.comissao_a_vista, '%' AS operador_comissao, v.valor_total * (vend.comissao_a_vista/100.0) as comissao_total
FROM vendedores vend
INNER JOIN vendas v
    ON vend.id_vendedor = v.id_vendedor;

CREATE VIEW sessoes_operadores AS
SELECT s.cod_caixa, s.cod_sessao, s.id_operador, o.nome,
s.valor_fechamento_declarado, s.valor_fechamento_calculado, s.diferenca, s.data_abertura,
s.data_fechamento
FROM sessoes_caixa s
JOIN caixa_geral c
    ON s.cod_caixa = c.cod_caixa
JOIN operadores o
    ON o.id_operador = s.id_operador;

CREATE VIEW vendas_detalhadas AS
SELECT v.cod_venda, v.status_venda, fp.descricao,
v.desconto_geral, v.valor_total, v.nome_cliente,
v.nome_vendedor, v.data_hora, cg.cod_caixa, cg.descricao AS titulo_caixa
FROM vendas v
LEFT JOIN formas_pagamento fp
    ON v.forma_paga = fp.cod_pagamento
JOIN sessoes_caixa sc
    ON v.cod_sessao = sc.cod_sessao
JOIN caixa_geral cg
    ON sc.cod_caixa = cg.cod_caixa;

CREATE VIEW transacoes_caixa AS
SELECT pv.forma_paga AS cod_pagamento, fp.tipo, pv.valor_pago, pv.cod_venda
FROM pagamentos_venda pv
JOIN formas_pagamento fp
ON pv.forma_paga = fp.cod_pagamento;

-- Stored Procedures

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
    IF EXISTS(
        SELECT 1
        FROM funcionarios
        WHERE cpf = p_cpf
    ) THEN
        RAISE EXCEPTION 'Este funcionário já possui cadastro no sistema';
    ELSE
        INSERT INTO funcionarios(
            nome,
            email,
            celular,
            cpf,
            cargo,
            status,
            logradouro,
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
    END IF;
END;
$$;

CREATE PROCEDURE cadastrar_cliente(
    IN p_nome VARCHAR(40),
    IN p_email d_email,
    IN p_celular d_celular,
    IN p_cpf d_cpf,
    IN p_cnpj d_cnpj,
    IN p_pessoa_fiscal tipo_pessoa_fiscal,
    IN p_endereco VARCHAR(100),
    IN p_bairro VARCHAR (25),
    IN p_numero INTEGER,
    IN p_complemento VARCHAR(40),
    IN p_cidade VARCHAR(40),
    IN p_estado CHAR(2),
    OUT p_id_cliente INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS(
        SELECT 1
        FROM clientes
        WHERE (cpf = p_cpf OR cnpj = p_cnpj)
    ) THEN
        RAISE EXCEPTION 'Esse cliente já possui cadastro no sistema';
    ELSE
        INSERT INTO clientes (
            nome,
            email,
            celular,
            cpf,
            cnpj,
            pessoa_fiscal,
            logradouro,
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
        )
        RETURNING id_cliente INTO p_id_cliente;
    END IF;
END;
$$;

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
    p_nome_fornecedor VARCHAR(40),
    p_status status_ativo,
    p_cod_unidade INTEGER,
    p_cod_marca INTEGER,
    p_cod_grupo INTEGER,
    p_id_fornecedor INTEGER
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
        nome_fornecedor,
        status,
        cod_unidade,
        cod_marca,
        cod_grupo,
        id_fornecedor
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
        p_nome_fornecedor,
        p_status,
        p_cod_unidade,
        p_cod_marca,
        p_cod_grupo,
        p_id_fornecedor
    );
END;
$$;

CREATE PROCEDURE iniciar_sessao_caixa(
    p_data_abertura TIMESTAMP,
    p_valor_abertura DECIMAL(10,2),
    p_id_operador INTEGER,
    p_cod_caixa INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM sessoes_caixa sc, vendas v
        WHERE sc.cod_caixa = p_cod_caixa
        AND v.cod_sessao = sc.cod_sessao
        AND sc.status_sessao = 'ABERTO'
        AND v.status_venda = 'EM ABERTO'
    ) THEN
        RAISE EXCEPTION 'Não é possível criar uma nova sessão, pois há uma venda EM ABERTO no caixa atual';
    ELSIF EXISTS(
        SELECT 1
        FROM sessoes_caixa
        WHERE status_sessao = 'ABERTO'
        AND p_cod_caixa = cod_caixa
    ) THEN
        RAISE EXCEPTION 'Não é possível criar uma nova sessão, pois há uma sessão aberta';
    ELSE
        INSERT INTO sessoes_caixa (
            data_abertura,
            valor_abertura,
            valor_atual,
            id_operador,
            cod_caixa
        )
        VALUES (
            p_data_abertura,
            p_valor_abertura,
            p_valor_abertura,
            p_id_operador,
            p_cod_caixa
        );
    END IF;
END;
$$;

CREATE PROCEDURE sangria_caixa(
    p_valor DECIMAL(10,2),
    p_descricao VARCHAR(30),
    p_cod_plano_conta INTEGER,
    p_cod_sessao_caixa INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS(
        SELECT 1 FROM sessoes_caixa WHERE cod_sessao = p_cod_sessao_caixa AND status_sessao = 'ABERTO'
    ) THEN
        IF p_valor > 0 THEN
            UPDATE sessoes_caixa
            SET valor_atual = valor_atual - p_valor
            WHERE cod_sessao = p_cod_sessao_caixa;
        ELSE
            RAISE EXCEPTION 'Não são permitidos valores negativos na sangria';
        END IF;
            IF FOUND THEN
                INSERT INTO movimentacoes_caixa(
                    valor,
                    descricao,
                    cod_plano_conta,
                    cod_sessao_caixa
                )
                VALUES(
                    p_valor,
                    p_descricao,
                    p_cod_plano_conta,
                    p_cod_sessao_caixa
                );
            ELSE
                RAISE EXCEPTION 'Não foi possível registrar a movimentação pois a sangria não foi efetuada.';
            END if;
    ELSE
        RAISE EXCEPTION 'A sessão informada não existe ou não se encontra aberto';
    END IF;
END;
$$;

CREATE PROCEDURE suprimento_caixa(
    p_valor DECIMAL(10,2),
    p_descricao VARCHAR(30),
    p_cod_plano_conta INTEGER,
    p_cod_sessao_caixa INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS(
        SELECT 1 FROM sessoes_caixa WHERE cod_sessao = p_cod_sessao_caixa AND status_sessao = 'ABERTO'
    ) THEN
        IF p_valor > 0 THEN
            UPDATE sessoes_caixa
            SET valor_atual = valor_atual + p_valor
            WHERE cod_sessao = p_cod_sessao_caixa;
        ELSE
            RAISE EXCEPTION 'Não são permitidos valores negativos no suprimento';
        END IF;
            IF FOUND THEN
                INSERT INTO movimentacoes_caixa(
                    valor,
                    descricao,
                    cod_plano_conta,
                    cod_sessao_caixa
                )
                VALUES(
                    p_valor,
                    p_descricao,
                    p_cod_plano_conta,
                    p_cod_sessao_caixa
                );
            ELSE
                RAISE EXCEPTION 'Não foi possível registrar a movimentação pois o suprimento não foi efetuado.';
            END if;
    ELSE
        RAISE EXCEPTION 'A sessão informada não existe ou não se encontra aberto';
    END IF;
END;
$$;

CREATE PROCEDURE registrar_orcamento(
    p_data_hora TIMESTAMP,
    p_cpf_cliente d_cpf,
    p_cnpj_cliente d_cnpj,
    p_logradouro VARCHAR(100),
    p_bairro VARCHAR (25),
    p_numero INTEGER,
    p_complemento VARCHAR(40),
    p_cidade VARCHAR(40),
    p_estado CHAR(2),
    p_celular d_celular,
    p_telefone_fixo d_telefone_fixo,
    p_valor_total DECIMAL(10,2),
    p_forma_paga INTEGER,
    p_id_vendedor INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO orcamentos(
        data_hora,
        cpf_cliente,
        cnpj_cliente,
        logradouro,
        bairro,
        numero,
        complemento,
        cidade,
        estado,
        celular,
        telefone_fixo,
        valor_total,
        forma_paga,
        id_vendedor
    )
    VALUES(
        p_data_hora,
        p_cpf_cliente,
        p_cnpj_cliente,
        p_logradouro,
        p_bairro,
        p_numero,
        p_complemento,
        p_cidade,
        p_estado,
        p_celular,
        p_telefone_fixo,
        p_valor_total,
        p_forma_paga,
        p_id_vendedor
    );
END;
$$;

CREATE PROCEDURE registrar_itens_orcamento(
    p_nome_produto VARCHAR(150),
    p_preco_unitario DECIMAL(10,2),
    p_quantidade INTEGER,
    p_desconto_item DECIMAL(5,2),
    p_subtotal DECIMAL(10,2),
    p_cod_produto INTEGER,
    p_cod_orcamento INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO itens_orcamento(
        nome_produto,
        preco_unitario,
        quantidade,
        desconto_item,
        subtotal,
        cod_produto,
        cod_orcamento
    )
    VALUES(
        p_nome_produto,
        p_preco_unitario,
        p_quantidade,
        p_desconto_item,
        p_subtotal,
        p_cod_produto,
        p_cod_orcamento
    );
END;
$$;

-- Functions

CREATE FUNCTION calc_comissao_vendedor(
    p_cod_venda INTEGER,
    p_id_vendedor INTEGER
)
RETURNS DECIMAL (10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_comissao_vendedor INTEGER;
    v_comissao_final DECIMAL(10,2);
    v_valor_venda DECIMAL(10,2);
BEGIN
    SELECT comissao_a_vista INTO v_comissao_vendedor FROM vendedores WHere id_vendedor = p_id_vendedor;
    SELECT valor_total INTO v_valor_venda FROM vendas WHERE cod_venda = p_cod_venda;
    v_comissao_final := v_valor_venda * (v_comissao_vendedor / 100.0);
    RETURN v_comissao_final;
END;
$$;
CREATE FUNCTION f_calc_desconto_geral(
    p_cod_venda INTEGER
)
RETURNS DECIMAL(5,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_desconto_total DECIMAL(5,2);
BEGIN
    SELECT COALESCE(SUM(desconto_item * quantidade),0) INTO v_desconto_total FROM itens_venda WHERE cod_venda = p_cod_venda;
    RETURN v_desconto_total;
END;
$$;
CREATE FUNCTION f_calc_valor_total(
    p_cod_venda INTEGER
)
RETURNS DECIMAL(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total_venda DECIMAL(10,2);
BEGIN
    SELECT SUM(subtotal) INTO v_total_venda FROM itens_venda WHERE cod_venda = p_cod_venda;
    RETURN v_total_venda;
END;
$$;
CREATE FUNCTION f_total_forma_pagamento(
    p_forma_pagamento INTEGER,
    p_cod_sessao INTEGER
)
RETURNS DECIMAL (10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_valor_total DECIMAL(10,2);
BEGIN
    SELECT COALESCE(SUM(pv.valor_pago),0)
    INTO v_valor_total
    FROM pagamentos_venda pv, vendas v
    WHERE pv.forma_paga = p_forma_pagamento
    AND v.cod_venda = pv.cod_venda
    AND v.cod_sessao = p_cod_sessao
    AND v.status_venda = 'FECHADA';
    RETURN v_valor_total;
END;
$$;

CREATE FUNCTION f_procura_pagamento(
    p_forma_paga tipo_pagamento
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_cod_pagamento INTEGER;
BEGIN
    SELECT cod_pagamento
    INTO v_cod_pagamento
    FROM formas_pagamento
    WHERE tipo = p_forma_paga;
    IF FOUND THEN
        RETURN v_cod_pagamento;
    ELSE
        RAISE EXCEPTION 'Esse tipo de pagamento está incorreto ou não existe no sistema';
    END IF;
END;
$$;

CREATE FUNCTION f_calc_diferenca_sessao(
    p_cod_sessao INTEGER
)
RETURNS DECIMAL (10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_abertura DECIMAL(10,2);
    v_total_dinheiro DECIMAL(10,2);
    v_fechamento_declarado DECIMAL(10,2);
    v_diferenca DECIMAL(10,2);
    v_cod_forma_pagamento INTEGER;
BEGIN
    v_cod_forma_pagamento := f_procura_pagamento('DINHEIRO');
    v_total_dinheiro := f_total_forma_pagamento(v_cod_forma_pagamento,p_cod_sessao);
    SELECT valor_abertura, valor_fechamento_declarado
    INTO v_abertura, v_fechamento_declarado
    FROM sessoes_caixa
    WHERE cod_sessao = p_cod_sessao;
    v_diferenca := v_abertura + v_total_dinheiro - v_fechamento_declarado;
    RETURN v_diferenca;
END;
$$;

-- Triggers

CREATE FUNCTION f_calc_subtotal()
RETURNS TRIGGER
AS $$
DECLARE
     v_subtotal DECIMAL(10,2);
BEGIN
    v_subtotal := (NEW.preco_unitario - NEW.desconto_item) * NEW.quantidade;
    NEW.subtotal := v_subtotal;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER tg_atualizar_subtotal
BEFORE INSERT OR UPDATE ON itens_venda
FOR EACH ROW
EXECUTE FUNCTION f_calc_subtotal();
CREATE FUNCTION f_atualizar_estoque()
RETURNS TRIGGER
AS $$
DECLARE
     v_qtd_atual INTEGER;
     v_status_venda VARCHAR(9);
BEGIN
    SELECT status_venda
    INTO v_status_venda
    FROM vendas v
    WHERE NEW.cod_venda = v.cod_venda;
    IF v_status_venda IN ('CANCELADA','EM ABERTO')
    THEN
       RAISE EXCEPTION 'A VENDA ESTÁ EM ABERTO OU CANCELADA';
    ELSE
      SELECT estoque_atual
      INTO v_qtd_atual
      FROM produtos p
      WHERE NEW.cod_produto = p.cod_produto;
      UPDATE produtos p
      SET estoque_atual = v_qtd_atual - NEW.quantidade
      WHERE NEW.cod_produto = p.cod_produto;
      RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_atualizar_estoque
AFTER INSERT ON itens_venda
FOR EACH ROW
EXECUTE FUNCTION f_atualizar_estoque();

-- Users | Roles

CREATE USER admin WITH PASSWORD 'said_admin1';
CREATE USER operador WITH PASSWORD 'said_op1';
GRANT CONNECT ON DATABASE said_db TO admin, operador;
GRANT USAGE ON SCHEMA public TO admin, operador;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;
REVOKE DELETE ON formas_pagamento FROM admin;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin;
GRANT SELECT ON produtos, formas_pagamento, clientes, recibos TO operador;
GRANT INSERT ON vendas, itens_venda, clientes, recibos TO operador;
GRANT UPDATE ON sessoes_caixa TO operador;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO operador;
GRANT EXECUTE ON ALL ROUTINES IN SCHEMA public TO operador;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO operador;