"""
Sistema de Monitoramento de Estoque Inteligente - Padaria
Script Python para integração com banco de dados e envio de alertas
"""

import pyodbc
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime, timedelta
import json
import requests
from typing import List, Dict, Optional
import logging

# Configuração de logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('estoque_monitor.log'),
        logging.StreamHandler()
    ]
)

class EstoqueDatabase:
    """Classe para gerenciar conexão e operações com o banco de dados"""
    
    def __init__(self, server: str, database: str, username: str = None, password: str = None):
        """
        Inicializa conexão com o banco de dados
        
        Args:
            server: Nome ou IP do servidor SQL
            database: Nome do banco de dados
            username: Usuário (opcional para Windows Authentication)
            password: Senha (opcional para Windows Authentication)
        """
        self.server = server
        self.database = database
        self.username = username
        self.password = password
        self.connection = None
        
    def connect(self):
        """Estabelece conexão com o banco de dados"""
        try:
            if self.username and self.password:
                # SQL Server Authentication
                conn_str = (
                    f'DRIVER={{ODBC Driver 17 for SQL Server}};'
                    f'SERVER={self.server};'
                    f'DATABASE={self.database};'
                    f'UID={self.username};'
                    f'PWD={self.password}'
                )
            else:
                # Windows Authentication
                conn_str = (
                    f'DRIVER={{ODBC Driver 17 for SQL Server}};'
                    f'SERVER={self.server};'
                    f'DATABASE={self.database};'
                    f'Trusted_Connection=yes;'
                )
            
            self.connection = pyodbc.connect(conn_str)
            logging.info(f"Conectado ao banco de dados: {self.database}")
            return True
        except Exception as e:
            logging.error(f"Erro ao conectar ao banco de dados: {e}")
            return False
    
    def disconnect(self):
        """Fecha conexão com o banco de dados"""
        if self.connection:
            self.connection.close()
            logging.info("Conexão fechada")
    
    def execute_query(self, query: str, params: tuple = None) -> List[Dict]:
        """
        Executa uma query e retorna os resultados
        
        Args:
            query: Query SQL a ser executada
            params: Parâmetros para a query (opcional)
            
        Returns:
            Lista de dicionários com os resultados
        """
        try:
            cursor = self.connection.cursor()
            
            if params:
                cursor.execute(query, params)
            else:
                cursor.execute(query)
            
            # Obter nomes das colunas
            columns = [column[0] for column in cursor.description] if cursor.description else []
            
            # Buscar resultados
            results = []
            for row in cursor.fetchall():
                results.append(dict(zip(columns, row)))
            
            cursor.close()
            return results
        except Exception as e:
            logging.error(f"Erro ao executar query: {e}")
            return []
    
    def execute_procedure(self, proc_name: str, params: tuple = None) -> Dict:
        """
        Executa uma stored procedure
        
        Args:
            proc_name: Nome da procedure
            params: Parâmetros para a procedure
            
        Returns:
            Dicionário com o resultado
        """
        try:
            cursor = self.connection.cursor()
            
            if params:
                cursor.execute(f"EXEC {proc_name} {','.join(['?']*len(params))}", params)
            else:
                cursor.execute(f"EXEC {proc_name}")
            
            result = cursor.fetchone()
            cursor.commit()
            cursor.close()
            
            return {"success": True, "message": str(result) if result else "Executado com sucesso"}
        except Exception as e:
            logging.error(f"Erro ao executar procedure: {e}")
            return {"success": False, "error": str(e)}
    
    def get_alertas_pendentes(self) -> List[Dict]:
        """Busca todos os alertas pendentes"""
        query = """
        SELECT 
            a.id_alerta,
            a.tipo_alerta,
            a.nivel_criticidade,
            a.mensagem,
            a.data_alerta,
            p.nome_produto,
            c.nome_categoria
        FROM Alertas a
        LEFT JOIN Produtos p ON a.id_produto = p.id_produto
        LEFT JOIN Categorias c ON p.id_categoria = c.id_categoria
        WHERE a.resolvido = 0
        ORDER BY 
            CASE a.nivel_criticidade 
                WHEN 'CRITICO' THEN 1 
                WHEN 'ALTO' THEN 2 
                WHEN 'MEDIO' THEN 3 
                ELSE 4 
            END,
            a.data_alerta DESC
        """
        return self.execute_query(query)
    
    def get_produtos_estoque_baixo(self) -> List[Dict]:
        """Busca produtos com estoque baixo"""
        query = "SELECT * FROM vw_ProdutosCriticos ORDER BY percentual_estoque ASC"
        return self.execute_query(query)
    
    def get_produtos_vencendo(self, dias: int = 7) -> List[Dict]:
        """Busca produtos que estão vencendo"""
        query = f"""
        SELECT * FROM vw_ProdutosVencendo 
        WHERE dias_ate_vencimento <= {dias}
        ORDER BY dias_ate_vencimento ASC
        """
        return self.execute_query(query)
    
    def get_dashboard_geral(self) -> Dict:
        """Busca dados gerais para o dashboard"""
        query = "SELECT * FROM vw_DashboardGeral"
        result = self.execute_query(query)
        return result[0] if result else {}
    
    def registrar_entrada(self, id_produto: int, numero_lote: str, id_fornecedor: int,
                          quantidade: float, data_validade: str, preco_compra: float,
                          id_usuario: int, observacao: str = None) -> Dict:
        """Registra entrada de produto no estoque"""
        return self.execute_procedure(
            'sp_RegistrarEntrada',
            (id_produto, numero_lote, id_fornecedor, quantidade, 
             data_validade, preco_compra, id_usuario, observacao)
        )
    
    def registrar_saida(self, id_produto: int, quantidade: float, 
                        id_usuario: int, motivo: str = None) -> Dict:
        """Registra saída de produto do estoque"""
        return self.execute_procedure(
            'sp_RegistrarSaida',
            (id_produto, quantidade, id_usuario, motivo)
        )


