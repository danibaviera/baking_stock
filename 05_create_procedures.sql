-- ========================================
-- STORED PROCEDURES
-- ========================================

USE EstoquePadaria;
GO

-- Procedure: Registrar Entrada de Produto
CREATE PROCEDURE sp_RegistrarEntrada
    @id_produto INT,
    @numero_lote VARCHAR(50),
    @id_fornecedor INT,
    @quantidade DECIMAL(10,2),
    @data_validade DATE,
    @preco_compra DECIMAL(10,2),
    @id_usuario INT,
    @observacao TEXT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        -- Inserir lote
        INSERT INTO Lotes (id_produto, numero_lote, id_fornecedor, data_validade, 
                          quantidade_inicial, quantidade_atual, preco_compra, status)
        VALUES (@id_produto, @numero_lote, @id_fornecedor, @data_validade,
                @quantidade, @quantidade, @preco_compra, 'ATIVO');
        
        DECLARE @id_lote INT = SCOPE_IDENTITY();
        
        -- Registrar movimentação
        INSERT INTO Movimentacoes (id_produto, id_lote, id_usuario, tipo_movimentacao, 
                                   quantidade, motivo, observacao)
        VALUES (@id_produto, @id_lote, @id_usuario, 'ENTRADA', 
                @quantidade, 'Entrada de novo lote', @observacao);
        
        COMMIT TRANSACTION;
        SELECT 'Entrada registrada com sucesso!' AS Mensagem, @id_lote AS ID_Lote;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS Erro;
    END CATCH
END;
GO

-- Procedure: Registrar Saída de Produto
CREATE PROCEDURE sp_RegistrarSaida
    @id_produto INT,
    @quantidade DECIMAL(10,2),
    @id_usuario INT,
    @motivo VARCHAR(200) = 'Consumo na produção',
    @observacao TEXT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        -- Verificar se há estoque suficiente
        DECLARE @estoque_atual DECIMAL(10,2);
        SELECT @estoque_atual = estoque_atual FROM Produtos WHERE id_produto = @id_produto;
        
        IF @estoque_atual < @quantidade
        BEGIN
            RAISERROR('Estoque insuficiente para realizar a saída', 16, 1);
            RETURN;
        END
        
        -- Buscar lote mais antigo com estoque (FIFO)
        DECLARE @id_lote INT;
        SELECT TOP 1 @id_lote = id_lote
        FROM Lotes
        WHERE id_produto = @id_produto 
          AND quantidade_atual > 0 
          AND status = 'ATIVO'
        ORDER BY data_validade ASC;
        
        -- Registrar movimentação
        INSERT INTO Movimentacoes (id_produto, id_lote, id_usuario, tipo_movimentacao, 
                                   quantidade, motivo, observacao)
        VALUES (@id_produto, @id_lote, @id_usuario, 'SAIDA', 
                @quantidade, @motivo, @observacao);
        
        COMMIT TRANSACTION;
        SELECT 'Saída registrada com sucesso!' AS Mensagem;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS Erro;
    END CATCH
END;
GO

-- Procedure: Descartar Produto Vencido
CREATE PROCEDURE sp_DescartarProdutoVencido
    @id_lote INT,
    @id_usuario INT,
    @motivo VARCHAR(200) = 'Produto vencido'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @id_produto INT, @quantidade DECIMAL(10,2);
        
        SELECT @id_produto = id_produto, @quantidade = quantidade_atual
        FROM Lotes
        WHERE id_lote = @id_lote;
        
        IF @quantidade > 0
        BEGIN
            -- Registrar descarte
            INSERT INTO Movimentacoes (id_produto, id_lote, id_usuario, tipo_movimentacao, 
                                       quantidade, motivo)
            VALUES (@id_produto, @id_lote, @id_usuario, 'DESCARTE', 
                    @quantidade, @motivo);
            
            -- Atualizar status do lote
            UPDATE Lotes
            SET status = 'DESCARTADO', quantidade_atual = 0
            WHERE id_lote = @id_lote;
        END
        
        COMMIT TRANSACTION;
        SELECT 'Produto descartado com sucesso!' AS Mensagem;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS Erro;
    END CATCH
END;
GO

-- Procedure: Relatório de Produtos com Estoque Baixo
CREATE PROCEDURE sp_RelatorioEstoqueBaixo
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        p.id_produto,
        p.nome_produto,
        c.nome_categoria,
        p.estoque_atual,
        p.estoque_minimo,
        u.sigla AS unidade,
        CAST(((p.estoque_atual / NULLIF(p.estoque_minimo, 0)) * 100) AS DECIMAL(5,2)) AS percentual_estoque,
        CASE 
            WHEN p.estoque_atual = 0 THEN 'ZERADO'
            WHEN p.estoque_atual <= (p.estoque_minimo * 0.5) THEN 'CRÍTICO'
            WHEN p.estoque_atual <= p.estoque_minimo THEN 'BAIXO'
            ELSE 'NORMAL'
        END AS situacao
    FROM Produtos p
    INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
    INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
    WHERE p.estoque_atual <= p.estoque_minimo
      AND p.ativo = 1
    ORDER BY 
        CASE 
            WHEN p.estoque_atual = 0 THEN 1
            WHEN p.estoque_atual <= (p.estoque_minimo * 0.5) THEN 2
            ELSE 3
        END,
        p.estoque_atual ASC;
END;
GO

