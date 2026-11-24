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

CREATE TABLE formas_pagamento (
    cod_pagamento SERIAL PRIMARY KEY,
    descricao VARCHAR(15) NOT NULL,
    tipo tipo_pagamento NOT NULL,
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
    cpf d_cpf,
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
    logradouro VARCHAR(100) NOT NULL,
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
CREATE TABLE recibos(
    cod_recibo SERIAL PRIMARY KEY,
    valor_extenso VARCHAR(50),
    valor_numerico DECIMAL(10,2),
    data_emissao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    recebido_de VARCHAR(150),
    assunto_referente VARCHAR(150),
    id_operador INTEGER NOT NULL REFERENCES operadores(id_operador)
);

CREATE TABLE operadores (
    id_operador SERIAL PRIMARY KEY,
    nome VARCHAR(40) NOT NULL,
    comissao INTEGER NOT NULL,
    status status_ativo NOT NULL,
    id_funcionario INTEGER NOT NULL REFERENCES funcionarios(id_funcionario)
); -- quando excluir um vendedor, ele não pode sumir da tabela de VENDAS e nem quando excluir uma venda, o vendedor não pode sumir
-- deixei o status_ativo em vendedor porque caso ele entre de férias, é bom que ele saia da lista de opções no PDV. 
-- ou então se ele for afastado, etc.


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
    forma_paga INTEGER REFERENCES formas_pagamento(cod_pagamento) ON DELETE SET NULL,
    id_vendedor INTEGER NOT NULL REFERENCES vendedores(id_vendedor)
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

CREATE TABLE vendas (
    cod_venda SERIAL PRIMARY KEY,
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status_venda status_venda NOT NULL,
    nome_cliente VARCHAR(40) NOT NULL,
    nome_vendedor VARCHAR(40) NOT NULL,
    desconto_geral DECIMAL (10,2),
    valor_total DECIMAL (10,2),
    forma_paga INTEGER REFERENCES formas_pagamento(cod_pagamento) ON DELETE SET NULL,
    cod_sessao INTEGER NOT NULL REFERENCES sessoes_caixa(cod_sessao),
    id_cliente INTEGER REFERENCES clientes(id_cliente) ON DELETE SET NULL,
    id_vendedor INTEGER REFERENCES vendedores(id_vendedor) ON DELETE SET NULL
); -- Explicação sobre as colunas nome_cliente e nome_vendedor: observei que caso haja a exclusão do registro
-- de um vendedor ou cliente, a tabela vendas pode ficar com os campos id_cliente e id_vendedor desfalcados. 
-- Para solucionar isso e permitir a exclusão (o que pode evitar um acumulo desnecessário de 
--armazenamento, diferente do caso de utilizar apenas um campo de STATUS em cada tabela), 
--eu adicionei os campos nome_vendedor e nome_cliente para preservar esses dados que 
--são importantes para o registro de venda.    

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

-- CONSULTAS

-- 1- Todas os pedidos de um cliente x em determinado período de tempo, de forma decrescente
SELECT c.nome, v.id_cliente, v.status_venda, v.data_venda
FROM clientes c
JOIN vendas v
ON c.id_cliente = v.id_cliente
WHERE v.status_venda = 'FECHADA'
AND c.nome = 'Claúdio Gusmão Filho'
AND v.data_venda BETWEEN '2025-01-02' AND '2026-01-02';

-- 2 - Quais os clientes com maior valor total (em R$) de vendas em um determinado período?
SELECT c.nome, v.id_cliente, v.status_venda, iv.subtotal, v.data_venda
FROM clientes c
join vendas v
on c.id_cliente = v.id_cliente 
join itens_venda iv
on v.id_venda = iv.id_venda
where v.status_venda = 'FECHADA'
and v.data_venda between '2025-01-01' and '2026-12-30'
order by iv.subtotal desc;

-- 3 - -- Quais os dados básicos de cada operador e a quantidade de vendas que já registrou?
SELECT op.id_operador, op.nome, COUNT(v.id_venda) AS quantidade_vendas
FROM operadores op
JOIN sessoes_caixa sc 
ON op.id_operador = sc.id_operador
JOIN vendas v
ON sc.cod_sessao = v.cod_sessao
GROUP BY op.id_operador, op.nome;

-- 4 - Quais os produtos de cada venda e os seus fornecedores? 
SELECT iv.id_venda, p.cod_produto, p.descricao, f.nome
FROM itens_venda iv
JOIN produtos p
ON iv.cod_produto = p.cod_produto
JOIN fornecedores f
ON p.id_fornecedor = f.id_fornecedor;

-- 5 - Quais os produtos com maior índice de compras?
SELECT p.cod_produto, p.descricao, SUM(iv.quantidade) AS quantidade_total
FROM produtos p
JOIN itens_venda iv
ON p.cod_produto = iv.cod_produto
GROUP BY p.cod_produto, p.descricao
ORDER BY quantidade_total DESC;

-- VIEWS

-- 1 - A view comissoes_vendedores seleciona dados básicos dos vendedores e suas comissões de acordo
--com as vendas em que teve participação, do maior para o menor (decrescente). A View inclui um cálculo do valor 
--de comissão cadastrado no perfil do vendedor, em cima do montate total da venda em que há o registro de seu id_vendedor.
CREATE VIEW comissoes_vendedores AS 
SELECT vend.id_vendedor, vend.nome_vendedor, v.cod_venda, SUM(v.valor_total) AS montante_vendas, 
vend.comissao_a_vista, '%' AS operador_comissao, SUM(v.valor_total) * (vend.comissao_a_vista/100.0) as comissao_total
FROM vendedores vend 
INNER JOIN vendas v
ON vend.id_vendedor = v.id_vendedor 
GROUP BY vend.id_vendedor, vend.nome_vendedor, v.cod_venda, vend.comissao_a_vista, operador_comissao
ORDER BY montante_vendas DESC;

-- 2 --- A View sessoes_operadores serve para apresentar as sessões iniciadas e os seus respectivos operadores. 
-- A fim de fornecer dados para auditoria do fluxo de caixa e identificar quem era o responsável pelo caixa
-- caso haja algum incosistência entre o valor de abertura de caixa, o valor declarado e o valor calculado. 
CREATE VIEW sessoes_operadores AS
SELECT s.cod_caixa, s.cod_sessao, s.id_operador, o.nome, 
s.valor_fechamento_declarado, s.valor_fechamento_calculado, s.diferenca, s.data_abertura,
s.data_fechamento
FROM sessoes_caixa s
JOIN caixa_geral c
ON s.cod_caixa = c.cod_caixa
JOIN operadores o
ON o.id_operador = s.id_operador;

-- 3 - A view vendas_detalhadas fornece um relatório mais detalhado sobre uma venda. Além de seus dados básicos, 
-- é apresentado o vendedor, o nome do cliente e o caixa em que foi efetuada. 
CREATE VIEW vendas_detalhadas AS
SELECT v.cod_venda, v.status_venda, fp.descricao, 
v.desconto_geral, v.valor_total, v.nome_cliente, 
v.nome_vendedor, v.data_hora, cg.cod_caixa, cg.descricao AS titulo_caixa
FROM vendas v
JOIN formas_pagamento fp
ON v.forma_paga = fp.cod_pagamento
JOIN sessoes_caixa sc 
ON v.cod_sessao = sc.cod_sessao
JOIN caixa_geral cg
ON sc.cod_caixa = cg.cod_caixa;

-- CREATE VIEW vendas_e_itens AS
-- SELECT v.cod_venda, iv.cod_item, iv.nome_produto, iv.preco_unitario, iv.quantidade, 
-- iv.quantidade * iv.preco_unitario AS subtotal
-- FROM vendas v
-- INNER JOIN itens_venda iv
-- ON v.cod_venda = iv.cod_venda;

-- SELECT * FROM vendas_e_itens;


-- Stored Procedures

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


-- 1 - A SP cadastrar_funcionario recebe os parâmetros básicos do cadastro de um funcionário, verifica se já
--existe uma cadastro parao cpf informado nos parâmetros e ao ser finalizada,
-- retorna o id do funcionário, o que é útil para futuros feedbacks no sistema. 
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
    

-- 2 - A SP cadastrar_cliente tem a função de realizar o registro de um cliente e retornar o seu id, a fim
-- de fornecer um feedback de finalização.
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
END; 
$$;

-- 3 - A SP cadastrar_produtos recebe os parâmetros básicos de um produto e realiza o seu cadastro,
-- considerando o cálculo de campos como o valor de custo de acordo com o preço de compra e o custo em porcentagem 
-- e o valor de venda, que é calculado a partir do valor de custo e o lucro declarado no cadastro. Além disso,
-- a procedure preenche os campos de descricao_unidade, descricao_grupo e descricao_marca, que foram criados
-- para preservar os dados de suas respectivas FK (cod_unidade, cod_grupo e cod_marca). Assim, mesmo que um desses
-- seja excluído de sua tabela original, o cadastro do produto não sofre perdas de dados. 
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

-- 4 - A procedure iniciar_sessao_caixa refere-se ao procedimento de abrir uma nova sessão de um caixa. Essa operação é
-- feita normalmente por um perfil do tipo Operador e uma nova sessão só poderá ser iniciada caso não exista nenhuma venda
-- com status em aberto atrelada à sessão atual, de acordo com as regras de negócio. 
CREATE PROCEDURE iniciar_sessao_caixa(
    p_data_abertura TIMESTAMP,
    p_data_fechamento TIMESTAMP,
    p_valor_abertura DECIMAL(10,2),
    p_valor_fechamento_declarado DECIMAL(10,2),
    p_valor_fechamento_calculado DECIMAL(10,2),
    p_diferenca DECIMAL(10,2),
    p_status_sessao status_sessao,
    p_id_operador INTEGER,
    p_cod_caixa INTEGER   
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- IDENTIFICAR VENDA EM ABERTO
    IF EXISTS (
        SELECT 1 
        FROM sessoes_caixa sc, vendas v 
        WHERE sc.cod_caixa = p_cod_caixa 
        AND v.cod_sessao = sc.cod_sessao
        AND sc.status_sessao = 'ABERTO'
        AND v.status_venda = 'EM ABERTO'
    ) THEN
        RAISE EXCEPTION 'Não é possível criar uma nova sessão, pois há uma venda EM ABERTO no caixa atual';
    ELSE
        INSERT INTO sessoes_caixa (
            data_abertura,
            data_fechamento,
            valor_abertura,
            valor_fechamento_declarado,
            valor_fechamento_calculado,
            diferenca,
            status_sessao,
            id_operador,
            cod_caixa  
        )
        VALUES (
            p_data_abertura,
            p_data_fechamento,
            p_valor_abertura,
            p_valor_fechamento_declarado,
            p_valor_fechamento_calculado,
            p_diferenca,
            p_status_sessao,
            p_id_operador,
            p_cod_caixa  
        );
    END IF;  
END;
$$;


-- FUNCTIONS

-- 1 - A function calc_comissao_vendedor realiza o cálculo das comissões de um vendedor numa respectiva venda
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

-- 2 - Essa function tem como objetivo calcular o subtotal de um item_venda, considerando seu preço unitário e eventuais
-- descontos em cada item

CREATE FUNCTION calc_subtotal(
    p_cod_item INTEGER
)
RETURNS DECIMAL(10,2)
LANGUAGE plpgsql    
AS $$
DECLARE
    v_quantidade INTEGER;
    v_preco_unitario DECIMAL(10,2);
    v_desconto_item DECIMAL(10,2);
    v_subtotal DECIMAL (10,2);
    v_desconto_aplicado DECIMAL(10,2);
BEGIN
    SELECT quantidade INTO v_quantidade FROM itens_venda WHERE cod_item = p_cod_item;
    SELECT preco_unitario INTO v_preco_unitario FROM itens_venda WHERE cod_item = p_cod_item;
    SELECT desconto_item INTO  v_desconto_item FROM itens_venda WHERE cod_item = p_cod_item;

    v_desconto_aplicado := v_preco_unitario - ((v_desconto_item / 100.0) * v_preco_unitario );
    v_subtotal := v_desconto_aplicado * v_quantidade;

    RETURN v_subtotal;
END;
$$;


-- TRIGGERS



