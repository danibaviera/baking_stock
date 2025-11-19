-- ========================================
-- CRIAÇÃO DAS TABELAS
-- ========================================

USE EstoquePadaria;
GO

-- Tabela de Categorias de Produtos
CREATE TABLE Categorias (
    id_categoria INT IDENTITY(1,1) PRIMARY KEY,
    nome_categoria VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(200),
    ativo BIT DEFAULT 1 NOT NULL,
    data_criacao DATETIME DEFAULT GETDATE() NOT NULL
);
GO

-- Tabela de Fornecedores
CREATE TABLE Fornecedores (
    id_fornecedor INT IDENTITY(1,1) PRIMARY KEY,
    nome_fornecedor VARCHAR(100) NOT NULL,
    cnpj VARCHAR(18) UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100),
    endereco VARCHAR(200),
    ativo BIT DEFAULT 1 NOT NULL,
    data_cadastro DATETIME DEFAULT GETDATE() NOT NULL,
    CONSTRAINT CHK_Email CHECK (email LIKE '%@%.%')
);
GO

-- Tabela de Unidades de Medida
CREATE TABLE UnidadesMedida (
    id_unidade INT IDENTITY(1,1) PRIMARY KEY,
    sigla VARCHAR(10) NOT NULL UNIQUE,
    descricao VARCHAR(50) NOT NULL,
    CONSTRAINT CHK_Sigla CHECK (LEN(sigla) > 0)
);
GO

-- Tabela de Produtos
CREATE TABLE Produtos (
    id_produto INT IDENTITY(1,1) PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    id_categoria INT NOT NULL,
    id_unidade INT NOT NULL,
    estoque_minimo DECIMAL(10,2) NOT NULL DEFAULT 0,
    estoque_atual DECIMAL(10,2) NOT NULL DEFAULT 0,
    estoque_maximo DECIMAL(10,2) NOT NULL DEFAULT 1000,
    preco_unitario DECIMAL(10,2) NOT NULL DEFAULT 0,
    dias_validade INT NOT NULL DEFAULT 180,
    ativo BIT DEFAULT 1 NOT NULL,
    data_cadastro DATETIME DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Produto_Categoria FOREIGN KEY (id_categoria) REFERENCES Categorias(id_categoria),
    CONSTRAINT FK_Produto_Unidade FOREIGN KEY (id_unidade) REFERENCES UnidadesMedida(id_unidade),
    CONSTRAINT CHK_Estoque_Positivo CHECK (estoque_atual >= 0),
    CONSTRAINT CHK_Estoque_Minimo CHECK (estoque_minimo >= 0),
    CONSTRAINT CHK_Estoque_Maximo CHECK (estoque_maximo > estoque_minimo),
    CONSTRAINT CHK_Preco_Positivo CHECK (preco_unitario >= 0),
    CONSTRAINT CHK_Dias_Validade CHECK (dias_validade > 0),
    CONSTRAINT UQ_Produto_Categoria UNIQUE (nome_produto, id_categoria)
);
GO

-- Tabela de Lotes (rastreamento de validade)
CREATE TABLE Lotes (
    id_lote INT IDENTITY(1,1) PRIMARY KEY,
    id_produto INT NOT NULL,
    numero_lote VARCHAR(50) NOT NULL UNIQUE,
    id_fornecedor INT NOT NULL,
    data_entrada DATETIME DEFAULT GETDATE() NOT NULL,
    data_validade DATE NOT NULL,
    quantidade_inicial DECIMAL(10,2) NOT NULL,
    quantidade_atual DECIMAL(10,2) NOT NULL,
    preco_compra DECIMAL(10,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) DEFAULT 'ATIVO' NOT NULL,
    CONSTRAINT FK_Lote_Produto FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto),
    CONSTRAINT FK_Lote_Fornecedor FOREIGN KEY (id_fornecedor) REFERENCES Fornecedores(id_fornecedor),
    CONSTRAINT CHK_Quantidade_Lote CHECK (quantidade_atual >= 0 AND quantidade_atual <= quantidade_inicial),
    CONSTRAINT CHK_Data_Validade CHECK (data_validade > data_entrada),
    CONSTRAINT CHK_Status_Lote CHECK (status IN ('ATIVO', 'VENCIDO', 'DESCARTADO', 'ESGOTADO'))
);
GO

