@echo off
REM ========================================
REM Script de instalação do Sistema de Estoque
REM ========================================

echo ========================================
echo INSTALACAO DO SISTEMA DE ESTOQUE
echo ========================================
echo.

REM Verificar se o SQL Server está acessível
echo Verificando conexao com SQL Server...
sqlcmd -S localhost -Q "SELECT @@VERSION" >nul 2>&1
if errorlevel 1 (
    echo ERRO: Nao foi possivel conectar ao SQL Server!
    echo Verifique se o servico esta rodando.
    pause
    exit /b 1
)
echo OK - SQL Server acessivel
echo.

REM Criar banco de dados
echo [1/9] Criando banco de dados...
sqlcmd -S localhost -i "01_create_database.sql" -o "log_01.txt"
if errorlevel 1 (
    echo ERRO ao criar banco de dados! Verifique log_01.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Criar tabelas
echo [2/9] Criando tabelas...
sqlcmd -S localhost -d EstoquePadaria -i "02_create_tables.sql" -o "log_02.txt"
if errorlevel 1 (
    echo ERRO ao criar tabelas! Verifique log_02.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Inserir dados
echo [3/9] Inserindo dados iniciais...
sqlcmd -S localhost -d EstoquePadaria -i "03_insert_data.sql" -o "log_03.txt"
if errorlevel 1 (
    echo ERRO ao inserir dados! Verifique log_03.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Criar triggers
echo [4/9] Criando triggers...
sqlcmd -S localhost -d EstoquePadaria -i "04_create_triggers.sql" -o "log_04.txt"
if errorlevel 1 (
    echo ERRO ao criar triggers! Verifique log_04.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Criar procedures
echo [5/9] Criando stored procedures...
sqlcmd -S localhost -d EstoquePadaria -i "05_create_procedures.sql" -o "log_05.txt"
if errorlevel 1 (
    echo ERRO ao criar procedures! Verifique log_05.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Criar views
echo [6/9] Criando views...
sqlcmd -S localhost -d EstoquePadaria -i "07_create_views.sql" -o "log_07.txt"
if errorlevel 1 (
    echo ERRO ao criar views! Verifique log_07.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Criar índices
echo [7/9] Criando indices...
sqlcmd -S localhost -d EstoquePadaria -i "09_create_indexes.sql" -o "log_09.txt"
if errorlevel 1 (
    echo ERRO ao criar indices! Verifique log_09.txt
    pause
    exit /b 1
)
echo OK
echo.

REM Criar Jobs (pode falhar se não tiver permissões)
echo [8/9] Criando SQL Agent Jobs...
echo (Este passo pode falhar se voce nao tiver permissoes de sysadmin)
sqlcmd -S localhost -i "08_create_jobs.sql" -o "log_08.txt"
if errorlevel 1 (
    echo AVISO: Falha ao criar Jobs. Verifique log_08.txt
    echo Voce pode precisar de permissoes de sysadmin.
) else (
    echo OK
)
echo.

REM Instalar dependências Python
echo [9/9] Instalando dependencias Python...
pip install -r requirements.txt
if errorlevel 1 (
    echo AVISO: Falha ao instalar dependencias Python
    echo Execute manualmente: pip install -r requirements.txt
) else (
    echo OK
)
echo.

echo ========================================
echo INSTALACAO CONCLUIDA!
echo ========================================
echo.
echo Proximos passos:
echo 1. Edite config.json com suas configuracoes
echo 2. Execute: python run_monitor.py
echo 3. Ou teste com: sqlcmd -S localhost -d EstoquePadaria -i 10_exemplo_uso.sql
echo.
echo Logs de instalacao salvos em log_*.txt
echo.
pause
