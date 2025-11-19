-- ========================================
-- TRIGGERS PARA AUTOMAÇÃO
-- ========================================

USE EstoquePadaria;
GO

-- Trigger: Atualizar estoque do produto quando houver movimentação
CREATE TRIGGER trg_AtualizarEstoque
ON Movimentacoes
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @id_produto INT, @quantidade DECIMAL(10,2), @tipo VARCHAR(20), @id_lote INT;
    
    SELECT @id_produto = id_produto, 
           @quantidade = quantidade, 
           @tipo = tipo_movimentacao,
           @id_lote = id_lote
    FROM inserted;
    
    -- Atualizar estoque do produto
    IF @tipo IN ('ENTRADA', 'DEVOLUCAO')
    BEGIN
        UPDATE Produtos 
        SET estoque_atual = estoque_atual + @quantidade
        WHERE id_produto = @id_produto;
    END
    ELSE IF @tipo IN ('SAIDA', 'DESCARTE')
    BEGIN
        UPDATE Produtos 
        SET estoque_atual = estoque_atual - @quantidade
        WHERE id_produto = @id_produto;
    END
    ELSE IF @tipo = 'AJUSTE'
    BEGIN
        -- Para ajuste, a quantidade pode ser positiva ou negativa
        UPDATE Produtos 
        SET estoque_atual = estoque_atual + @quantidade
        WHERE id_produto = @id_produto;
    END
    
    -- Atualizar quantidade do lote se especificado
    IF @id_lote IS NOT NULL
    BEGIN
        IF @tipo IN ('SAIDA', 'DESCARTE')
        BEGIN
            UPDATE Lotes
            SET quantidade_atual = quantidade_atual - ABS(@quantidade)
            WHERE id_lote = @id_lote;
            
            -- Marcar lote como ESGOTADO se zerou
            UPDATE Lotes
            SET status = 'ESGOTADO'
            WHERE id_lote = @id_lote AND quantidade_atual = 0;
        END
    END
END;
GO

-- Trigger: Gerar alertas de estoque baixo
CREATE TRIGGER trg_AlertaEstoqueBaixo
ON Produtos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Alerta de estoque baixo (entre mínimo e crítico)
    INSERT INTO Alertas (id_produto, tipo_alerta, mensagem, nivel_criticidade)
    SELECT 
        i.id_produto,
        'ESTOQUE_BAIXO',
        'Produto ' + i.nome_produto + ' está com estoque baixo: ' + 
        CAST(i.estoque_atual AS VARCHAR) + ' ' + u.sigla,
        'MEDIO'
    FROM inserted i
    INNER JOIN UnidadesMedida u ON i.id_unidade = u.id_unidade
    WHERE i.estoque_atual <= i.estoque_minimo 
      AND i.estoque_atual > (i.estoque_minimo * 0.5)
      AND i.estoque_atual < (SELECT estoque_atual FROM deleted WHERE id_produto = i.id_produto)
      AND NOT EXISTS (
          SELECT 1 FROM Alertas a 
          WHERE a.id_produto = i.id_produto 
            AND a.tipo_alerta = 'ESTOQUE_BAIXO' 
            AND a.resolvido = 0
      );
    
    -- Alerta de estoque crítico (abaixo de 50% do mínimo)
    INSERT INTO Alertas (id_produto, tipo_alerta, mensagem, nivel_criticidade)
    SELECT 
        i.id_produto,
        'ESTOQUE_CRITICO',
        'CRÍTICO! Produto ' + i.nome_produto + ' está com estoque crítico: ' + 
        CAST(i.estoque_atual AS VARCHAR) + ' ' + u.sigla,
        'CRITICO'
    FROM inserted i
    INNER JOIN UnidadesMedida u ON i.id_unidade = u.id_unidade
    WHERE i.estoque_atual <= (i.estoque_minimo * 0.5)
      AND i.estoque_atual < (SELECT estoque_atual FROM deleted WHERE id_produto = i.id_produto)
      AND NOT EXISTS (
          SELECT 1 FROM Alertas a 
          WHERE a.id_produto = i.id_produto 
            AND a.tipo_alerta = 'ESTOQUE_CRITICO' 
            AND a.resolvido = 0
      );
    
    -- Alerta de estoque zerado
    INSERT INTO Alertas (id_produto, tipo_alerta, mensagem, nivel_criticidade)
    SELECT 
        i.id_produto,
        'ESTOQUE_ZERADO',
        'URGENTE! Produto ' + i.nome_produto + ' está com estoque zerado!',
        'CRITICO'
    FROM inserted i
    WHERE i.estoque_atual = 0
      AND (SELECT estoque_atual FROM deleted WHERE id_produto = i.id_produto) > 0
      AND NOT EXISTS (
          SELECT 1 FROM Alertas a 
          WHERE a.id_produto = i.id_produto 
            AND a.tipo_alerta = 'ESTOQUE_ZERADO' 
            AND a.resolvido = 0
      );