-- Procedure: Relatório de Produtos Vencendo
CREATE PROCEDURE sp_RelatorioProdutosVencendo
    @dias INT = 7
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        l.id_lote,
        l.numero_lote,
        p.nome_produto,
        c.nome_categoria,
        l.quantidade_atual,
        u.sigla AS unidade,
        l.data_validade,
        DATEDIFF(day, GETDATE(), l.data_validade) AS dias_ate_vencimento,
        f.nome_fornecedor,
        CASE 
            WHEN DATEDIFF(day, GETDATE(), l.data_validade) <= 0 THEN 'VENCIDO'
            WHEN DATEDIFF(day, GETDATE(), l.data_validade) <= 3 THEN 'URGENTE'
            ELSE 'ATENÇÃO'
        END AS prioridade
    FROM Lotes l
    INNER JOIN Produtos p ON l.id_produto = p.id_produto
    INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
    INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
    INNER JOIN Fornecedores f ON l.id_fornecedor = f.id_fornecedor
    WHERE DATEDIFF(day, GETDATE(), l.data_validade) <= @dias
      AND l.quantidade_atual > 0
      AND l.status IN ('ATIVO', 'VENCIDO')
    ORDER BY l.data_validade ASC;
END;
GO

-- Procedure: Relatório de Produtos Mais Consumidos
CREATE PROCEDURE sp_RelatorioProdutosMaisConsumidos
    @data_inicio DATETIME = NULL,
    @data_fim DATETIME = NULL,
    @top INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @data_inicio IS NULL SET @data_inicio = DATEADD(month, -1, GETDATE());
    IF @data_fim IS NULL SET @data_fim = GETDATE();
    
    SELECT TOP (@top)
        p.id_produto,
        p.nome_produto,
        c.nome_categoria,
        SUM(m.quantidade) AS total_consumido,
        u.sigla AS unidade,
        COUNT(m.id_movimentacao) AS numero_movimentacoes,
        AVG(m.quantidade) AS media_por_movimentacao
    FROM Movimentacoes m
    INNER JOIN Produtos p ON m.id_produto = p.id_produto
    INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
    INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
    WHERE m.tipo_movimentacao = 'SAIDA'
      AND m.data_movimentacao BETWEEN @data_inicio AND @data_fim
    GROUP BY p.id_produto, p.nome_produto, c.nome_categoria, u.sigla
    ORDER BY total_consumido DESC;
END;
GO

-- Procedure: Calcular Desperdício
CREATE PROCEDURE sp_RelatorioDesperdicio
    @data_inicio DATETIME = NULL,
    @data_fim DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    IF @data_inicio IS NULL SET @data_inicio = DATEADD(month, -1, GETDATE());
    IF @data_fim IS NULL SET @data_fim = GETDATE();
    
    SELECT 
        p.id_produto,
        p.nome_produto,
        c.nome_categoria,
        SUM(m.quantidade) AS total_descartado,
        u.sigla AS unidade,
        SUM(m.quantidade * p.preco_unitario) AS valor_desperdicado,
        COUNT(DISTINCT m.id_lote) AS lotes_descartados,
        STRING_AGG(m.motivo, '; ') AS motivos
    FROM Movimentacoes m
    INNER JOIN Produtos p ON m.id_produto = p.id_produto
    INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
    INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
    WHERE m.tipo_movimentacao = 'DESCARTE'
      AND m.data_movimentacao BETWEEN @data_inicio AND @data_fim
    GROUP BY p.id_produto, p.nome_produto, c.nome_categoria, u.sigla
    ORDER BY valor_desperdicado DESC;
END;
GO

-- Procedure: Monitorar Performance do Banco
CREATE PROCEDURE sp_MonitorarPerformance
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Tamanho do banco de dados
    INSERT INTO MonitoramentoPerformance (tipo_metrica, valor_metrica, descricao)
    SELECT 
        'TAMANHO_DB',
        SUM(size * 8 / 1024.0),
        'Tamanho do banco de dados em MB'
    FROM sys.master_files
    WHERE database_id = DB_ID('EstoquePadaria');
    
    -- Número de conexões ativas
    INSERT INTO MonitoramentoPerformance (tipo_metrica, valor_metrica, descricao)
    SELECT 
        'CONEXOES_ATIVAS',
        COUNT(*),
        'Número de conexões ativas no banco'
    FROM sys.dm_exec_sessions
    WHERE database_id = DB_ID('EstoquePadaria');
    
    -- Contagem de registros por tabela principal
    INSERT INTO MonitoramentoPerformance (tipo_metrica, valor_metrica, descricao)
    VALUES 
        ('TOTAL_PRODUTOS', (SELECT COUNT(*) FROM Produtos), 'Total de produtos cadastrados'),
        ('TOTAL_LOTES', (SELECT COUNT(*) FROM Lotes), 'Total de lotes registrados'),
        ('TOTAL_MOVIMENTACOES', (SELECT COUNT(*) FROM Movimentacoes), 'Total de movimentações'),
        ('TOTAL_ALERTAS_ATIVOS', (SELECT COUNT(*) FROM Alertas WHERE resolvido = 0), 'Alertas não resolvidos');
    
    SELECT 'Métricas de performance coletadas com sucesso!' AS Mensagem;
END;
GO

-- Procedure: Resolver Alerta
CREATE PROCEDURE sp_ResolverAlerta
    @id_alerta INT,
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE Alertas
    SET resolvido = 1,
        data_resolucao = GETDATE(),
        id_usuario_resolucao = @id_usuario
    WHERE id_alerta = @id_alerta;
    
    SELECT 'Alerta resolvido com sucesso!' AS Mensagem;
END;
GO

PRINT 'Procedures criadas com sucesso!';
GO