class AlertaManager:
    """Gerenciador de envio de alertas"""
    
    def __init__(self, config: Dict):
        """
        Inicializa o gerenciador de alertas
        
        Args:
            config: Dicionário com configurações de email, Slack, WhatsApp
        """
        self.config = config
        
    def enviar_email(self, destinatario: str, assunto: str, corpo: str) -> bool:
        """
        Envia email com alerta
        
        Args:
            destinatario: Email do destinatário
            assunto: Assunto do email
            corpo: Corpo do email (pode ser HTML)
            
        Returns:
            True se enviado com sucesso, False caso contrário
        """
        try:
            msg = MIMEMultipart('alternative')
            msg['Subject'] = assunto
            msg['From'] = self.config['email']['remetente']
            msg['To'] = destinatario
            
            # Adicionar corpo HTML
            html_part = MIMEText(corpo, 'html')
            msg.attach(html_part)
            
            # Conectar e enviar
            with smtplib.SMTP(self.config['email']['smtp_server'], 
                            self.config['email']['smtp_port']) as server:
                server.starttls()
                server.login(self.config['email']['usuario'], 
                           self.config['email']['senha'])
                server.send_message(msg)
            
            logging.info(f"Email enviado para {destinatario}")
            return True
        except Exception as e:
            logging.error(f"Erro ao enviar email: {e}")
            return False
    
    def enviar_slack(self, mensagem: str, canal: str = None) -> bool:
        """
        Envia mensagem para Slack
        
        Args:
            mensagem: Mensagem a ser enviada
            canal: Canal do Slack (opcional)
            
        Returns:
            True se enviado com sucesso, False caso contrário
        """
        try:
            webhook_url = self.config['slack']['webhook_url']
            
            payload = {
                "text": mensagem,
                "username": "Estoque Monitor Bot",
                "icon_emoji": ":warning:"
            }
            
            if canal:
                payload["channel"] = canal
            
            response = requests.post(webhook_url, json=payload)
            
            if response.status_code == 200:
                logging.info("Mensagem enviada para Slack")
                return True
            else:
                logging.error(f"Erro ao enviar para Slack: {response.status_code}")
                return False
        except Exception as e:
            logging.error(f"Erro ao enviar para Slack: {e}")
            return False
    
    def enviar_whatsapp(self, numero: str, mensagem: str) -> bool:
        """
        Envia mensagem via WhatsApp (usando Twilio ou similar)
        
        Args:
            numero: Número do WhatsApp (formato: +5511999999999)
            mensagem: Mensagem a ser enviada
            
        Returns:
            True se enviado com sucesso, False caso contrário
        """
        try:
            # Exemplo usando Twilio API
            # Configurar uma conta no Twilio
            url = f"https://api.twilio.com/2010-04-01/Accounts/{self.config['whatsapp']['account_sid']}/Messages.json"
            
            data = {
                'From': f"whatsapp:{self.config['whatsapp']['from_number']}",
                'To': f"whatsapp:{numero}",
                'Body': mensagem
            }
            
            auth = (self.config['whatsapp']['account_sid'], 
                   self.config['whatsapp']['auth_token'])
            
            response = requests.post(url, data=data, auth=auth)
            
            if response.status_code == 201:
                logging.info(f"WhatsApp enviado para {numero}")
                return True
            else:
                logging.error(f"Erro ao enviar WhatsApp: {response.status_code}")
                return False
        except Exception as e:
            logging.error(f"Erro ao enviar WhatsApp: {e}")
            return False
    
    def formatar_alerta_html(self, alertas: List[Dict]) -> str:
        """
        Formata lista de alertas em HTML para email
        
        Args:
            alertas: Lista de alertas
            
        Returns:
            String HTML formatada
        """
        html = """
        <html>
        <head>
            <style>
                body { font-family: Arial, sans-serif; }
                .alerta { 
                    border: 2px solid #ddd; 
                    padding: 15px; 
                    margin: 10px 0; 
                    border-radius: 5px;
                }
                .critico { border-color: #d32f2f; background-color: #ffebee; }
                .alto { border-color: #f57c00; background-color: #fff3e0; }
                .medio { border-color: #fbc02d; background-color: #fffde7; }
                .titulo { font-weight: bold; font-size: 16px; margin-bottom: 5px; }
                .mensagem { color: #333; }
                .info { color: #666; font-size: 12px; margin-top: 5px; }
            </style>
        </head>
        <body>
            <h2>🔔 Alertas do Sistema de Estoque - Padaria</h2>
            <p>Data/Hora: """ + datetime.now().strftime("%d/%m/%Y %H:%M") + """</p>
        """
        
        for alerta in alertas:
            nivel = alerta['nivel_criticidade'].lower()
            html += f"""
            <div class="alerta {nivel}">
                <div class="titulo">
                    {'🚨' if nivel == 'critico' else '⚠️'} 
                    {alerta['tipo_alerta'].replace('_', ' ').title()}
                </div>
                <div class="mensagem">{alerta['mensagem']}</div>
                <div class="info">
                    Produto: {alerta.get('nome_produto', 'N/A')} | 
                    Categoria: {alerta.get('nome_categoria', 'N/A')} | 
                    Nível: {alerta['nivel_criticidade']}
                </div>
            </div>
            """
        
        html += """
        </body>
        </html>
        """
        return html