-- Tabela de Usuários (para auditoria)
CREATE TABLE Usuarios (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    nome_usuario VARCHAR(100) NOT NULL,
    login VARCHAR(50) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL,
    tipo_usuario VARCHAR(20) DEFAULT 'OPERADOR' NOT NULL,
    ativo BIT DEFAULT 1 NOT NULL,
    data_criacao DATETIME DEFAULT GETDATE() NOT NULL,
    CONSTRAINT CHK_Tipo_Usuario CHECK (tipo_usuario IN ('ADMIN', 'GESTOR', 'OPERADOR', 'CHEF')),
    CONSTRAINT CHK_Email_Usuario CHECK (email LIKE '%@%.%')
);
GO

-- Tabela de Movimentações de Estoque
CREATE TABLE Movimentacoes (
    id_movimentacao INT IDENTITY(1,1) PRIMARY KEY,
    id_produto INT NOT NULL,
    id_lote INT NULL,
    id_usuario INT NOT NULL,
    tipo_movimentacao VARCHAR(20) NOT NULL,
    quantidade DECIMAL(10,2) NOT NULL,
    data_movimentacao DATETIME DEFAULT GETDATE() NOT NULL,
    motivo VARCHAR(200),
    observacao TEXT,
    CONSTRAINT FK_Movimentacao_Produto FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto),
    CONSTRAINT FK_Movimentacao_Lote FOREIGN KEY (id_lote) REFERENCES Lotes(id_lote),
    CONSTRAINT FK_Movimentacao_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario),
    CONSTRAINT CHK_Tipo_Movimentacao CHECK (tipo_movimentacao IN ('ENTRADA', 'SAIDA', 'AJUSTE', 'DESCARTE', 'DEVOLUCAO')),
    CONSTRAINT CHK_Quantidade_Mov CHECK (quantidade != 0)
);
GO

-- Tabela de Alertas
CREATE TABLE Alertas (
    id_alerta INT IDENTITY(1,1) PRIMARY KEY,
    id_produto INT NULL,
    id_lote INT NULL,
    tipo_alerta VARCHAR(30) NOT NULL,
    mensagem VARCHAR(500) NOT NULL,
    nivel_criticidade VARCHAR(20) DEFAULT 'MEDIO' NOT NULL,
    data_alerta DATETIME DEFAULT GETDATE() NOT NULL,
    resolvido BIT DEFAULT 0 NOT NULL,
    data_resolucao DATETIME NULL,
    id_usuario_resolucao INT NULL,
    CONSTRAINT FK_Alerta_Produto FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto),
    CONSTRAINT FK_Alerta_Lote FOREIGN KEY (id_lote) REFERENCES Lotes(id_lote),
    CONSTRAINT FK_Alerta_Usuario FOREIGN KEY (id_usuario_resolucao) REFERENCES Usuarios(id_usuario),
    CONSTRAINT CHK_Tipo_Alerta CHECK (tipo_alerta IN ('ESTOQUE_BAIXO', 'ESTOQUE_CRITICO', 'PRODUTO_VENCENDO', 'PRODUTO_VENCIDO', 'ESTOQUE_ZERADO')),
    CONSTRAINT CHK_Nivel_Criticidade CHECK (nivel_criticidade IN ('BAIXO', 'MEDIO', 'ALTO', 'CRITICO'))
);
GO

-- Tabela de Log de Auditoria
CREATE TABLE LogAuditoria (
    id_log INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario INT NOT NULL,
    tabela_afetada VARCHAR(50) NOT NULL,
    tipo_operacao VARCHAR(20) NOT NULL,
    registro_id INT,
    dados_anteriores TEXT,
    dados_novos TEXT,
    data_operacao DATETIME DEFAULT GETDATE() NOT NULL,
    ip_usuario VARCHAR(50),
    CONSTRAINT FK_Log_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario),
    CONSTRAINT CHK_Tipo_Operacao CHECK (tipo_operacao IN ('INSERT', 'UPDATE', 'DELETE'))
);
GO

-- Tabela de Monitoramento de Performance
CREATE TABLE MonitoramentoPerformance (
    id_monitor INT IDENTITY(1,1) PRIMARY KEY,
    tipo_metrica VARCHAR(50) NOT NULL,
    valor_metrica DECIMAL(18,2),
    descricao VARCHAR(200),
    data_coleta DATETIME DEFAULT GETDATE() NOT NULL
);
GO

PRINT 'Tabelas criadas com sucesso!';
GO
