-- ========================================
-- CONSULTAS COMPLEXAS E ANINHADAS
-- Demonstrando: JOIN, DISTINCT, COUNT, AVG, MAX, MIN, SUM
-- ========================================

USE EstoquePadaria;
GO

-- ====================
-- 1. CONSULTA COM INNER JOIN E COUNT
-- ====================
-- Produtos com número de lotes ativos
SELECT 
    p.id_produto,
    p.nome_produto,
    c.nome_categoria,
    p.estoque_atual,
    u.sigla AS unidade,
    COUNT(DISTINCT l.id_lote) AS total_lotes_ativos
FROM Produtos p
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
LEFT JOIN Lotes l ON p.id_produto = l.id_produto AND l.status = 'ATIVO'
WHERE p.ativo = 1
GROUP BY p.id_produto, p.nome_produto, c.nome_categoria, p.estoque_atual, u.sigla
ORDER BY total_lotes_ativos DESC;
GO

-- ====================
-- 2. CONSULTA COM SUBCONSULTA E AVG
-- ====================
-- Produtos com preço acima da média da categoria
SELECT 
    p.nome_produto,
    c.nome_categoria,
    p.preco_unitario,
    (SELECT AVG(preco_unitario) 
     FROM Produtos 
     WHERE id_categoria = p.id_categoria) AS preco_medio_categoria,
    p.preco_unitario - (SELECT AVG(preco_unitario) 
                        FROM Produtos 
                        WHERE id_categoria = p.id_categoria) AS diferenca
FROM Produtos p
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
WHERE p.preco_unitario > (SELECT AVG(preco_unitario) 
                          FROM Produtos 
                          WHERE id_categoria = p.id_categoria)
ORDER BY c.nome_categoria, diferenca DESC;
GO

-- ====================
-- 3. CONSULTA COM MAX, MIN E DISTINCT
-- ====================
-- Análise de preços por categoria
SELECT DISTINCT
    c.nome_categoria,
    COUNT(p.id_produto) AS total_produtos,
    MIN(p.preco_unitario) AS preco_minimo,
    MAX(p.preco_unitario) AS preco_maximo,
    AVG(p.preco_unitario) AS preco_medio,
    SUM(p.estoque_atual * p.preco_unitario) AS valor_total_estoque
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
WHERE p.ativo = 1
GROUP BY c.nome_categoria
ORDER BY valor_total_estoque DESC;
GO

-- ====================
-- 4. CONSULTA ANINHADA COMPLEXA - Produtos com estoque abaixo da média
-- ====================
SELECT 
    p.nome_produto,
    p.estoque_atual,
    p.estoque_minimo,
    u.sigla,
    (SELECT AVG(estoque_atual) FROM Produtos WHERE ativo = 1) AS estoque_medio_geral,
    CASE 
        WHEN p.estoque_atual < (SELECT AVG(estoque_atual) FROM Produtos WHERE ativo = 1) * 0.5 
        THEN 'Muito Abaixo da Média'
        WHEN p.estoque_atual < (SELECT AVG(estoque_atual) FROM Produtos WHERE ativo = 1) 
        THEN 'Abaixo da Média'
        ELSE 'Acima da Média'
    END AS situacao
FROM Produtos p
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE p.estoque_atual < (SELECT AVG(estoque_atual) FROM Produtos WHERE ativo = 1)
  AND p.ativo = 1
ORDER BY p.estoque_atual ASC;
GO

-- ====================
-- 5. CONSULTA COM MÚLTIPLOS JOINS E SUM
-- ====================
-- Movimentações por usuário com totais
SELECT 
    u.nome_usuario,
    u.tipo_usuario,
    m.tipo_movimentacao,
    COUNT(m.id_movimentacao) AS total_movimentacoes,
    SUM(m.quantidade) AS quantidade_total,
    SUM(m.quantidade * p.preco_unitario) AS valor_total_movimentado
FROM Usuarios u
INNER JOIN Movimentacoes m ON u.id_usuario = m.id_usuario
INNER JOIN Produtos p ON m.id_produto = p.id_produto
GROUP BY u.nome_usuario, u.tipo_usuario, m.tipo_movimentacao
ORDER BY u.nome_usuario, m.tipo_movimentacao;
GO

