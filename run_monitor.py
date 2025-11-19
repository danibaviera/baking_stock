"""
Script melhorado com agendamento automático e configuração via JSON
"""

import json
import schedule
import time
from pathlib import Path
from estoque_monitor import EstoqueDatabase, AlertaManager, MonitorEstoque
import logging

def carregar_config(caminho_config='config.json'):
    """Carrega configurações do arquivo JSON"""
    try:
        with open(caminho_config, 'r', encoding='utf-8') as f:
            return json.load(f)
    except FileNotFoundError:
        logging.error(f"Arquivo de configuração não encontrado: {caminho_config}")
        return None
    except json.JSONDecodeError as e:
        logging.error(f"Erro ao ler JSON: {e}")
        return None

def executar_monitoramento_agendado():
    """Função para executar o monitoramento agendado"""
    try:
        # Carregar configurações
        config = carregar_config()
        if not config:
            logging.error("Configuração inválida, abortando...")
            return
        
        # Configurar logging
        logging.basicConfig(
            level=getattr(logging, config['logging']['nivel']),
            format='%(asctime)s - %(levelname)s - %(message)s',
            handlers=[
                logging.FileHandler(config['logging']['arquivo']),
                logging.StreamHandler()
            ]
        )
        
        # Inicializar componentes
        db_config = config['database']
        db = EstoqueDatabase(
            db_config['server'],
            db_config['database'],
            db_config.get('username'),
            db_config.get('password')
        )
        
        alertas = AlertaManager(config)
        monitor = MonitorEstoque(db, alertas)
        
        # Executar monitoramento
        logging.info("=" * 60)
        logging.info("INICIANDO CICLO DE MONITORAMENTO AGENDADO")
        logging.info("=" * 60)
        monitor.executar_monitoramento()
        
    except Exception as e:
        logging.error(f"Erro no monitoramento agendado: {e}")

def main():
    """Função principal com agendamento"""
    config = carregar_config()
    if not config:
        print("Erro ao carregar configurações!")
        return
    
    intervalo = config['monitoramento']['intervalo_minutos']
    
    print("=" * 60)
    print("SISTEMA DE MONITORAMENTO DE ESTOQUE - PADARIA")
    print("=" * 60)
    print(f"Configurações carregadas de: config.json")
    print(f"Intervalo de monitoramento: {intervalo} minutos")
    print(f"Email: {'Ativado' if config['email']['enabled'] else 'Desativado'}")
    print(f"Slack: {'Ativado' if config['slack']['enabled'] else 'Desativado'}")
    print(f"WhatsApp: {'Ativado' if config['whatsapp']['enabled'] else 'Desativado'}")
    print("=" * 60)
    print("")
    
    # Executar imediatamente
    print("Executando primeira verificação...")
    executar_monitoramento_agendado()
    
    # Agendar execuções periódicas
    schedule.every(intervalo).minutes.do(executar_monitoramento_agendado)
    
    # Se configurado, agendar relatório diário
    if config['monitoramento']['enviar_relatorio_diario']:
        horario = config['monitoramento']['horario_relatorio_diario']
        schedule.every().day.at(horario).do(executar_monitoramento_agendado)
        print(f"Relatório diário agendado para: {horario}")
    
    print(f"Monitoramento iniciado. Próxima execução em {intervalo} minutos.")
    print("Pressione Ctrl+C para sair...")
    print("")
    
    # Loop principal
    try:
        while True:
            schedule.run_pending()
            time.sleep(60)  # Verificar a cada minuto
    except KeyboardInterrupt:
        print("\nMonitoramento interrompido pelo usuário.")
        logging.info("Sistema encerrado pelo usuário")

if __name__ == "__main__":
    main()