class MonitorEstoque:
    """Classe principal para monitoramento do estoque"""
    
    def __init__(self, db: EstoqueDatabase, alertas: AlertaManager):
        """
        Inicializa o monitor de estoque
        
        Args:
            db: Instância do EstoqueDatabase
            alertas: Instância do AlertaManager
        """
        self.db = db
        self.alertas = alertas
    
    def executar_monitoramento(self):
        """Executa o ciclo completo de monitoramento"""
        logging.info("=" * 50)
        logging.info("Iniciando monitoramento de estoque")
        logging.info("=" * 50)
        
        # Conectar ao banco
        if not self.db.connect():
            logging.error("Falha ao conectar ao banco de dados")
            return
        
        try:
            # Buscar dados
            dashboard = self.db.get_dashboard_geral()
            alertas_pendentes = self.db.get_alertas_pendentes()
            produtos_criticos = self.db.get_produtos_estoque_baixo()
            produtos_vencendo = self.db.get_produtos_vencendo()
            
            # Log do status
            logging.info(f"Dashboard: {json.dumps(dashboard, indent=2, default=str)}")
            logging.info(f"Alertas pendentes: {len(alertas_pendentes)}")
            logging.info(f"Produtos críticos: {len(produtos_criticos)}")
            logging.info(f"Produtos vencendo: {len(produtos_vencendo)}")
            
            # Enviar alertas se houver
            if alertas_pendentes:
                self._processar_alertas(alertas_pendentes)
            
            # Relatório de produtos críticos
            if produtos_criticos:
                self._alertar_produtos_criticos(produtos_criticos)
            
            # Relatório de produtos vencendo
            if produtos_vencendo:
                self._alertar_produtos_vencendo(produtos_vencendo)
            
            logging.info("Monitoramento concluído com sucesso")
            
        except Exception as e:
            logging.error(f"Erro durante monitoramento: {e}")
        finally:
            self.db.disconnect()
    
    def _processar_alertas(self, alertas: List[Dict]):
        """Processa e envia alertas pendentes"""
        alertas_criticos = [a for a in alertas if a['nivel_criticidade'] == 'CRITICO']
        
        if alertas_criticos:
            # Enviar email
            html_body = self.alertas.formatar_alerta_html(alertas_criticos)
            self.alertas.enviar_email(
                'gestor@padaria.com',
                f'🚨 ALERTAS CRÍTICOS - {len(alertas_criticos)} pendentes',
                html_body
            )
            
            # Enviar Slack
            mensagem_slack = f"🚨 *ALERTAS CRÍTICOS*\n"
            mensagem_slack += f"Total de alertas: {len(alertas_criticos)}\n\n"
            for alerta in alertas_criticos[:5]:  # Limitar a 5 para não poluir
                mensagem_slack += f"• {alerta['mensagem']}\n"
            
            self.alertas.enviar_slack(mensagem_slack)
    
    def _alertar_produtos_criticos(self, produtos: List[Dict]):
        """Envia alerta sobre produtos críticos"""
        mensagem = f"📦 *PRODUTOS COM ESTOQUE CRÍTICO*\n"
        mensagem += f"Total: {len(produtos)}\n\n"
        
        for produto in produtos[:10]:
            mensagem += f"• {produto['nome_produto']}: {produto['estoque_atual']} {produto['unidade']}\n"
            mensagem += f"  Status: {produto['nivel_criticidade']}\n\n"
        
        self.alertas.enviar_slack(mensagem)
    
    def _alertar_produtos_vencendo(self, produtos: List[Dict]):
        """Envia alerta sobre produtos vencendo"""
        mensagem = f"📅 *PRODUTOS VENCENDO*\n"
        mensagem += f"Total: {len(produtos)}\n\n"
        
        for produto in produtos[:10]:
            mensagem += f"• {produto['nome_produto']}\n"
            mensagem += f"  Lote: {produto['numero_lote']}\n"
            mensagem += f"  Vence em: {produto['dias_ate_vencimento']} dias\n"
            mensagem += f"  Prioridade: {produto['prioridade']}\n\n"
        
        self.alertas.enviar_slack(mensagem)