END;
GO

-- Trigger: Alertas de produtos vencendo/vencidos
CREATE TRIGGER trg_AlertaValidade
ON Lotes
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @dias_alerta INT = 7; -- Alertar quando faltar 7 dias ou menos
    
    -- Alerta de produto vencendo
    INSERT INTO Alertas (id_produto, id_lote, tipo_alerta, mensagem, nivel_criticidade)
    SELECT 
        i.id_produto,
        i.id_lote,
        'PRODUTO_VENCENDO',
        'Lote ' + i.numero_lote + ' do produto ' + p.nome_produto + 
        ' vence em ' + CAST(DATEDIFF(day, GETDATE(), i.data_validade) AS VARCHAR) + ' dias',
        CASE 
            WHEN DATEDIFF(day, GETDATE(), i.data_validade) <= 3 THEN 'ALTO'
            ELSE 'MEDIO'
        END
    FROM inserted i
    INNER JOIN Produtos p ON i.id_produto = p.id_produto
    WHERE DATEDIFF(day, GETDATE(), i.data_validade) <= @dias_alerta
      AND DATEDIFF(day, GETDATE(), i.data_validade) > 0
      AND i.quantidade_atual > 0
      AND i.status = 'ATIVO'
      AND NOT EXISTS (
          SELECT 1 FROM Alertas a 
          WHERE a.id_lote = i.id_lote 
            AND a.tipo_alerta IN ('PRODUTO_VENCENDO', 'PRODUTO_VENCIDO')
            AND a.resolvido = 0
      );
    
    -- Atualizar status e alertar sobre produtos vencidos
    UPDATE Lotes
    SET status = 'VENCIDO'
    WHERE data_validade < CAST(GETDATE() AS DATE)
      AND status = 'ATIVO'
      AND quantidade_atual > 0;
    
    -- Gerar alerta para produtos vencidos
    INSERT INTO Alertas (id_produto, id_lote, tipo_alerta, mensagem, nivel_criticidade)
    SELECT 
        l.id_produto,
        l.id_lote,
        'PRODUTO_VENCIDO',
        'ATENÇÃO! Lote ' + l.numero_lote + ' do produto ' + p.nome_produto + ' está VENCIDO!',
        'CRITICO'
    FROM Lotes l
    INNER JOIN Produtos p ON l.id_produto = p.id_produto
    WHERE l.data_validade < CAST(GETDATE() AS DATE)
      AND l.quantidade_atual > 0
      AND l.status = 'VENCIDO'
      AND NOT EXISTS (
          SELECT 1 FROM Alertas a 
          WHERE a.id_lote = l.id_lote 
            AND a.tipo_alerta = 'PRODUTO_VENCIDO'
            AND a.resolvido = 0
      );
END;
GO

-- Trigger: Log de Auditoria para Movimentações
CREATE TRIGGER trg_AuditoriaMovimentacoes
ON Movimentacoes
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO LogAuditoria (id_usuario, tabela_afetada, tipo_operacao, registro_id, dados_novos)
    SELECT 
        i.id_usuario,
        'Movimentacoes',
        'INSERT',
        i.id_movimentacao,
        'Produto: ' + CAST(i.id_produto AS VARCHAR) + 
        ', Tipo: ' + i.tipo_movimentacao + 
        ', Quantidade: ' + CAST(i.quantidade AS VARCHAR) +
        ISNULL(', Lote: ' + CAST(i.id_lote AS VARCHAR), '') +
        ISNULL(', Motivo: ' + i.motivo, '')
    FROM inserted i;
END;
GO

-- Trigger: Log de Auditoria para alterações em Produtos
CREATE TRIGGER trg_AuditoriaProdutos
ON Produtos
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO LogAuditoria (id_usuario, tabela_afetada, tipo_operacao, registro_id, dados_anteriores, dados_novos)
    SELECT 
        ISNULL(CAST(SYSTEM_USER AS INT), 1), -- Usar usuário do sistema
        'Produtos',
        'UPDATE',
        i.id_produto,
        'Estoque: ' + CAST(d.estoque_atual AS VARCHAR) + 
        ', Preço: ' + CAST(d.preco_unitario AS VARCHAR),
        'Estoque: ' + CAST(i.estoque_atual AS VARCHAR) + 
        ', Preço: ' + CAST(i.preco_unitario AS VARCHAR)
    FROM inserted i
    INNER JOIN deleted d ON i.id_produto = d.id_produto
    WHERE i.estoque_atual != d.estoque_atual OR i.preco_unitario != d.preco_unitario;
END;
GO

PRINT 'Triggers criados com sucesso!';
GO
