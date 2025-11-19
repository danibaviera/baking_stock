-- ========================================
-- SISTEMA DE MONITORAMENTO DE ESTOQUE - PADARIA

-- ========================================

-- Criar o banco de dados
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'EstoquePadaria')
BEGIN
    CREATE DATABASE EstoquePadaria;
END
GO

USE EstoquePadaria;
GO

PRINT 'EstoquePadaria criado com sucesso!';
GO