-- ====================
-- 6. CONSULTA ANINHADA - Fornecedores com lotes vencendo
-- ====================
SELECT 
    f.nome_fornecedor,
    f.telefone,
    f.email,
    (SELECT COUNT(*) 
     FROM Lotes l 
     WHERE l.id_fornecedor = f.id_fornecedor 
       AND DATEDIFF(day, GETDATE(), l.data_validade) <= 7
       AND l.quantidade_atual > 0) AS lotes_vencendo,
    (SELECT SUM(l.quantidade_atual) 
     FROM Lotes l 
     WHERE l.id_fornecedor = f.id_fornecedor 
       AND DATEDIFF(day, GETDATE(), l.data_validade) <= 7) AS quantidade_total_vencendo
FROM Fornecedores f
WHERE EXISTS (
    SELECT 1 
    FROM Lotes l 
    WHERE l.id_fornecedor = f.id_fornecedor 
      AND DATEDIFF(day, GETDATE(), l.data_validade) <= 7
      AND l.quantidade_atual > 0
)
ORDER BY lotes_vencendo DESC;
GO

-- ====================
-- 7. CONSULTA COM DISTINCT E MÚLTIPLAS AGREGAÇÕES
-- ====================
-- Análise de movimentações por tipo
SELECT DISTINCT
    m.tipo_movimentacao,
    COUNT(m.id_movimentacao) AS total_operacoes,
    COUNT(DISTINCT m.id_produto) AS produtos_diferentes,
    COUNT(DISTINCT m.id_usuario) AS usuarios_diferentes,
    MIN(m.data_movimentacao) AS primeira_movimentacao,
    MAX(m.data_movimentacao) AS ultima_movimentacao,
    SUM(ABS(m.quantidade)) AS quantidade_total,
    AVG(ABS(m.quantidade)) AS media_quantidade
FROM Movimentacoes m
GROUP BY m.tipo_movimentacao
ORDER BY total_operacoes DESC;
GO

-- ====================
-- 8. CONSULTA ANINHADA - TOP produtos por valor em estoque
-- ====================
SELECT TOP 10
    p.nome_produto,
    c.nome_categoria,
    p.estoque_atual,
    u.sigla,
    p.preco_unitario,
    (p.estoque_atual * p.preco_unitario) AS valor_estoque,
    (SELECT SUM(estoque_atual * preco_unitario) FROM Produtos WHERE ativo = 1) AS valor_total_geral,
    CAST(((p.estoque_atual * p.preco_unitario) / 
          (SELECT SUM(estoque_atual * preco_unitario) FROM Produtos WHERE ativo = 1) * 100) 
         AS DECIMAL(5,2)) AS percentual_valor_total
FROM Produtos p
INNER JOIN Categorias c ON p.id_categoria = c.id_categoria
INNER JOIN UnidadesMedida u ON p.id_unidade = u.id_unidade
WHERE p.ativo = 1 AND p.estoque_atual > 0
ORDER BY valor_estoque DESC;
GO

-- ====================
-- 9. CONSULTA COM JOIN E SUBCONSULTA CORRELACIONADA
-- ====================
-- Lotes com maior quantidade do produto
SELECT 
    l.numero_lote,
    p.nome_produto,
    l.quantidade_atual,
    l.data_validade,
    f.nome_fornecedor,
    (SELECT MAX(quantidade_atual) 
     FROM Lotes 
     WHERE id_produto = l.id_produto 
       AND status = 'ATIVO') AS maior_quantidade_produto,
    CASE 
        WHEN l.quantidade_atual = (SELECT MAX(quantidade_atual) 
                                    FROM Lotes 
                                    WHERE id_produto = l.id_produto 
                                      AND status = 'ATIVO')
        THEN 'MAIOR LOTE'
        ELSE 'LOTE NORMAL'
    END AS classificacao
FROM Lotes l
INNER JOIN Produtos p ON l.id_produto = p.id_produto
INNER JOIN Fornecedores f ON l.id_fornecedor = f.id_fornecedor
WHERE l.status = 'ATIVO' AND l.quantidade_atual > 0
ORDER BY p.nome_produto, l.quantidade_atual DESC;
GO