def main():
    """Função principal"""
    
    # Configurações (em produção, usar variáveis de ambiente ou arquivo config)
    config = {
        'database': {
            'server': 'localhost',  # ou IP do servidor
            'database': 'EstoquePadaria',
            'username': None,  # None para Windows Authentication
            'password': None
        },
        'email': {
            'smtp_server': 'smtp.gmail.com',
            'smtp_port': 587,
            'remetente': 'seuemail@gmail.com',
            'usuario': 'seuemail@gmail.com',
            'senha': 'sua_senha_app'  # Use App Password para Gmail
        },
        'slack': {
            'webhook_url': 'https://hooks.slack.com/services/YOUR/WEBHOOK/URL'
        },
        'whatsapp': {
            'account_sid': 'YOUR_TWILIO_ACCOUNT_SID',
            'auth_token': 'YOUR_TWILIO_AUTH_TOKEN',
            'from_number': '+14155238886'  # Número do Twilio
        }
    }
    
    # Inicializar componentes
    db = EstoqueDatabase(
        config['database']['server'],
        config['database']['database'],
        config['database']['username'],
        config['database']['password']
    )
    
    alertas = AlertaManager(config)
    monitor = MonitorEstoque(db, alertas)
    
    # Executar monitoramento
    monitor.executar_monitoramento()


if __name__ == "__main__":
    main()