-- ====================
-- 10. ANÁLISE COMPLETA DE ALERTAS
-- ====================
SELECT 
    a.tipo_alerta,
    a.nivel_criticidade,
    COUNT(a.id_alerta) AS total_alertas,
    COUNT(DISTINCT a.id_produto) AS produtos_afetados,
    SUM(CASE WHEN a.resolvido = 1 THEN 1 ELSE 0 END) AS alertas_resolvidos,
    SUM(CASE WHEN a.resolvido = 0 THEN 1 ELSE 0 END) AS alertas_pendentes,
    MIN(a.data_alerta) AS primeiro_alerta,
    MAX(a.data_alerta) AS ultimo_alerta,
    AVG(DATEDIFF(hour, a.data_alerta, 
        ISNULL(a.data_resolucao, GETDATE()))) AS tempo_medio_resolucao_horas
FROM Alertas a
GROUP BY a.tipo_alerta, a.nivel_criticidade
ORDER BY 
    CASE a.nivel_criticidade 
        WHEN 'CRITICO' THEN 1 
        WHEN 'ALTO' THEN 2 
        WHEN 'MEDIO' THEN 3 
        ELSE 4 
    END,
    alertas_pendentes DESC;
GO

-- ====================
-- 11. CONSULTA PARA VERIFICAR INTEGRIDADE DOS DADOS
-- ====================
-- Verificar produtos sem lotes ou com inconsistências
SELECT 
    p.id_produto,
    p.nome_produto,
    p.estoque_atual AS estoque_registrado,
    ISNULL((SELECT SUM(quantidade_atual) 
            FROM Lotes 
            WHERE id_produto = p.id_produto 
              AND status = 'ATIVO'), 0) AS estoque_calculado_lotes,
    ABS(p.estoque_atual - ISNULL((SELECT SUM(quantidade_atual) 
                                   FROM Lotes 
                                   WHERE id_produto = p.id_produto 
                                     AND status = 'ATIVO'), 0)) AS diferenca,
    CASE 
        WHEN ABS(p.estoque_atual - ISNULL((SELECT SUM(quantidade_atual) 
                                            FROM Lotes 
                                            WHERE id_produto = p.id_produto 
                                              AND status = 'ATIVO'), 0)) > 0.01
        THEN 'DIVERGÊNCIA DETECTADA'
        ELSE 'OK'
    END AS status_integridade
FROM Produtos p
WHERE p.ativo = 1
ORDER BY diferenca DESC;
GO

-- ====================
-- 12. RANKING DE CATEGORIAS POR MOVIMENTAÇÃO
-- ====================
SELECT 
    c.nome_categoria,
    COUNT(DISTINCT p.id_produto) AS total_produtos,
    COUNT(DISTINCT m.id_movimentacao) AS total_movimentacoes,
    SUM(CASE WHEN m.tipo_movimentacao = 'ENTRADA' THEN m.quantidade ELSE 0 END) AS total_entradas,
    SUM(CASE WHEN m.tipo_movimentacao = 'SAIDA' THEN m.quantidade ELSE 0 END) AS total_saidas,
    SUM(CASE WHEN m.tipo_movimentacao = 'DESCARTE' THEN m.quantidade ELSE 0 END) AS total_descartes,
    CAST(SUM(CASE WHEN m.tipo_movimentacao = 'DESCARTE' THEN m.quantidade ELSE 0 END) /
         NULLIF(SUM(CASE WHEN m.tipo_movimentacao = 'ENTRADA' THEN m.quantidade ELSE 0 END), 0) * 100 
         AS DECIMAL(5,2)) AS percentual_desperdicio
FROM Categorias c
INNER JOIN Produtos p ON c.id_categoria = p.id_categoria
LEFT JOIN Movimentacoes m ON p.id_produto = m.id_produto
GROUP BY c.nome_categoria
ORDER BY total_movimentacoes DESC;
GO

PRINT 'Consultas complexas executadas com sucesso!';
GO
